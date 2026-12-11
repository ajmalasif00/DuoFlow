//
//  SettingsView.swift
//  SpeechCoach
//
//  Placeholder. Locale, hotkey and excluded apps arrive in later steps.
//

import SwiftUI

struct SettingsView: View {
    var body: some View {
        Form {
            Text("Settings will appear here in later steps: the language (en-IN or en-US), the talk key, and excluded apps.")
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(24)
        .frame(width: 420)
    }
}
