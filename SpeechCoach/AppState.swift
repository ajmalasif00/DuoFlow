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

    var symbolName: String {
        switch self {
        case .idle: "mic"
        case .listening: "mic.fill"
        case .transcribing: "waveform"
        }
    }

    var label: String {
        switch self {
        case .idle: "Idle"
        case .listening: "Listening"
        case .transcribing: "Transcribing"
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

    /// Recent dictations for the History window, newest first.
    private(set) var history: [Dictation] = []
    @ObservationIgnored private let database = Database()

    @ObservationIgnored private let hotkey = HotkeyMonitor()
    @ObservationIgnored private let pill = LivePill()
    @ObservationIgnored private var startTask: Task<Void, Never>?
    @ObservationIgnored private var pressedAt: Date?
    @ObservationIgnored private var sourceApp: SourceApp?

    /// Holds shorter than this are treated as accidental taps and ignored.
    private let minimumHold: TimeInterval = 0.3

    /// The language chosen in Settings (en-IN by default).
    var localeID: String {
        UserDefaults.standard.string(forKey: SettingsKey.localeID) ?? "en-IN"
    }

    init() {
        hotkey.onPress = { [weak self] in self?.talkKeyPressed() }
        hotkey.onRelease = { [weak self] in self?.talkKeyReleased() }
        applyTalkKeySetting()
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

        phase = .listening
        startTask = Task {
            do {
                try await transcriber.start(localeID: localeID)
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
        phase = .transcribing

        Task {
            // If the model was still loading, wait for that first.
            await startTask?.value
            let transcript = await transcriber.stop()

            if held < minimumHold {
                print("[SpeechCoach] Held for only \(durationMs) ms: treated as an accidental tap, ignored.")
            } else {
                lastTranscript = transcript.rawText
                printTranscript(transcript, source: source, durationMs: durationMs)
                save(transcript, source: source, startedAt: startedAt, durationMs: durationMs)
            }
            phase = .idle
        }
    }

    // MARK: Saving

    /// Saves the raw transcript. Runs before pasting (Step 5),
    /// so a failed paste never loses the text.
    private func save(_ transcript: Transcript, source: SourceApp?, startedAt: Date, durationMs: Int) {
        guard !transcript.rawText.isEmpty else {
            print("[SpeechCoach] Nothing was heard. Not saved.")
            return
        }
        guard !pauseSaving else {
            print("[SpeechCoach] Saving is paused. Not saved.")
            return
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
            pastedText: nil // Filled in once pasting exists (Step 5).
        )
        if database.insert(dictation) {
            print("[SpeechCoach] Saved dictation \(dictation.id).")
            reloadHistory()
        }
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
            let flag = (word.confidence ?? 1) < 0.5 ? "  <-- low confidence" : ""
            print("  \(word.word)\t\(start)–\(end) ms\tconfidence \(confidence)\(flag)")
        }
        print("=====================================\n")
    }
}

enum SettingsKey {
    static let localeID = "localeID"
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
