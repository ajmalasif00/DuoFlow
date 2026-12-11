//
//  WindowFront.swift
//  SpeechCoach
//
//  SpeechCoach has no Dock icon, so macOS doesn't bring its windows to the
//  front on its own: they can open behind other apps. This makes a window
//  activate the app and come to the front as soon as it appears.
//

import SwiftUI

extension View {
    /// Activates SpeechCoach and brings this view's window to the front when it opens.
    func bringsWindowToFront() -> some View {
        background(FrontWindowHelper())
    }
}

private struct FrontWindowHelper: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView { FrontingView() }
    func updateNSView(_ nsView: NSView, context: Context) {}
}

private final class FrontingView: NSView {
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        guard let window else { return }
        // Wait one moment, so the menu has fully closed first.
        DispatchQueue.main.async {
            NSApp.activate()
            window.makeKeyAndOrderFront(nil)
            // Shows the window on top even if macOS declines to activate the app.
            window.orderFrontRegardless()
        }
    }
}
