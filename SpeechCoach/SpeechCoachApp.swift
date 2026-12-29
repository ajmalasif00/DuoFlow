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

    // The dashboard
    @State private var store = DashboardStore()
    @State private var navigation = DashboardNavigation()
    @State private var practice = PracticeSession()
    @State private var notifications = DashboardNotifications()

    var body: some Scene {
        // The menu bar icon and its menu.
        MenuBarExtra {
            MenuContent()
                .environment(appState)
                .environment(permissions)
        } label: {
            MenuBarIcon(appState: appState, store: store, navigation: navigation,
                        practice: practice, notifications: notifications)
        }

        // First-launch setup window. It opens by itself at launch
        // only if a permission is still missing.
        Window("Set Up DuoFlow", id: WindowID.setup) {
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

        // One dashboard window. It opens only when asked for.
        Window("DuoFlow", id: WindowID.dashboard) {
            DashboardWindow()
                .environment(store)
                .environment(navigation)
                .environment(practice)
                .environment(notifications)
                .background(DockIconWhileOpen())
                .bringsWindowToFront()
        }
        .defaultSize(width: 1200, height: 820)
        .windowResizability(.contentMinSize)
        .defaultLaunchBehavior(.suppressed)
        .restorationBehavior(.disabled)
        .commands { DashboardCommands(navigation: navigation) }
    }
}

/// The menu bar icon. It's always on screen, so it also connects the dashboard
/// to the rest of the app: notification clicks, new dictations and finished reviews.
private struct MenuBarIcon: View {
    let appState: AppState
    let store: DashboardStore
    let navigation: DashboardNavigation
    let practice: PracticeSession
    let notifications: DashboardNotifications
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Image(systemName: appState.phase.symbolName)
            .task {
                practice.isDictating = { appState.phase != .idle }
                notifications.onOpen = openFromNotification
                notifications.install()
                await refresh()
            }
            .onChange(of: navigation.openRequests) {
                DockIcon.show()
                NSApp.activate()
                openWindow(id: WindowID.dashboard)
            }
            .onChange(of: appState.phase) { _, phase in
                // Dictation always wins the microphone.
                if phase == .listening { practice.cancel() }
                if phase == .idle { Task { await refresh() } }
            }
            .onChange(of: appState.reviewer.status) { Task { await refresh() } }
    }

    private func refresh() async {
        await store.refresh()
        if store.source == .real, let snapshot = store.snapshot {
            notifications.update(for: snapshot, waiting: store.momentQueue)
        }
    }

    private func openFromNotification(_ kind: DashboardNotifications.Kind?) {
        navigation.requestWindow()
        Task {
            await store.refresh()
            switch kind {
            case .profile: store.presentWaiting(.profileReveal)
            case .week: store.presentWaiting(.weeklyCheckIn)
            case .upgrade, .day, nil: break
            }
        }
    }
}

enum WindowID {
    static let setup = "setup"
    static let history = "history"
    static let settings = "settings"
    static let recap = "recap"
    static let dashboard = "dashboard"
}
