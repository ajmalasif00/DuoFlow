//
//  SnapshotExporter.swift
//  Debug builds only. Saves screens as PNG files, in light and dark mode, so a design
//  system change can be compared with how the app looked before. macOS.
//

#if DEBUG && os(macOS)
import AppKit
import SwiftUI

@MainActor
enum SnapshotExporter {
    /// Draws `view` off screen and saves `<name>-light.png` and `<name>-dark.png`.
    /// `settle` gives `.task` and entry animations time to finish.
    static func save(_ name: String, size: CGSize, to folder: URL, settle: Duration = .seconds(2),
                     @ViewBuilder view: () -> some View) async throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for (mode, look, scheme) in [("light", NSAppearance.Name.aqua, ColorScheme.light), ("dark", .darkAqua, .dark)] {
            let host = NSHostingView(rootView: view()
                .frame(width: size.width, height: size.height)
                .environment(\.colorScheme, scheme))
            let window = NSWindow(contentRect: CGRect(origin: .zero, size: size), styleMask: .borderless, backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.appearance = NSAppearance(named: look)
            window.contentView = host
            host.layoutSubtreeIfNeeded()
            try await Task.sleep(for: settle)

            guard let image = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size.width) * 2, pixelsHigh: Int(size.height) * 2,
                                               bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else { continue }
            image.size = size
            host.cacheDisplay(in: host.bounds, to: image)
            try image.representation(using: .png, properties: [:])?.write(to: folder.appending(path: "\(name)-\(mode).png"))
            window.close()
        }
    }
}
#endif
