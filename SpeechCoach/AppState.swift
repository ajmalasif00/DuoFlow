//
//  AppState.swift
//  SpeechCoach
//
//  The app-wide state that the menu bar reads.
//

import SwiftUI

/// What SpeechCoach is doing right now. Drives the menu bar icon.
enum Phase: CaseIterable {
    case idle
    case listening
    case transcribing
    case polishing

    var symbolName: String {
        switch self {
        case .idle: "mic"
        case .listening: "mic.fill"
        case .transcribing: "waveform"
        case .polishing: "sparkles"
        }
    }

    var label: String {
        switch self {
        case .idle: "Idle"
        case .listening: "Listening"
        case .transcribing: "Transcribing"
        case .polishing: "Polishing"
        }
    }
}

/// The app that was in front when the talk key went down.
struct SourceApp {
    let name: String
    let bundleID: String
}

@Observable
final class AppState {
    var phase: Phase = .idle {
        didSet { phase == .idle ? pill.hide() : pill.show(appState: self) }
    }

    /// The most recent transcript.
    var lastTranscript: String?

    /// When on, dictations are still pasted but not saved.
    var pauseSaving: Bool = UserDefaults.standard.bool(forKey: "pauseSaving") {
        didSet { UserDefaults.standard.set(pauseSaving, forKey: "pauseSaving") }
    }

    let transcriber = Transcriber()

    /// Apps where dictation pastes but is never saved or logged.
    let excludedApps = ExcludedApps()

    /// The automatic evening review (Phase 2b).
    let reviewer = Reviewer()

    /// Recent dictations for the History window, newest first.
    private(set) var history: [Dictation] = []
    @ObservationIgnored private let database = Database()

    @ObservationIgnored private let hotkey = HotkeyMonitor()
    @ObservationIgnored private let pill = LivePill()
    @ObservationIgnored private var startTask: Task<Void, Never>?
    @ObservationIgnored private var pressedAt: Date?
    @ObservationIgnored private var sourceApp: SourceApp?
    @ObservationIgnored private var sourceIsExcluded = false

    /// Holds shorter than this are treated as accidental taps and ignored.
    private let minimumHold: TimeInterval = 0.3

    /// The language chosen in Settings.
    var localeID: String {
        UserDefaults.standard.string(forKey: SettingsKey.localeID) ?? SettingsKey.defaultLocaleID
    }

    init() {
        hotkey.onPress = { [weak self] in self?.talkKeyPressed() }
        hotkey.onRelease = { [weak self] in self?.talkKeyReleased() }
        applyTalkKeySetting()
        // Load the polish model now, so even the first dictation is fast enough.
        Polisher.shared.prewarm()
        reviewer.startSchedule(database: database)
    }

    /// Re-reads the talk key from Settings.
    func applyTalkKeySetting() {
        let raw = UserDefaults.standard.string(forKey: SettingsKey.talkKey) ?? ""
        hotkey.use(TalkKey(rawValue: raw) ?? .rightOption)
    }

    // MARK: Push to talk

    func talkKeyPressed() {
        guard phase == .idle else { return }

        // Remember which app you were in before anything else happens.
        let front = NSWorkspace.shared.frontmostApplication
        sourceApp = SourceApp(
            name: front?.localizedName ?? "Unknown",
            bundleID: front?.bundleIdentifier ?? "unknown"
        )
        pressedAt = .now
        // In an excluded app, the text is pasted but never saved or printed.
        let excluded = excludedApps.contains(bundleID: sourceApp?.bundleID ?? "")
        sourceIsExcluded = excluded

        phase = .listening
        // Load the polish model while you speak, so it's ready on release.
        Polisher.shared.prewarm()
        startTask = Task {
            do {
                try await transcriber.start(localeID: localeID, logText: !excluded)
            } catch {
                print("[SpeechCoach] Could not start listening: \(error.localizedDescription)")
                phase = .idle
            }
        }
    }

    func talkKeyReleased() {
        guard phase == .listening else { return }
        let held = Date.now.timeIntervalSince(pressedAt ?? .now)
        let durationMs = Int((held * 1000).rounded())
        let source = sourceApp
        let startedAt = pressedAt ?? .now
        let excluded = sourceIsExcluded
        // Shift held on release = paste exactly what was said.
        let shiftHeld = NSEvent.modifierFlags.contains(.shift)
        phase = .transcribing

        Task {
            // If the model was still loading, wait for that first.
            await startTask?.value
            let transcript = await transcriber.stop()

            guard held >= minimumHold else {
                print("[SpeechCoach] Held for only \(durationMs) ms: treated as an accidental tap, ignored.")
                phase = .idle
                return
            }

            let savedID: UUID?
            if excluded {
                print("[SpeechCoach] \(source?.name ?? "This app") is excluded: pasting only. Nothing saved or logged.")
                savedID = nil
            } else {
                lastTranscript = transcript.rawText
                printTranscript(transcript, source: source, durationMs: durationMs)

                // 1. Save first, so a failed paste never loses the text.
                savedID = save(transcript, source: source, startedAt: startedAt, durationMs: durationMs)
            }

            // 2. Polish a copy for pasting. raw_text above is never changed.
            //    Any failure gives back the raw text.
            phase = .polishing
            let result = await Polisher.shared.polish(transcript.rawText, forceRaw: shiftHeld)
            print("[Polish] \(Self.describe(result.outcome)) in \(result.elapsedMs) ms")

            // 3. Hide the pill, then paste.
            phase = .idle
            paste(result.text, source: source, savedID: savedID)
        }
    }

