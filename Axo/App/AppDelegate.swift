import AppKit
import SwiftUI

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate {
    private var bubblePanel: BubblePanel?
    private var keyboardMonitor: GlobalKeyboardMonitor?
    private var patternDetector: SelfCriticalPatternDetector?

    nonisolated func applicationDidFinishLaunching(_ notification: Notification) {
        Task { @MainActor in
            setupKeyboardMonitoring()
            setupPatternDetection()
        }
    }

    nonisolated func applicationWillTerminate(_ notification: Notification) {
        Task { @MainActor in
            keyboardMonitor?.stop()
            bubblePanel?.close()
        }
    }

    private func setupKeyboardMonitoring() {
        keyboardMonitor = GlobalKeyboardMonitor()
        keyboardMonitor?.onTextBufferUpdate = { [weak self] buffer in
            print("[Axo] Buffer updated: \(buffer.suffix(50))")
            Task { @MainActor in
                self?.checkForPatterns(in: buffer)
            }
        }

        if PermissionManager.shared.hasAccessibilityPermission {
            print("[Axo] Accessibility permission granted, starting monitor...")
            keyboardMonitor?.start()
            AppState.shared.isMonitoring = true
            AppState.shared.hasAccessibilityPermission = true
        } else {
            print("[Axo] No accessibility permission, requesting...")
            // Request permission on first launch
            requestAccessibilityPermission()
        }
    }

    private func setupPatternDetection() {
        patternDetector = SelfCriticalPatternDetector()
    }

    private func checkForPatterns(in buffer: String) {
        guard let detector = patternDetector else {
            print("[Axo] No pattern detector!")
            return
        }

        if let result = detector.detect(in: buffer) {
            print("[Axo] Pattern detected: \(result.matchedText) - \(result.category)")
            showBubble(for: result)
        }
    }

    func showBubble(for result: DetectionResult) {
        // Clear the buffer so the same pattern doesn't keep triggering
        keyboardMonitor?.clearBuffer()

        AppState.shared.currentDetection = DetectedPhrase(
            text: result.matchedText,
            category: result.category,
            confidence: result.confidence,
            reframeKey: result.reframeKey
        )
        AppState.shared.hasRecentDetection = true

        if bubblePanel == nil {
            bubblePanel = BubblePanel()
        }

        bubblePanel?.show(near: NSEvent.mouseLocation, with: result)
    }

    func dismissBubble() {
        bubblePanel?.fadeOut()
        AppState.shared.hasRecentDetection = false
    }

    func showReframeSheet() {
        AppState.shared.showingReframeSheet = true
        bubblePanel?.close()
    }

    func requestAccessibilityPermission() {
        PermissionManager.shared.requestAccessibilityPermission { [weak self] granted in
            Task { @MainActor in
                AppState.shared.hasAccessibilityPermission = granted
                if granted {
                    self?.keyboardMonitor?.start()
                    AppState.shared.isMonitoring = true
                }
            }
        }
    }
}
