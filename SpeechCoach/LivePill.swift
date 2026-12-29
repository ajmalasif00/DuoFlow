//
//  LivePill.swift
//  SpeechCoach
//
//  The small floating pill near the top of the screen that shows
//  live text while you speak. It never takes focus or clicks, so the
//  app you're dictating into stays active.
//

import AppKit
import SwiftUI

final class LivePill {
    private var panel: NSPanel?
    private let size = NSSize(width: 560, height: 64)

    func show(appState: AppState) {
        let panel = panel ?? makePanel(appState: appState)
        self.panel = panel
        panel.setFrameOrigin(topCenterOrigin())
        panel.orderFrontRegardless()
    }

    func hide() {
        panel?.orderOut(nil)
    }

    private func makePanel(appState: AppState) -> NSPanel {
        let panel = NSPanel(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.ignoresMouseEvents = true
        panel.contentView = NSHostingView(rootView: PillView().environment(appState))
        return panel
    }

    /// Top centre of whichever screen the mouse is on.
    private func topCenterOrigin() -> NSPoint {
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { $0.frame.contains(mouse) } ?? NSScreen.main
        let visible = screen?.visibleFrame ?? .zero
        return NSPoint(x: visible.midX - size.width / 2, y: visible.maxY - size.height - 8)
    }
}

private struct PillView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        HStack(spacing: Theme.Space.xs) {
            Image(systemName: appState.phase.symbolName)
                .foregroundStyle(appState.phase == .listening ? Theme.Status.recording : .secondary)
                .symbolEffect(.pulse, isActive: appState.phase == .listening)

            Text(displayText)
                .lineLimit(1)
                .truncationMode(.head)
                .foregroundStyle(appState.transcriber.liveText.isEmpty || appState.phase == .polishing ? .secondary : .primary)
        }
        .font(Theme.Fonts.pill)
        .padding(.horizontal, Theme.Space.pill)
        .padding(.vertical, Theme.Space.xs)
        .glassEffect(.regular, in: .capsule)
        .frame(maxWidth: 520)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var displayText: String {
        if appState.phase == .polishing { return "Polishing…" }
        let live = appState.transcriber.liveText
        if !live.isEmpty { return live }
        return appState.phase == .transcribing ? "Transcribing…" : "Listening…"
    }
}
