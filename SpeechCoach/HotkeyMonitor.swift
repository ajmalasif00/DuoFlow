//
//  HotkeyMonitor.swift
//  SpeechCoach
//
//  Push-to-talk: tells AppState when the talk key goes down and up.
//  Default: hold Right Option. Fallback: hold ⌥Space.
//

import AppKit
import Carbon.HIToolbox

enum TalkKey: String, CaseIterable {
    case rightOption
    case optionSpace

    var label: String {
        switch self {
        case .rightOption: "Hold Right Option"
        case .optionSpace: "Hold ⌥Space"
        }
    }
}

final class HotkeyMonitor {
    var onPress: () -> Void = {}
    var onRelease: () -> Void = {}

    private var isDown = false

    // Right Option
    private var globalMonitor: Any?
    private var localMonitor: Any?

    // ⌥Space
    private var hotKeyRef: EventHotKeyRef?
    private var handlerRef: EventHandlerRef?

    func use(_ key: TalkKey) {
        stopAll()
        switch key {
        case .rightOption: startRightOption()
        case .optionSpace: startOptionSpace()
        }
        print("[Hotkey] Talk key: \(key.label)")
    }

    // MARK: Right Option

    /// Watches modifier keys everywhere. Seeing keys in other apps needs
    /// Accessibility permission; without it macOS silently sends nothing.
    private func startRightOption() {
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.handleFlagsChanged(event)
        }
        // Also catch it when SpeechCoach's own window is in front.
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.handleFlagsChanged(event)
            return event
        }
    }

    private func handleFlagsChanged(_ event: NSEvent) {
        guard event.keyCode == UInt16(kVK_RightOption) else { return }
        // 0x40 is macOS's "right Option key is down" bit, so holding
        // the left Option key doesn't count.
        let rightOptionBit: UInt = 0x40
        let down = event.modifierFlags.rawValue & rightOptionBit != 0
        setDown(down)
    }

    // MARK: ⌥Space

    /// A regular system shortcut. It reports press and release,
    /// and stops ⌥Space from typing a space into the app.
    private func startOptionSpace() {
        var eventTypes = [
            EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed)),
            EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyReleased)),
        ]
        InstallEventHandler(
            GetApplicationEventTarget(),
            hotKeyEventHandler,
            eventTypes.count,
            &eventTypes,
            Unmanaged.passUnretained(self).toOpaque(),
            &handlerRef
        )

        let hotKeyID = EventHotKeyID(signature: OSType(0x5350_4348), id: 1) // "SPCH"
        let status = RegisterEventHotKey(
            UInt32(kVK_Space),
            UInt32(optionKey),
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )
        if status != noErr {
            print("[Hotkey] Could not register ⌥Space (error \(status)). Another app may be using it.")
        }
    }

    fileprivate func handleHotKeyEvent(kind: UInt32) {
        setDown(kind == UInt32(kEventHotKeyPressed))
    }

    // MARK: Shared

    private func setDown(_ down: Bool) {
        guard down != isDown else { return }
        isDown = down
        if down { onPress() } else { onRelease() }
    }

    private func stopAll() {
        if let globalMonitor { NSEvent.removeMonitor(globalMonitor) }
        if let localMonitor { NSEvent.removeMonitor(localMonitor) }
        if let hotKeyRef { UnregisterEventHotKey(hotKeyRef) }
        if let handlerRef { RemoveEventHandler(handlerRef) }
        globalMonitor = nil
        localMonitor = nil
        hotKeyRef = nil
        handlerRef = nil
        isDown = false
    }
}

/// Carbon calls this plain C function for ⌥Space presses and releases,
/// on the main thread.
private func hotKeyEventHandler(_: EventHandlerCallRef?, event: EventRef?, userData: UnsafeMutableRawPointer?) -> OSStatus {
    guard let event, let userData else { return OSStatus(eventNotHandledErr) }
    let kind = GetEventKind(event)
    let monitor = Unmanaged<HotkeyMonitor>.fromOpaque(userData).takeUnretainedValue()
    MainActor.assumeIsolated {
        monitor.handleHotKeyEvent(kind: kind)
    }
    return noErr
}
