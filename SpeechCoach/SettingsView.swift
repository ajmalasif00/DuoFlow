//
//  SettingsView.swift
//  SpeechCoach
//
//  Language for now. Talk key and excluded apps arrive in later steps.
//

import SwiftUI

struct SettingsView: View {
    @AppStorage(SettingsKey.localeID) private var localeID = "en-IN"

    var body: some View {
        Form {
            Picker("Language", selection: $localeID) {
                Text("English (India) — en-IN").tag("en-IN")
                Text("English (US) — en-US").tag("en-US")
            }
            Text("If en-IN isn't supported on this Mac, SpeechCoach uses en-US and says so in the console. Takes effect on your next dictation.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(24)
        .frame(width: 420)
    }
}
