import Foundation
import AppKit
import ApplicationServices

/// Service for replacing detected text in other applications using the Accessibility API
class TextReplacementService {
    static let shared = TextReplacementService()

    private init() {}

    /// Replace the detected text with a reframed suggestion in the frontmost app
    /// - Parameters:
    ///   - originalText: The original self-critical text that was detected
    ///   - replacementText: The reframed suggestion to replace it with
    /// - Returns: True if replacement was successful
    @discardableResult
    func replaceText(original originalText: String, with replacementText: String) -> Bool {
        Debug.log("Replace", "Attempting to replace '\(originalText)' with '\(replacementText)'")

        // Get the focused element in the frontmost app
        guard let focusedElement = getFocusedTextElement() else {
            Debug.log("Replace", "Could not get focused text element")
            return replaceViaClipboard(replacementText)
        }

        // Try to get the current text value
        var textValue: AnyObject?
        let textResult = AXUIElementCopyAttributeValue(focusedElement, kAXValueAttribute as CFString, &textValue)

        guard textResult == .success, let currentText = textValue as? String else {
            Debug.log("Replace", "Could not get text value from element")
            return replaceViaClipboard(replacementText)
        }

        Debug.log("Replace", "Current text in field: '\(currentText.suffix(100))'")

        // Find the original text in the current text
        guard let range = currentText.range(of: originalText, options: [.caseInsensitive, .backwards]) else {
            Debug.log("Replace", "Original text not found in field")
            return replaceViaClipboard(replacementText)
        }

        // Create the new text with replacement
        var newText = currentText
        newText.replaceSubrange(range, with: replacementText)

        // Try to set the new value
        let setResult = AXUIElementSetAttributeValue(focusedElement, kAXValueAttribute as CFString, newText as CFTypeRef)

        if setResult == .success {
            Debug.log("Replace", "Successfully replaced text via Accessibility API")
            return true
        } else {
            Debug.log("Replace", "AX set failed with error: \(setResult.rawValue), falling back to clipboard")
            return replaceViaClipboard(replacementText)
        }
    }

    /// Get the currently focused text element
    private func getFocusedTextElement() -> AXUIElement? {
        // Get the frontmost application
        guard let frontApp = NSWorkspace.shared.frontmostApplication else {
            Debug.log("Replace", "No frontmost application")
            return nil
        }

        let appElement = AXUIElementCreateApplication(frontApp.processIdentifier)

        // Get the focused UI element
        var focusedElement: AnyObject?
        let focusResult = AXUIElementCopyAttributeValue(appElement, kAXFocusedUIElementAttribute as CFString, &focusedElement)

        guard focusResult == .success, let element = focusedElement else {
            Debug.log("Replace", "Could not get focused element")
            return nil
        }

        // Verify it's an AXUIElement
        guard CFGetTypeID(element) == AXUIElementGetTypeID() else {
            Debug.log("Replace", "Focused element is not an AXUIElement")
            return nil
        }

        // Check if this element supports text value
        var role: AnyObject?
        AXUIElementCopyAttributeValue(element as! AXUIElement, kAXRoleAttribute as CFString, &role)
        Debug.log("Replace", "Focused element role: \(role as? String ?? "unknown")")

        return (element as! AXUIElement)
    }

    /// Fallback: Replace text using clipboard and keyboard simulation
    private func replaceViaClipboard(_ replacementText: String) -> Bool {
        Debug.log("Replace", "Using clipboard fallback method")

        // Save current clipboard
        let pasteboard = NSPasteboard.general
        let oldContents = pasteboard.string(forType: .string)

        // Put replacement text on clipboard
        pasteboard.clearContents()
        pasteboard.setString(replacementText, forType: .string)

        // Simulate Cmd+A to select all, then Cmd+V to paste
        // This is a bit aggressive - it selects all text in the field
        simulateKeyPress(key: .a, modifiers: .maskCommand)  // Select all
        usleep(50000)  // 50ms delay
        simulateKeyPress(key: .v, modifiers: .maskCommand)  // Paste

        // Restore old clipboard after a delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            if let old = oldContents {
                pasteboard.clearContents()
                pasteboard.setString(old, forType: .string)
            }
        }

        Debug.log("Replace", "Clipboard replacement attempted")
        return true
    }

    /// Simulate a key press
    private func simulateKeyPress(key: KeyCode, modifiers: CGEventFlags) {
        let source = CGEventSource(stateID: .hidSystemState)

        // Key down
        if let keyDown = CGEvent(keyboardEventSource: source, virtualKey: key.rawValue, keyDown: true) {
            keyDown.flags = modifiers
            keyDown.post(tap: .cghidEventTap)
        }

        // Key up
        if let keyUp = CGEvent(keyboardEventSource: source, virtualKey: key.rawValue, keyDown: false) {
            keyUp.flags = modifiers
            keyUp.post(tap: .cghidEventTap)
        }
    }

    /// Common key codes
    private enum KeyCode: CGKeyCode {
        case a = 0
        case v = 9
        case z = 6
    }
}
