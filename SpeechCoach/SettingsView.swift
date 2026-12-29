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

            EveningReviewSection()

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
        HStack(spacing: Theme.Space.xs) {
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

/// Phase 2b: when the coach reviews your day.
private struct EveningReviewSection: View {
    @AppStorage(Reviewer.Key.enabled) private var enabled = true
    @AppStorage(Reviewer.Key.minutes) private var minutes = 21 * 60

    private var time: Binding<Date> {
        Binding {
            Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
        } set: { date in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
            minutes = (parts.hour ?? 21) * 60 + (parts.minute ?? 0)
        }
    }

    var body: some View {
        Section {
            Toggle("Review my day every evening", isOn: $enabled)
            DatePicker("Time", selection: time, displayedComponents: .hourAndMinute)
                .disabled(!enabled)
        } header: {
            Text("Coach")
        } footer: {
            Text("Exports today's dictations and has Claude review them. This sends that day's text to Anthropic, using your Claude Code account. If your Mac is asleep at this time, the review runs when it wakes.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
