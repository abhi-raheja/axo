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

        // Safe cast - we've verified the type above
        let appElement = unsafeBitCast(app, to: AXUIElement.self)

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

        // Safe cast - we've verified the type above
        capturedElement = unsafeBitCast(element, to: AXUIElement.self)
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
            app?.activate()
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
    /// Returns a result with success/failure and optional error description
    private func replaceViaClipboard(_ replacementText: String) -> Bool {
        Debug.log("Context", "Using clipboard fallback")

        // Activate the original app first
        if let pid = capturedAppPID {
            let app = NSRunningApplication(processIdentifier: pid)
            app?.activate()
            usleep(200000) // 200ms for app to activate
        }

        // Save current clipboard contents (multiple types for safety)
        let pasteboard = NSPasteboard.general
        let savedChangeCount = pasteboard.changeCount
        let oldStringContents = pasteboard.string(forType: .string)
        let oldRTFContents = pasteboard.data(forType: .rtf)

        // Put replacement text on clipboard
        pasteboard.clearContents()
        pasteboard.setString(replacementText, forType: .string)

        // Use Cmd+A to select all, then Cmd+V to paste
        // Note: This is aggressive but necessary without AXUIElement selection support
        simulateKeyPress(key: 0, modifiers: .maskCommand)  // Cmd+A (key code 0 = 'a')
        usleep(50000)  // 50ms delay
        simulateKeyPress(key: 9, modifiers: .maskCommand)  // Cmd+V (key code 9 = 'v')

        // Restore old clipboard after a delay with verification
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.restoreClipboard(
                pasteboard: pasteboard,
                originalChangeCount: savedChangeCount,
                stringContents: oldStringContents,
                rtfContents: oldRTFContents
            )
        }

        Debug.log("Context", "Clipboard replacement attempted")
        clearContext()
        return true
    }

    /// Safely restore clipboard contents
    private func restoreClipboard(
        pasteboard: NSPasteboard,
        originalChangeCount: Int,
        stringContents: String?,
        rtfContents: Data?
    ) {
        // Only restore if we were the last ones to modify the clipboard
        // (user might have copied something else in the meantime)
        let currentChangeCount = pasteboard.changeCount

        // If the change count has changed more than once since we set it,
        // someone else modified the clipboard - don't overwrite
        if currentChangeCount > originalChangeCount + 1 {
            Debug.log("Context", "Clipboard was modified by another app, not restoring")
            return
        }

        pasteboard.clearContents()

        // Restore in order of richness
        var restored = false
        if let rtf = rtfContents {
            pasteboard.setData(rtf, forType: .rtf)
            restored = true
        }
        if let string = stringContents {
            pasteboard.setString(string, forType: .string)
            restored = true
        }

        if restored {
            Debug.log("Context", "Clipboard contents restored")
        } else {
            Debug.log("Context", "No previous clipboard contents to restore")
        }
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
