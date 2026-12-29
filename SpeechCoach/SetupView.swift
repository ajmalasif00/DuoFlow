//
//  SetupView.swift
//  SpeechCoach
//
//  The first-launch window. Explains each permission in one sentence
//  before macOS shows its own prompt.
//

import SwiftUI

struct SetupView: View {
    @Environment(Permissions.self) private var permissions
    @Environment(\.dismissWindow) private var dismissWindow
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Space.l) {
            VStack(alignment: .leading, spacing: Theme.Space.xxs) {
                Text("Set up DuoFlow")
                    .font(.title2.bold())
                Text("DuoFlow needs three permissions. Dictation and polish stay on this Mac. The evening review sends that day's text to Anthropic through Claude Code; you can turn it off in Settings.")
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            PermissionRow(
                symbol: "mic",
                title: "Microphone",
                explanation: "To hear you while you hold the talk key. Audio is never saved.",
                granted: permissions.microphone
            ) {
                Task { await permissions.requestMicrophone() }
            }

            PermissionRow(
                symbol: "waveform",
                title: "Speech Recognition",
                explanation: "To turn your speech into text on this Mac.",
                granted: permissions.speech
            ) {
                Task { await permissions.requestSpeech() }
            }

            PermissionRow(
                symbol: "accessibility",
                title: "Accessibility",
                explanation: "To paste the text where your cursor is. Turn on DuoFlow in the System Settings list that opens.",
                granted: permissions.accessibility
            ) {
                permissions.requestAccessibility()
            }

            HStack {
                Spacer()
                Button("Done") {
                    dismissWindow()
                    // The first time, carry on to the Welcome moment.
                    if !DashboardMemory.loadSaved().seenMoments.contains("welcome") {
                        openWindow(id: WindowID.dashboard)
                    }
                }
                    .keyboardShortcut(.defaultAction)
                    .disabled(!permissions.allGranted)
            }
        }
        .padding(Theme.Space.xl)
        .frame(width: 460)
        // Accessibility changes in System Settings send no notification,
        // so check every second while this window is open.
        .task {
            while !Task.isCancelled {
                permissions.refresh()
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }
}

private struct PermissionRow: View {
    let symbol: String
    let title: String
    let explanation: String
    let granted: Bool
    let grant: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Space.s) {
            Image(systemName: symbol)
                .font(.title2)
                .frame(width: 28)
                .foregroundStyle(.tint)

            VStack(alignment: .leading, spacing: Theme.Space.tight) {
                Text(title).font(.headline)
                Text(explanation)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: Theme.Space.s)

            if granted {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(Theme.Status.good)
                    .accessibilityLabel("Granted")
            } else {
                Button("Grant", action: grant)
            }
        }
    }
}
