//
//  SettingsView.swift
//  SpeechCoach
//
//  Talk key, language and excluded apps.
//

import SwiftUI

struct SettingsView: View {
    @AppStorage(SettingsKey.localeID) private var localeID = SettingsKey.defaultLocaleID
    @AppStorage(SettingsKey.talkKey) private var talkKey = TalkKey.rightOption.rawValue
    @Environment(AppState.self) private var appState

    var body: some View {
        Form {
            Section {
                Picker("Talk key", selection: $talkKey) {
                    ForEach(TalkKey.allCases, id: \.rawValue) { key in
                        Text(key.label).tag(key.rawValue)
                    }
                }
                .onChange(of: talkKey) { appState.applyTalkKeySetting() }

                Picker("Language", selection: $localeID) {
                    Text("English (US) — en-US").tag("en-US")
                    Text("English (India) — en-IN").tag("en-IN")
                }
            } footer: {
                Text("Language changes take effect on your next dictation.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            PolishSettingsSection()

            Section {
                ForEach(appState.excludedApps.apps) { app in
                    ExcludedAppRow(app: app) {
                        appState.excludedApps.remove(app)
                    }
                }
                Button("Add App…") {
                    appState.excludedApps.addWithPicker()
                }
            } header: {
                Text("Excluded apps")
            } footer: {
                Text("In these apps, dictation still pastes, but nothing is saved to History or printed to the console.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .frame(width: 460)
        .fixedSize(horizontal: false, vertical: true)
    }
}

private struct ExcludedAppRow: View {
    let app: ExcludedApp
    let remove: () -> Void

    private var appURL: URL? {
        NSWorkspace.shared.urlForApplication(withBundleIdentifier: app.bundleID)
    }

    var body: some View {
        HStack(spacing: 8) {
            if let appURL {
                Image(nsImage: NSWorkspace.shared.icon(forFile: appURL.path))
                    .resizable()
                    .frame(width: 20, height: 20)
            } else {
                Image(systemName: "app.dashed")
                    .frame(width: 20, height: 20)
                    .foregroundStyle(.secondary)
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(app.name)
                Text(appURL == nil ? "\(app.bundleID) · not installed" : app.bundleID)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button(role: .destructive, action: remove) {
                Image(systemName: "minus.circle")
            }
            .buttonStyle(.borderless)
            .help("Remove from excluded apps")
        }
    }
}
