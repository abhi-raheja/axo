import Foundation
import AppKit
import ApplicationServices

/// Captures and stores the context of where self-critical text was detected
/// This allows us to modify the text even after focus has shifted
class TextContext {
    static let shared = TextContext()

    /// The AXUIElement of the text field where detection occurred
    private var capturedElement: AXUIElement?

    /// The original text that was detected
    private var capturedText: String?

    /// The app that was active when detection occurred
    private var capturedAppPID: pid_t?

    private init() {}

    /// Capture the current text context at detection time
    func captureContext(detectedText: String) {
        Debug.log("Context", "Capturing context for: '\(detectedText)'")

        // Get the system-wide focused element
        let systemWideElement = AXUIElementCreateSystemWide()

        // Get the focused application
        var focusedApp: AnyObject?
        let appResult = AXUIElementCopyAttributeValue(
            systemWideElement,
            kAXFocusedApplicationAttribute as CFString,
            &focusedApp
        )

        guard appResult == .success,
              let app = focusedApp,
              CFGetTypeID(app) == AXUIElementGetTypeID() else {
            Debug.log("Context", "Failed to get focused app")
            return
        }

        let appElement = app as! AXUIElement

        // Get the app's PID for later reference
        var pid: pid_t = 0
        AXUIElementGetPid(appElement, &pid)
        capturedAppPID = pid
        Debug.log("Context", "Captured app PID: \(pid)")

        // Get the focused UI element within the app
        var focusedElement: AnyObject?
        let elementResult = AXUIElementCopyAttributeValue(
            appElement,
            kAXFocusedUIElementAttribute as CFString,
            &focusedElement
        )

        guard elementResult == .success,
              let element = focusedElement,
              CFGetTypeID(element) == AXUIElementGetTypeID() else {
            Debug.log("Context", "Failed to get focused element")
            return
        }

        capturedElement = (element as! AXUIElement)
        capturedText = detectedText

        // Log what we captured
        var role: AnyObject?
        AXUIElementCopyAttributeValue(capturedElement!, kAXRoleAttribute as CFString, &role)
        Debug.log("Context", "Captured element role: \(role as? String ?? "unknown")")
    }

    /// Apply a replacement using the captured context
    @discardableResult
    func applyReplacement(with newText: String) -> Bool {
        Debug.log("Context", "Applying replacement: '\(newText)'")

        guard let element = capturedElement,
              let originalText = capturedText else {
            Debug.log("Context", "No captured context available")
            return replaceViaClipboard(newText)
        }

        // First, activate the original app
        if let pid = capturedAppPID {
            let app = NSRunningApplication(processIdentifier: pid)
            app?.activate(options: [.activateIgnoringOtherApps])
            // Give the app time to come to foreground
            usleep(100000) // 100ms
        }

        // Try to get the current text value from the captured element
        var textValue: AnyObject?
        let textResult = AXUIElementCopyAttributeValue(element, kAXValueAttribute as CFString, &textValue)

        guard textResult == .success, let currentText = textValue as? String else {
            Debug.log("Context", "Could not get text value from captured element")
            return replaceViaClipboard(newText)
        }

        Debug.log("Context", "Current text in element: '\(currentText.suffix(50))'")

        // Find the original text in the current text
        guard let range = currentText.range(of: originalText, options: [.caseInsensitive, .backwards]) else {
            Debug.log("Context", "Original text not found in element")
            return replaceViaClipboard(newText)
        }

        // Create the new text with replacement
        var replacedText = currentText
        replacedText.replaceSubrange(range, with: newText)

        // Try to set the new value
        let setResult = AXUIElementSetAttributeValue(element, kAXValueAttribute as CFString, replacedText as CFTypeRef)

        if setResult == .success {
            Debug.log("Context", "Successfully replaced text via Accessibility API")
            clearContext()
            return true
        } else {
            Debug.log("Context", "AX set failed with error: \(setResult.rawValue)")
            return replaceViaClipboard(newText)
        }
    }

    /// Fallback: Replace text using clipboard
    private func replaceViaClipboard(_ replacementText: String) -> Bool {
        Debug.log("Context", "Using clipboard fallback")

        // Activate the original app first
        if let pid = capturedAppPID {
            let app = NSRunningApplication(processIdentifier: pid)
            app?.activate(options: [.activateIgnoringOtherApps])
            usleep(200000) // 200ms for app to activate
        }

        // Save current clipboard
        let pasteboard = NSPasteboard.general
        let oldContents = pasteboard.string(forType: .string)

        // Put replacement text on clipboard
        pasteboard.clearContents()
        pasteboard.setString(replacementText, forType: .string)

        // Simulate Cmd+A to select all, then Cmd+V to paste
        simulateKeyPress(key: 0, modifiers: .maskCommand)  // Cmd+A (key code 0 = 'a')
        usleep(50000)  // 50ms delay
        simulateKeyPress(key: 9, modifiers: .maskCommand)  // Cmd+V (key code 9 = 'v')

        // Restore old clipboard after a delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            if let old = oldContents {
                pasteboard.clearContents()
                pasteboard.setString(old, forType: .string)
            }
        }

        Debug.log("Context", "Clipboard replacement attempted")
        clearContext()
        return true
    }

    /// Simulate a key press
    private func simulateKeyPress(key: CGKeyCode, modifiers: CGEventFlags) {
        let source = CGEventSource(stateID: .hidSystemState)

        if let keyDown = CGEvent(keyboardEventSource: source, virtualKey: key, keyDown: true) {
            keyDown.flags = modifiers
            keyDown.post(tap: .cghidEventTap)
        }

        if let keyUp = CGEvent(keyboardEventSource: source, virtualKey: key, keyDown: false) {
            keyUp.flags = modifiers
            keyUp.post(tap: .cghidEventTap)
        }
    }

    /// Clear the captured context
    func clearContext() {
        capturedElement = nil
        capturedText = nil
        capturedAppPID = nil
        Debug.log("Context", "Context cleared")
    }

    /// Check if we have a valid context
    var hasContext: Bool {
        capturedElement != nil && capturedText != nil
    }
}
