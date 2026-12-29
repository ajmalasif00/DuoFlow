//
//  DashboardWindow.swift
//  SpeechCoach
//
//  The dashboard's root: sidebar, the current section, and moments on top.
//

import SwiftUI

struct DashboardWindow: View {
    @Environment(DashboardStore.self) private var store
    @Environment(DashboardNavigation.self) private var navigation
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            NavigationSplitView(columnVisibility: .constant(.all)) {
                SidebarView()
                    .frame(minWidth: 220)
                    .toolbar(removing: .sidebarToggle)
                    .navigationSplitViewColumnWidth(min: 220, ideal: 220, max: 220)
            } detail: {
                detail
            }
            // While a moment is open, the page behind it is out of reach.
            .disabled(store.moment != nil)
            .accessibilityHidden(store.moment != nil)

            if let moment = store.moment {
                MomentView(moment: moment)
                    .id(moment.id)
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .animation(Theme.Motion.change(reduceMotion: reduceMotion), value: store.moment)
        .toolbarVisibility(store.moment == nil ? .automatic : .hidden, for: .windowToolbar)
        .tint(Theme.Colors.board)
        .frame(minWidth: 960, minHeight: 640)
        .task { await store.refresh() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            Task { await store.refresh() }
        }
    }

    private var detail: some View {
        @Bindable var navigation = navigation
        let section = navigation.section
        return NavigationStack(path: Binding(
            get: { navigation.paths[section] ?? [] },
            set: { navigation.paths[section] = $0 }
        )) {
            page(section)
                .navigationTitle(section.name)
                .navigationDestination(for: DashboardRoute.self) { destination($0) }
        }
        .id(section)
        // Every page already shows its own title.
        .toolbar(removing: .title)
        #if DEBUG
        .toolbar { ToolbarItem(placement: .primaryAction) { DebugMenu() } }
        #endif
    }

    @ViewBuilder private func page(_ section: DashboardSection) -> some View {
        if let snapshot = store.snapshot {
            switch section {
            case .journey: JourneyView(snapshot: snapshot)
            case .profile: ProfileView(snapshot: snapshot)
            case .training: TrainingView(snapshot: snapshot)
            case .words: WordsView(snapshot: snapshot)
            }
        } else {
            // Loading takes a blink; a plain page avoids a flash of empty states.
            Theme.Colors.background
        }
    }

    @ViewBuilder private func destination(_ route: DashboardRoute) -> some View {
        switch route {
        case .area(let area): AreaDetailView(area: area).navigationTitle(area.name)
        case .aspect(let id): AspectDetailView(id: id).navigationTitle("Aspect")
        case .word(let id): WordDetailView(id: id).navigationTitle("Word")
        case .trail: EvolutionTrailView().navigationTitle("Evolution trail")
        }
    }
}

enum DockIcon {
    static func show() { if NSApp.activationPolicy() != .regular { NSApp.setActivationPolicy(.regular) } }
    static func hide() { NSApp.setActivationPolicy(.accessory) }
}

/// Shows the Dock icon only while the dashboard window is open.
struct DockIconWhileOpen: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView { DockIconView() }
    func updateNSView(_ nsView: NSView, context: Context) {}

    private final class DockIconView: NSView {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            NotificationCenter.default.removeObserver(self)
            guard let window else { return }
            DockIcon.show()
            // SwiftUI keeps the closed window and shows the same one again, so also
            // watch for it coming back into view.
            let center = NotificationCenter.default
            center.addObserver(self, selector: #selector(changed), name: NSWindow.didBecomeKeyNotification, object: window)
            center.addObserver(self, selector: #selector(changed), name: NSWindow.didChangeOcclusionStateNotification, object: window)
            center.addObserver(self, selector: #selector(closed), name: NSWindow.willCloseNotification, object: window)
        }

        @objc private func changed() { if window?.isVisible == true { DockIcon.show() } }
        @objc private func closed() { DockIcon.hide() }
    }
}
