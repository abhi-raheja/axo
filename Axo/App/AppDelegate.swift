import AppKit
import Combine
import SwiftUI

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate {
    static private(set) var shared: AppDelegate!

    private var indicatorPanel: IndicatorPanel?
    private var keyboardMonitor: GlobalKeyboardMonitor?
    private var patternDetector: SelfCriticalPatternDetector?
    private var reframeWindow: NSWindow?
    private var onboardingWindow: NSWindow?

    nonisolated func applicationDidFinishLaunching(_ notification: Notification) {
        Task { @MainActor in
            AppDelegate.shared = self

            if OnboardingManager.shared.hasCompletedOnboarding {
                setupKeyboardMonitoring()
                setupPatternDetection()
            } else {
                showOnboarding()
            }
        }
    }

    private func showOnboarding() {
        let onboardingView = OnboardingView(onComplete: { [weak self] in
            self?.onboardingWindow?.close()
            self?.onboardingWindow = nil
            self?.setupKeyboardMonitoring()
            self?.setupPatternDetection()
        })
        .environmentObject(AppState.shared)

        onboardingWindow = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 500, height: 450),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        onboardingWindow?.title = "Welcome to Axo"
        onboardingWindow?.contentView = NSHostingView(rootView: onboardingView)
        onboardingWindow?.isReleasedWhenClosed = false
        onboardingWindow?.center()
        onboardingWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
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

        // Set up permission revocation callback
        PermissionManager.shared.onPermissionRevoked = { [weak self] in
            Task { @MainActor in
                self?.handlePermissionRevoked()
            }
        }

        if PermissionManager.shared.hasAccessibilityPermission {
            Debug.log("Accessibility permission granted, starting monitor...")
            keyboardMonitor?.start()
            AppState.shared.isMonitoring = true
            AppState.shared.hasAccessibilityPermission = true
            PermissionManager.shared.startRevocationMonitoring()
        } else {
            Debug.log("No accessibility permission, requesting...")
            requestAccessibilityPermission()
        }
    }

    private func handlePermissionRevoked() {
        Debug.log("App", "Permission revoked - stopping monitoring")
        keyboardMonitor?.stop()
        AppState.shared.isMonitoring = false
        AppState.shared.hasAccessibilityPermission = false
        dismissIndicator()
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
            indicatorPanel?.onSuggestionSelected = { [weak self] suggestion in
                self?.applyReframeInline(suggestion)
            }
            indicatorPanel?.onMoreOptions = { [weak self] in
                self?.showReframeWindow()
            }
        }

        // Load suggestions (will trigger AI fetch if configured)
        AppState.shared.loadReframeSuggestions()

        // Try to get caret position (where text is being typed), fall back to mouse cursor
        let position = CaretPositionHelper.shared.getCaretPosition() ?? NSEvent.mouseLocation
        Debug.log("UI", "Showing indicator at: \(position) (caret: \(CaretPositionHelper.shared.getCaretPosition() != nil))")

        indicatorPanel?.show(
            near: position,
            with: result,
            suggestions: AppState.shared.reframeSuggestions,
            isLoading: AppState.shared.isLoadingReframes
        )

        // Subscribe to suggestion updates
        setupSuggestionUpdates()
    }

    private var suggestionUpdateCancellable: AnyCancellable?

    private func setupSuggestionUpdates() {
        // Use Combine to listen for changes
        suggestionUpdateCancellable = AppState.shared.$reframeSuggestions
            .combineLatest(AppState.shared.$isLoadingReframes)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] (suggestions: [ReframeSuggestion], isLoading: Bool) in
                self?.indicatorPanel?.updateSuggestions(suggestions, isLoading: isLoading)
            }
    }

    private func applyReframeInline(_ suggestion: ReframeSuggestion) {
        Debug.log("App", "Applying reframe inline: \(suggestion.text)")

        // Dismiss indicator first
        indicatorPanel?.dismiss()
        keyboardMonitor?.clearBuffer()

        // Apply the text replacement
        let success = TextContext.shared.applyReplacement(with: suggestion.text)

        if success {
            Debug.log("App", "Inline reframe applied successfully")
            AppState.shared.lastError = nil
        } else {
            Debug.log("App", "Failed to apply inline reframe")
            AppState.shared.lastError = "Couldn't replace text. Try copying and pasting manually."
        }

        // Reset state
        if let detection = AppState.shared.currentDetection {
            patternDetector?.resetCooldown(for: detection.reframeKey)
        }
        AppState.shared.hasRecentDetection = false
        AppState.shared.isIndicatorVisible = false
    }

    private func handleIndicatorDismissed() {
        // Cancel suggestion updates subscription
        suggestionUpdateCancellable?.cancel()
        suggestionUpdateCancellable = nil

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
                    PermissionManager.shared.startRevocationMonitoring()
                }
            }
        }
    }
}
