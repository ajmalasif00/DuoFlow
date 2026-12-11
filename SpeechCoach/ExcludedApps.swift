//
//  ExcludedApps.swift
//  SpeechCoach
//
//  Apps where dictation still pastes, but nothing is saved.
//

import AppKit
import UniformTypeIdentifiers

struct ExcludedApp: Codable, Hashable, Identifiable {
    let name: String
    let bundleID: String
    var id: String { bundleID }
}

@Observable
final class ExcludedApps {
    private static let key = "excludedApps"

    /// The starting list. 1Password's IDs are included even though
    /// it isn't installed, so it's covered if you install it later.
    static let defaults: [ExcludedApp] = [
        ExcludedApp(name: "1Password", bundleID: "com.1password.1password"),
        ExcludedApp(name: "1Password 7", bundleID: "com.agilebits.onepassword7"),
        ExcludedApp(name: "Keychain Access", bundleID: "com.apple.keychainaccess"),
        ExcludedApp(name: "Passwords", bundleID: "com.apple.Passwords"),
    ]

    private(set) var apps: [ExcludedApp]

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.key),
           let saved = try? JSONDecoder().decode([ExcludedApp].self, from: data) {
            apps = saved
        } else {
            apps = Self.defaults
        }
    }

    func contains(bundleID: String) -> Bool {
        apps.contains { $0.bundleID == bundleID }
    }

    func remove(_ app: ExcludedApp) {
        apps.removeAll { $0 == app }
        persist()
    }

    /// Lets you pick an app from /Applications to exclude.
    func addWithPicker() {
        let panel = NSOpenPanel()
        panel.title = "Choose an App to Exclude"
        panel.prompt = "Exclude"
        panel.allowedContentTypes = [.application]
        panel.allowsMultipleSelection = true
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        NSApp.activate()
        guard panel.runModal() == .OK else { return }

        for url in panel.urls {
            guard let bundle = Bundle(url: url), let bundleID = bundle.bundleIdentifier else { continue }
            guard !contains(bundleID: bundleID) else { continue }
            let name = FileManager.default.displayName(atPath: url.path).replacingOccurrences(of: ".app", with: "")
            apps.append(ExcludedApp(name: name, bundleID: bundleID))
        }
        persist()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(apps) {
            UserDefaults.standard.set(data, forKey: Self.key)
        }
    }
}
