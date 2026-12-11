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

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Set up SpeechCoach")
                    .font(.title2.bold())
                Text("SpeechCoach needs three permissions. Everything stays on this Mac.")
                    .foregroundStyle(.secondary)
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
                explanation: "To paste the text where your cursor is. Turn on SpeechCoach in the System Settings list that opens.",
                granted: permissions.accessibility
            ) {
                permissions.requestAccessibility()
            }

            HStack {
                Spacer()
                Button("Done") { dismissWindow() }
                    .keyboardShortcut(.defaultAction)
                    .disabled(!permissions.allGranted)
            }
        }
        .padding(24)
        .frame(width: 460)
        .onAppear { NSApp.activate() }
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
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol)
                .font(.title2)
                .frame(width: 28)
                .foregroundStyle(.tint)

            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(explanation)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 12)

            if granted {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.green)
                    .accessibilityLabel("Granted")
            } else {
                Button("Grant", action: grant)
            }
        }
    }
}
