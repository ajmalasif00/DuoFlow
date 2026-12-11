//
//  Permissions.swift
//  SpeechCoach
//
//  Checks and requests the three permissions SpeechCoach needs:
//  Microphone, Speech Recognition and Accessibility (for pasting).
//

import AVFoundation
import ApplicationServices
import AppKit
import Speech

@Observable
final class Permissions {
    var microphone = false
    var speech = false
    var accessibility = false

    var allGranted: Bool { microphone && speech && accessibility }

    init() {
        refresh()
    }

    /// Re-reads the current status of every permission.
    func refresh() {
        microphone = AVCaptureDevice.authorizationStatus(for: .audio) == .authorized
        speech = SFSpeechRecognizer.authorizationStatus() == .authorized
        accessibility = AXIsProcessTrusted()
    }

    // MARK: Requests

    func requestMicrophone() async {
        if AVCaptureDevice.authorizationStatus(for: .audio) == .notDetermined {
            _ = await AVCaptureDevice.requestAccess(for: .audio)
        } else {
            // Already denied once: macOS won't ask again, so open Settings.
            openSettingsPane("Privacy_Microphone")
        }
        refresh()
    }

    func requestSpeech() async {
        if SFSpeechRecognizer.authorizationStatus() == .notDetermined {
            _ = await Self.askForSpeechAuthorization()
        } else {
            openSettingsPane("Privacy_SpeechRecognition")
        }
        refresh()
    }

    /// Accessibility has no pop-up of its own: the user turns it on in
    /// System Settings. This opens the right pane and adds SpeechCoach to the list.
    func requestAccessibility() {
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        if !AXIsProcessTrustedWithOptions(options) {
            openSettingsPane("Privacy_Accessibility")
        }
        refresh()
    }

    // MARK: Helpers

    /// Runs off the main thread, because Apple calls this completion
    /// handler on a background queue.
    nonisolated private static func askForSpeechAuthorization() async -> SFSpeechRecognizerAuthorizationStatus {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status)
            }
        }
    }

    private func openSettingsPane(_ anchor: String) {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?\(anchor)") {
            NSWorkspace.shared.open(url)
        }
    }
}
