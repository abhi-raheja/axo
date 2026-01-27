import AppKit
import SwiftUI

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate {
    static private(set) var shared: AppDelegate!

    private var indicatorPanel: IndicatorPanel?
    private var keyboardMonitor: GlobalKeyboardMonitor?
    private var patternDetector: SelfCriticalPatternDetector?
    private var reframeWindow: NSWindow?

    nonisolated func applicationDidFinishLaunching(_ notification: Notification) {
        Task { @MainActor in
            AppDelegate.shared = self
            setupKeyboardMonitoring()
            setupPatternDetection()
        }
    }

    nonisolated func applicationWillTerminate(_ notification: Notification) {
        Task { @MainActor in
            keyboardMonitor?.stop()
            indicatorPanel?.close()
        }
    }

    private func setupKeyboardMonitoring() {
        keyboardMonitor = GlobalKeyboardMonitor()
        keyboardMonitor?.onTextBufferUpdate = { [weak self] buffer in
            Debug.log("Buffer", "Updated: \(buffer.suffix(50))")
            // Already on main thread from DispatchQueue.main.async in notifyBufferUpdate
            self?.checkForPatterns(in: buffer)
        }

        if PermissionManager.shared.hasAccessibilityPermission {
            Debug.log("Accessibility permission granted, starting monitor...")
            keyboardMonitor?.start()
            AppState.shared.isMonitoring = true
            AppState.shared.hasAccessibilityPermission = true
        } else {
            Debug.log("No accessibility permission, requesting...")
            requestAccessibilityPermission()
        }
    }

    private func setupPatternDetection() {
        patternDetector = SelfCriticalPatternDetector()
    }

    private func checkForPatterns(in buffer: String) {
        guard let detector = patternDetector else {
            Debug.log("No pattern detector!")
            return
        }

        if let result = detector.detect(in: buffer) {
            Debug.log("Pattern", "Detected: \(result.matchedText) - \(result.category)")
            showIndicator(for: result)
        }
    }

    func showIndicator(for result: DetectionResult) {
        // CRITICAL: Capture the text context NOW, before any UI changes
        // This stores the AXUIElement reference so we can modify the text later
        TextContext.shared.captureContext(detectedText: result.matchedText)

        // Don't clear buffer here - per-pattern cooldown handles re-triggering
        // Buffer will be cleared when indicator is dismissed

        AppState.shared.currentDetection = DetectedPhrase(
            text: result.matchedText,
            category: result.category,
            confidence: result.confidence,
            reframeKey: result.reframeKey
        )
        AppState.shared.hasRecentDetection = true
        AppState.shared.isIndicatorVisible = true

        if indicatorPanel == nil {
            indicatorPanel = IndicatorPanel()
            indicatorPanel?.onDismiss = { [weak self] in
                self?.handleIndicatorDismissed()
            }
        }

        // Try to get caret position (where text is being typed), fall back to mouse cursor
        let position = CaretPositionHelper.shared.getCaretPosition() ?? NSEvent.mouseLocation
        Debug.log("UI", "Showing indicator at: \(position) (caret: \(CaretPositionHelper.shared.getCaretPosition() != nil))")

        indicatorPanel?.show(near: position, with: result)
    }

    private func handleIndicatorDismissed() {
        // Clear buffer and reset cooldown when dismissed
        keyboardMonitor?.clearBuffer()
        if let detection = AppState.shared.currentDetection {
            patternDetector?.resetCooldown(for: detection.reframeKey)
        }

        AppState.shared.hasRecentDetection = false
        AppState.shared.isIndicatorVisible = false
    }

    func dismissIndicator() {
        indicatorPanel?.dismiss()
    }

    func showReframeSheet() {
        AppState.shared.showingReframeSheet = true
        indicatorPanel?.dismiss()

        // Clear buffer when reframe sheet shown
        keyboardMonitor?.clearBuffer()
    }

    func showReframeWindow() {
        indicatorPanel?.dismiss()
        keyboardMonitor?.clearBuffer()

        // Load suggestions before showing
        AppState.shared.loadReframeSuggestions()

        if reframeWindow == nil {
            let reframeView = ReframeView()
                .environmentObject(AppState.shared)

            reframeWindow = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 400, height: 480),
                styleMask: [.titled, .closable],
                backing: .buffered,
                defer: false
            )
            reframeWindow?.title = "Reframe Your Thought"
            reframeWindow?.contentView = NSHostingView(rootView: reframeView)
            reframeWindow?.isReleasedWhenClosed = false
            reframeWindow?.center()
        }

        reframeWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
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
