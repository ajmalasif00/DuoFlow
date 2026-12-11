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

@Observable
final class AppState {
    var phase: Phase = .idle

    /// The most recent transcript. Filled in from Step 2 onwards.
    var lastTranscript: String?

    /// When on, dictations are still pasted but not saved.
    var pauseSaving: Bool = UserDefaults.standard.bool(forKey: "pauseSaving") {
        didSet { UserDefaults.standard.set(pauseSaving, forKey: "pauseSaving") }
    }

    let transcriber = Transcriber()
    private var startTask: Task<Void, Never>?

    /// The language chosen in Settings (en-IN by default).
    var localeID: String {
        UserDefaults.standard.string(forKey: SettingsKey.localeID) ?? "en-IN"
    }

    // MARK: Listening
    // In Step 2 these are triggered from a Debug menu item.
    // In Step 3 the Right Option key will call them.

    func startListening() {
        guard phase == .idle else { return }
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

    func stopListening() {
        guard phase == .listening else { return }
        phase = .transcribing
        Task {
            // If the model was still loading, wait for that first.
            await startTask?.value
            let transcript = await transcriber.stop()

            lastTranscript = transcript.rawText
            printTranscript(transcript)
            phase = .idle
        }
    }

    private func printTranscript(_ transcript: Transcript) {
        print("""

        ===== DICTATION (\(transcript.locale)) =====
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
