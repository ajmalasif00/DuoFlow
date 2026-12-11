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
