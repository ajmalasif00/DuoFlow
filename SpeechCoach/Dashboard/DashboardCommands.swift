import SwiftUI

/// Menu bar commands while the dashboard is open: ⌘1–4 for the sections, ⌘, for Settings.
struct DashboardCommands: Commands {
    let navigation: DashboardNavigation
    @Environment(\.openWindow) private var openWindow

    var body: some Commands {
        CommandGroup(replacing: .newItem) {}
        CommandGroup(replacing: .appSettings) {
            Button("Settings…") { openWindow(id: WindowID.settings) }
                .keyboardShortcut(",")
        }
        CommandMenu("Go") {
            ForEach(Array(DashboardSection.allCases.enumerated()), id: \.element) { index, section in
                Button(section.name) { navigation.show(section) }
                    .keyboardShortcut(KeyEquivalent(Character("\(index + 1)")))
            }
        }
    }
}
