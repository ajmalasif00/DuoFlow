import SwiftUI

/// Previews only: gives a screen a mock snapshot and everything it reads from the environment.
struct DashboardPreview<Content: View>: View {
    let kind: MockDashboardSource.Kind
    @ViewBuilder let content: (DashboardSnapshot) -> Content
    @State private var store: DashboardStore

    init(_ kind: MockDashboardSource.Kind, @ViewBuilder content: @escaping (DashboardSnapshot) -> Content) {
        self.kind = kind
        self.content = content
        _store = State(initialValue: DashboardStore(source: .mock(kind)))
    }

    var body: some View {
        ZStack {
            if let snapshot = store.snapshot { content(snapshot) }
        }
        .task { await store.refresh() }
        .environment(store)
        .environment(DashboardNavigation())
        .environment(PracticeSession())
        .frame(width: 980, height: 820)
    }
}
