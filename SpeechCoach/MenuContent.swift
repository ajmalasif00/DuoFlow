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

        // History and Export arrive in Steps 4 and 6.
        Button("Open History") {}
            .disabled(true)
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
        // Lets you check the three menu bar icons before
        // the hotkey exists. Removed from release builds.
        Button("Debug: Next Icon State") {
            let all = Phase.allCases
            let next = (all.firstIndex(of: appState.phase)! + 1) % all.count
            appState.phase = all[next]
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
