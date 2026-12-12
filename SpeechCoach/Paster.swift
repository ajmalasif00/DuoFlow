//
//  Paster.swift
//  SpeechCoach
//
//  Pastes text where your cursor is:
//  save your clipboard → put the text on it → press ⌘V → put your clipboard back.
//  Sending ⌘V to another app needs Accessibility permission.
//

import AppKit
import ApplicationServices
import Carbon.HIToolbox

enum Paster {
    /// How long to wait before restoring your clipboard. Some apps read the
    /// clipboard a moment after ⌘V, so restoring too soon would paste the old text.
    private static let restoreDelay: Duration = .seconds(1)

    /// Tells clipboard managers not to record SpeechCoach's temporary text.
    /// (A widely used convention: nspasteboard.org)
    private static let transientType = NSPasteboard.PasteboardType("org.nspasteboard.TransientType")

    /// Returns true if ⌘V was sent. It can't know whether the app accepted it.
    @discardableResult
    static func paste(_ text: String) -> Bool {
        guard !text.isEmpty else { return false }
        guard AXIsProcessTrusted() else {
            print("[Paster] Not pasted: Accessibility permission is off. Open Finish Setup… from the menu.")
            return false
        }

        let pasteboard = NSPasteboard.general
        let saved = snapshot(of: pasteboard)

        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        pasteboard.setData(Data(), forType: transientType)
        let ourChangeCount = pasteboard.changeCount

        pressCommandV()

        // Put your clipboard back, unless you've copied something new meanwhile.
        Task {
            try? await Task.sleep(for: restoreDelay)
            guard pasteboard.changeCount == ourChangeCount else {
                print("[Paster] Clipboard changed since pasting, so it was not restored.")
                return
            }
            restore(saved, to: pasteboard)
        }
        return true
    }

    // MARK: Spacing

    /// What comes just before the cursor in the focused text field.
    enum TextBeforeCursor {
        case startOfText          // cursor at the very beginning
        case character(Character) // the character right before the cursor
        case unknown              // this app doesn't share its text
    }

    /// Reads the character before the cursor via Accessibility. Never blocks for long.
    static func textBeforeCursor() -> TextBeforeCursor {
        let system = AXUIElementCreateSystemWide()
        AXUIElementSetMessagingTimeout(system, 0.25)

        var focusedRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(system, kAXFocusedUIElementAttribute as CFString, &focusedRef) == .success,
              let focusedRef, CFGetTypeID(focusedRef) == AXUIElementGetTypeID() else { return .unknown }
        let focused = focusedRef as! AXUIElement
        AXUIElementSetMessagingTimeout(focused, 0.25)

        var rangeRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(focused, kAXSelectedTextRangeAttribute as CFString, &rangeRef) == .success,
              let rangeRef, CFGetTypeID(rangeRef) == AXValueGetTypeID() else { return .unknown }
        var selection = CFRange()
        guard AXValueGetValue(rangeRef as! AXValue, .cfRange, &selection) else { return .unknown }
        if selection.location <= 0 { return .startOfText }

        // Ask for the two UTF-16 units before the cursor (enough for an emoji), keep the last character.
        let length = min(2, selection.location)
        var before = CFRange(location: selection.location - length, length: length)
        guard let beforeValue = AXValueCreate(.cfRange, &before) else { return .unknown }
        var stringRef: CFTypeRef?
        guard AXUIElementCopyParameterizedAttributeValue(focused, kAXStringForRangeParameterizedAttribute as CFString,
                                                        beforeValue, &stringRef) == .success,
              let string = stringRef as? String, let last = string.last else { return .unknown }
        return .character(last)
    }

    // MARK: Keyboard

    private static func pressCommandV() {
        let source = CGEventSource(stateID: .combinedSessionState)
        let vKey = CGKeyCode(kVK_ANSI_V)

        let down = CGEvent(keyboardEventSource: source, virtualKey: vKey, keyDown: true)
        let up = CGEvent(keyboardEventSource: source, virtualKey: vKey, keyDown: false)
        // Only Command, so a still-held Option key can't turn this into ⌥⌘V.
        down?.flags = .maskCommand
        up?.flags = .maskCommand

        down?.post(tap: .cghidEventTap)
        up?.post(tap: .cghidEventTap)
    }

    // MARK: Clipboard

    /// A copy of everything on the clipboard: every item, in every format.
    private static func snapshot(of pasteboard: NSPasteboard) -> [[NSPasteboard.PasteboardType: Data]] {
        (pasteboard.pasteboardItems ?? []).map { item in
            var formats: [NSPasteboard.PasteboardType: Data] = [:]
            for type in item.types {
                if let data = item.data(forType: type) {
                    formats[type] = data
                }
            }
            return formats
        }
    }

    private static func restore(_ saved: [[NSPasteboard.PasteboardType: Data]], to pasteboard: NSPasteboard) {
        pasteboard.clearContents()
        let items = saved.map { formats in
            let item = NSPasteboardItem()
            for (type, data) in formats {
                item.setData(data, forType: type)
            }
            return item
        }
        if !items.isEmpty {
            pasteboard.writeObjects(items)
        }
    }
}
