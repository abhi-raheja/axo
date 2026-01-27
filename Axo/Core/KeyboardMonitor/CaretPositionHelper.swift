import AppKit
import ApplicationServices

/// Helper to get the text caret (insertion point) position using Accessibility API
class CaretPositionHelper {
    static let shared = CaretPositionHelper()

    private init() {}

    /// Get the screen position of the text caret in the currently focused text element
    /// Returns nil if position cannot be determined
    func getCaretPosition() -> NSPoint? {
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
            return nil
        }

        // Safe cast to AXUIElement
        let appElement = app as! AXUIElement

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
            return nil
        }

        let axElement = element as! AXUIElement

        // Try to get the caret position using selected text range bounds
        if let caretBounds = getCaretBoundsFromSelection(axElement) {
            return NSPoint(x: caretBounds.midX, y: caretBounds.minY)
        }

        // Fallback: try to get insertion point position directly
        if let insertionPoint = getInsertionPointPosition(axElement) {
            return insertionPoint
        }

        // Fallback: get the element's position and offset to bottom
        if let elementBounds = getElementBounds(axElement) {
            // Position near the bottom-left of the element
            return NSPoint(x: elementBounds.minX + 20, y: elementBounds.minY)
        }

        return nil
    }

    /// Get caret bounds from selected text range
    private func getCaretBoundsFromSelection(_ element: AXUIElement) -> CGRect? {
        // Get the selected text range
        var selectedRange: AnyObject?
        let rangeResult = AXUIElementCopyAttributeValue(
            element,
            kAXSelectedTextRangeAttribute as CFString,
            &selectedRange
        )

        guard rangeResult == .success, let range = selectedRange else {
            return nil
        }

        // Get the bounds for the selected text range
        var boundsValue: AnyObject?
        let boundsResult = AXUIElementCopyParameterizedAttributeValue(
            element,
            kAXBoundsForRangeParameterizedAttribute as CFString,
            range,
            &boundsValue
        )

        guard boundsResult == .success,
              let bounds = boundsValue,
              CFGetTypeID(bounds) == AXValueGetTypeID() else {
            return nil
        }

        // Convert AXValue to CGRect
        var rect = CGRect.zero
        let axValue = bounds as! AXValue
        if AXValueGetValue(axValue, .cgRect, &rect) {
            // Convert from screen coordinates (top-left origin) to Cocoa coordinates (bottom-left origin)
            if let screenHeight = NSScreen.main?.frame.height {
                rect.origin.y = screenHeight - rect.origin.y - rect.height
            }
            return rect
        }

        return nil
    }

    /// Try to get insertion point position from AXInsertionPointLineNumber
    private func getInsertionPointPosition(_ element: AXUIElement) -> NSPoint? {
        // Some apps support AXInsertionPointLineNumber
        var lineNumber: AnyObject?
        let lineResult = AXUIElementCopyAttributeValue(
            element,
            "AXInsertionPointLineNumber" as CFString,
            &lineNumber
        )

        if lineResult == .success, let _ = lineNumber as? Int {
            // Get bounds for this line
            var lineBounds: AnyObject?
            let boundsResult = AXUIElementCopyParameterizedAttributeValue(
                element,
                kAXBoundsForRangeParameterizedAttribute as CFString,
                CFRangeMake(0, 0) as CFTypeRef, // Try to get bounds for empty range at start
                &lineBounds
            )

            if boundsResult == .success,
               let bounds = lineBounds,
               CFGetTypeID(bounds) == AXValueGetTypeID() {
                var rect = CGRect.zero
                let axValue = bounds as! AXValue
                if AXValueGetValue(axValue, .cgRect, &rect) {
                    if let screenHeight = NSScreen.main?.frame.height {
                        rect.origin.y = screenHeight - rect.origin.y - rect.height
                    }
                    return NSPoint(x: rect.midX, y: rect.minY)
                }
            }
        }

        return nil
    }

    /// Get the bounds of the focused element as fallback
    private func getElementBounds(_ element: AXUIElement) -> CGRect? {
        var positionValue: AnyObject?
        var sizeValue: AnyObject?

        let posResult = AXUIElementCopyAttributeValue(
            element,
            kAXPositionAttribute as CFString,
            &positionValue
        )

        let sizeResult = AXUIElementCopyAttributeValue(
            element,
            kAXSizeAttribute as CFString,
            &sizeValue
        )

        guard posResult == .success, sizeResult == .success,
              let position = positionValue,
              let size = sizeValue,
              CFGetTypeID(position) == AXValueGetTypeID(),
              CFGetTypeID(size) == AXValueGetTypeID() else {
            return nil
        }

        var point = CGPoint.zero
        var dimensions = CGSize.zero

        let posAXValue = position as! AXValue
        let sizeAXValue = size as! AXValue

        guard AXValueGetValue(posAXValue, .cgPoint, &point),
              AXValueGetValue(sizeAXValue, .cgSize, &dimensions) else {
            return nil
        }

        // Convert from screen coordinates (top-left origin) to Cocoa coordinates (bottom-left origin)
        if let screenHeight = NSScreen.main?.frame.height {
            point.y = screenHeight - point.y - dimensions.height
        }

        return CGRect(origin: point, size: dimensions)
    }
}
