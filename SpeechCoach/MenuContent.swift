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

        Button("Open DuoFlow") {
            show(WindowID.dashboard)
        }
        .keyboardShortcut("o")

        Divider()

        Text("Status: \(appState.phase.label)")

        Text(lastTranscriptPreview)

        Divider()

        Button("Open History") {
            show(WindowID.history)
        }
        Button(appState.reviewer.isRunning ? "Reviewing Today…" : "Review Today Now") {
            appState.reviewToday()
        }
        .disabled(appState.reviewer.isRunning)
        Button("Export Today") {
            appState.exportToday()
        }
        Button("Open Data Folder") {
            DataFolder.open()
        }

        Divider()

        Toggle("Pause Saving", isOn: $appState.pauseSaving)

        Button(permissions.allGranted ? "Permissions…" : "Finish Setup…") {
            show(WindowID.setup)
        }

        Button("Settings…") {
            show(WindowID.settings)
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
        case .polishing:
            Button("Debug: Polishing…") {}.disabled(true)
        }
        #endif

        Divider()

        Button("Quit DuoFlow") {
            NSApp.terminate(nil)
        }
        .keyboardShortcut("q")
    }

    /// Opens a window (or finds it if it's already open) and brings it to the front.
    private func show(_ id: String) {
        print("[Window] Opening \(id)")
        if id == WindowID.dashboard { DockIcon.show() }
        NSApp.activate()
        openWindow(id: id)
        // If the window was already open behind other apps, lift it up too.
        DispatchQueue.main.async {
            for window in NSApp.windows where window.identifier?.rawValue.hasPrefix(id) == true {
                window.makeKeyAndOrderFront(nil)
                window.orderFrontRegardless()
            }
        }
    }

    /// The first ~60 characters of the last transcript.
    private var lastTranscriptPreview: String {
        guard let text = appState.lastTranscript, !text.isEmpty else {
            return "No dictations yet"
        }
        return text.count > 60 ? "Last: " + text.prefix(60) + "…" : "Last: " + text
    }
}
