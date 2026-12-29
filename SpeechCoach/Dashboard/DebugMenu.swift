#if DEBUG
import SwiftUI

/// Debug builds only: switch mock data, and try growth, moments and notifications.
struct DebugMenu: View {
    @Environment(DashboardStore.self) private var store
    @Environment(DashboardNotifications.self) private var notifications

    var body: some View {
        Menu("Debug", systemImage: "ladybug") {
            Section("Data") {
                sourceButton("Real data", .real)
                ForEach(MockDashboardSource.Kind.allCases, id: \.self) { sourceButton($0.name, .mock($0)) }
            }
            Section("Growth (mock data only)") {
                Button("18 active days") { store.debugGrowth(activeDays: 18, achieved: 2) }
                Button("60 active days, 1 aspect achieved") { store.debugGrowth(activeDays: 60, achieved: 1) }
                Button("Reach the next level") { store.debugReachNextLevel() }
            }
            .disabled(store.source == .real)
            Menu("Show moment") {
                ForEach(Moment.Kind.allCases, id: \.self) { kind in
                    Button(kind.rawValue) { store.present(Moment(id: "debug-\(kind.rawValue)", kind: kind)) }
                }
            }
            Menu("Send notification") {
                ForEach(DashboardNotifications.Kind.allCases, id: \.self) { kind in
                    Button(kind.title) { notifications.post(kind) }
                }
            }
        }
    }

    private func sourceButton(_ name: String, _ source: DashboardStore.Source) -> some View {
        Button { Task { await store.use(source) } } label: {
            if store.source == source { Label(name, systemImage: "checkmark") } else { Text(name) }
        }
    }
}
#endif