    private static func describe(_ outcome: Polisher.Outcome) -> String {
        switch outcome {
        case .polished: "polished"
        case .skipped(let why): "skipped (\(why))"
        case .fellBack(let why): "pasted RAW (\(why))"
        }
    }

    // MARK: Pasting

    private func paste(_ text: String, source: SourceApp?, savedID: UUID?) {
        guard !text.isEmpty else { return }

        let front = NSWorkspace.shared.frontmostApplication?.bundleIdentifier
        if let source, front != source.bundleID {
            print("[Paster] Note: you started in \(source.name), but \(front ?? "another app") is in front now. Pasting there.")
        }
        let space = needsLeadingSpace(before: text, in: front)
        guard Paster.paste(space ? " " + text : text) else { return }
        print(space ? "[Paster] Pasted (with a space in front)." : "[Paster] Pasted.")
        lastPaste = (front, .now)

        if let savedID {
            database.setPastedText(text, for: savedID)
            reloadHistory()
        }
    }

    /// The app and time of the last paste, for apps that don't share their text.
    @ObservationIgnored private var lastPaste: (bundleID: String?, at: Date)?

    /// True when the new text would otherwise stick to the word before the cursor.
    private func needsLeadingSpace(before text: String, in frontBundleID: String?) -> Bool {
        // Text starting with a space or punctuation joins on as it is.
        guard let first = text.first, first.isLetter || first.isNumber else { return false }

        switch Paster.textBeforeCursor() {
        case .startOfText:
            return false
        case .character(let c):
            // No space after whitespace or an opening bracket/quote.
            if c.isWhitespace || "([{\"'“‘".contains(c) { return false }
            return true
        case .unknown:
            // Can't see the text: assume you're continuing if you dictated here in the last minute.
            guard let lastPaste, lastPaste.bundleID == frontBundleID else { return false }
            return Date.now.timeIntervalSince(lastPaste.at) < 60
        }
    }

    // MARK: Saving

    /// Saves the raw transcript and returns its id, or nil if it wasn't saved.
    @discardableResult
    private func save(_ transcript: Transcript, source: SourceApp?, startedAt: Date, durationMs: Int) -> UUID? {
        guard !transcript.rawText.isEmpty else {
            print("[SpeechCoach] Nothing was heard. Not saved.")
            return nil
        }
        guard !pauseSaving else {
            print("[SpeechCoach] Saving is paused. Not saved.")
            return nil
        }

        let dictation = Dictation(
            id: UUID(),
            createdAt: startedAt,
            durationMs: durationMs,
            sourceAppName: source?.name ?? "Unknown",
            sourceAppBundleID: source?.bundleID ?? "unknown",
            locale: transcript.locale,
            rawText: transcript.rawText,
            words: transcript.words,
            pastedText: nil // Filled in after the paste is sent.
        )
        guard database.insert(dictation) else { return nil }
        print("[SpeechCoach] Saved dictation \(dictation.id).")
        reloadHistory()
        return dictation.id
    }

    // MARK: Export

    /// Writes ~/SpeechCoach/speech-engine/inbox/YYYY-MM-DD.json and shows it in Finder.
    func exportToday() {
        do {
            let (url, count) = try Exporter.exportToday(from: database)
            print("[Export] Wrote \(count) dictation(s) to \(url.path)")
            NSWorkspace.shared.activateFileViewerSelecting([url])
        } catch {
            print("[Export] ERROR: \(error)")
            let alert = NSAlert(error: error)
            alert.messageText = "Export Today failed"
            NSApp.activate()
            alert.runModal()
        }
    }

    /// Runs the coach on today's dictations now.
    func reviewToday() {
        Task { await reviewer.review(database: database) }
    }

    func reloadHistory() {
        history = database.recent()
    }

    private func printTranscript(_ transcript: Transcript, source: SourceApp?, durationMs: Int) {
        print("""

        ===== DICTATION (\(transcript.locale)) =====
        SOURCE APP: \(source?.name ?? "?") (\(source?.bundleID ?? "?"))
        HELD: \(durationMs) ms
        RAW: \(transcript.rawText)
        WORDS:
        """)
        for word in transcript.words {
            let start = word.startMs.map(String.init) ?? "?"
            let end = word.endMs.map(String.init) ?? "?"
            let confidence = word.confidence.map { String(format: "%.2f", $0) } ?? "?"
            let flag = word.isLowConfidence ? "  <-- low confidence" : ""
            print("  \(word.word)\t\(start)–\(end) ms\tconfidence \(confidence)\(flag)")
        }
        print("=====================================\n")
    }
}

enum SettingsKey {
    static let localeID = "localeID"
    /// en-US made fewer errors than en-IN in the verbatim tests (2 vs 3 out of 53 words).
    static let defaultLocaleID = "en-US"
    static let talkKey = "talkKey"
}

/// Where SpeechCoach keeps its files: ~/SpeechCoach
enum DataFolder {
    static var url: URL {
        FileManager.default.homeDirectoryForCurrentUser.appending(path: "SpeechCoach", directoryHint: .isDirectory)
    }

    /// Creates the folder if needed and shows it in Finder.
    static func open() {
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        NSWorkspace.shared.open(url)
    }
}
