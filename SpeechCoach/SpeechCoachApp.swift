//
//  SpeechCoachApp.swift
//  SpeechCoach
//
//  The app's entry point. SpeechCoach lives only in the menu bar
//  (no Dock icon: see LSUIElement in the project settings).
//

import SwiftUI

@main
struct SpeechCoachApp: App {
    @State private var appState = AppState()
    @State private var permissions = Permissions()

    var body: some Scene {
        // The menu bar icon and its menu.
        MenuBarExtra {
            MenuContent()
                .environment(appState)
                .environment(permissions)
        } label: {
            MenuBarIcon(appState: appState)
        }

        // First-launch setup window. It opens by itself at launch
        // only if a permission is still missing.
        Window("Set Up SpeechCoach", id: WindowID.setup) {
            SetupView()
                .environment(permissions)
                .bringsWindowToFront()
        }
        .windowResizability(.contentSize)
        .defaultLaunchBehavior(permissions.allGranted ? .suppressed : .presented)

        Window("History", id: WindowID.history) {
            HistoryView()
                .environment(appState)
                .bringsWindowToFront()
        }
        .defaultSize(width: 900, height: 560)

        // A regular window rather than SwiftUI's Settings scene: the Settings
        // scene doesn't open reliably from a menu bar menu in an app with no Dock icon.
        Window("Settings", id: WindowID.settings) {
            SettingsView()
                .environment(appState)
                .bringsWindowToFront()
        }
        .windowResizability(.contentSize)

        Window("Recap", id: WindowID.recap) {
            RecapView()
                .environment(appState)
                .bringsWindowToFront()
        }
        .defaultSize(width: 600, height: 680)
    }
}

/// The menu bar icon. It's always on screen, so it also opens the Recap
/// window when a "recap ready" notification is clicked.
private struct MenuBarIcon: View {
    let appState: AppState
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Image(systemName: appState.phase.symbolName)
            .onChange(of: appState.reviewer.recapRequest) {
                NSApp.activate()
                openWindow(id: WindowID.recap)
            }
    }
}

enum WindowID {
    static let setup = "setup"
    static let history = "history"
    static let settings = "settings"
    static let recap = "recap"
}
