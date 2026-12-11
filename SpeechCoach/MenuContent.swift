//
//  MenuContent.swift
//  SpeechCoach
//
//  The menu that drops down from the menu bar icon.
//

import SwiftUI

struct MenuContent: View {
    @Environment(AppState.self) private var appState
    @Environment(Permissions.self) private var permissions
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        @Bindable var appState = appState

        Text("Status: \(appState.phase.label)")

        Text(lastTranscriptPreview)

        Divider()

        Button("Open History") {
            openWindow(id: WindowID.history)
            NSApp.activate()
        }
        // Export arrives in Step 6.
        Button("Export Today") {}
            .disabled(true)
        Button("Open Data Folder") {
            DataFolder.open()
        }

        Divider()

        Toggle("Pause Saving", isOn: $appState.pauseSaving)

        Button(permissions.allGranted ? "Permissions…" : "Finish Setup…") {
            openWindow(id: WindowID.setup)
            NSApp.activate()
        }

        SettingsLink {
            Text("Settings…")
        }
        .keyboardShortcut(",")

        #if DEBUG
        Divider()
        // A backup for the talk key, handy if the hotkey misbehaves.
        // Results print to Xcode's console. Removed from release builds.
        switch appState.phase {
        case .idle:
            Button("Debug: Start Test Recording") { appState.talkKeyPressed() }
        case .listening:
            Button("Debug: Stop Test Recording") { appState.talkKeyReleased() }
        case .transcribing:
            Button("Debug: Transcribing…") {}.disabled(true)
        }
        #endif

        Divider()

        Button("Quit SpeechCoach") {
            NSApp.terminate(nil)
        }
        .keyboardShortcut("q")
    }

    /// The first ~60 characters of the last transcript.
    private var lastTranscriptPreview: String {
        guard let text = appState.lastTranscript, !text.isEmpty else {
            return "No dictations yet"
        }
        return text.count > 60 ? "Last: " + text.prefix(60) + "…" : "Last: " + text
    }
}
