import AppKit
import SwiftUI

class IndicatorPanel: NSPanel {
    private var hostingView: NSHostingView<IndicatorContentView>?
    private var animationController: IndicatorController?
    private var currentResult: DetectionResult?
    private var trackingArea: NSTrackingArea?
    private var isExpanded = false

    private var detectedText: String = ""
    private var reframeSuggestions: [ReframeSuggestion] = []
    private var isLoadingSuggestions: Bool = false

    var onDismiss: (() -> Void)?
    var onSuggestionSelected: ((ReframeSuggestion) -> Void)?
    var onMoreOptions: (() -> Void)?

    override var canBecomeKey: Bool { true }  // Need this for hover to work
    override var canBecomeMain: Bool { false }

    init() {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 44, height: 24),
            styleMask: [.nonactivatingPanel, .fullSizeContentView, .borderless],
            backing: .buffered,
            defer: false
        )

        setupPanel()
        setupAnimationController()
    }

    private func setupPanel() {
        // Use a higher window level to ensure visibility
        level = .popUpMenu
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        isMovableByWindowBackground = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        acceptsMouseMovedEvents = true
        hidesOnDeactivate = false  // Don't hide when app loses focus

        updateContentView(expanded: false)
    }

    private func updateContentView(expanded: Bool) {
        let contentView = IndicatorContentView(
            detectedText: detectedText,
            reframeSuggestions: reframeSuggestions,
            isLoadingSuggestions: isLoadingSuggestions,
            isExpanded: expanded,
            onDismiss: { [weak self] in
                self?.dismiss()
            },
            onSuggestionSelected: { [weak self] suggestion in
                self?.onSuggestionSelected?(suggestion)
            },
            onMoreOptions: { [weak self] in
                self?.onMoreOptions?()
            }
        )

        let isFirstSetup = hostingView == nil

        if isFirstSetup {
            hostingView = NSHostingView(rootView: contentView)
            self.contentView = hostingView
        } else {
            hostingView?.rootView = contentView
        }

        hostingView?.frame = contentRect(forFrameRect: frame)

        // Only setup tracking area on first creation - .inVisibleRect handles updates
        if isFirstSetup {
            setupTrackingArea()
        }
    }

    private func setupTrackingArea() {
        if let existing = trackingArea {
            contentView?.removeTrackingArea(existing)
        }

        trackingArea = NSTrackingArea(
            rect: contentView?.bounds ?? .zero,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self,
            userInfo: nil
        )

        if let trackingArea = trackingArea {
            contentView?.addTrackingArea(trackingArea)
        }
    }

    private func setupAnimationController() {
        animationController = IndicatorController(panel: self)
    }

    override func mouseEntered(with event: NSEvent) {
        super.mouseEntered(with: event)
        Debug.log("UI", "Mouse entered indicator")

        if !isExpanded {
            expandToShowContent()
        }
        animationController?.cancelAutoDismissTimer()
    }

    override func mouseExited(with event: NSEvent) {
        super.mouseExited(with: event)
        Debug.log("UI", "Mouse exited indicator")

        if isExpanded {
            // Delay collapse slightly to allow re-entry
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                guard let self = self else { return }
                // Check if mouse is still outside
                let mouseLocation = NSEvent.mouseLocation
                if !self.frame.contains(mouseLocation) {
                    self.collapseToIndicator()
                    self.animationController?.scheduleAutoDismiss()
                }
            }
        }
    }

    func show(near point: NSPoint, with result: DetectionResult, suggestions: [ReframeSuggestion], isLoading: Bool) {
        Debug.log("UI", "=== SHOW INDICATOR ===")
        Debug.log("UI", "Position: \(point), Text: '\(result.matchedText)'")

        currentResult = result
        isExpanded = true  // Start expanded so it's immediately visible

        // Store suggestions from AppState
        reframeSuggestions = suggestions
        isLoadingSuggestions = isLoading
        detectedText = result.matchedText

        updateContentView(expanded: true)  // Start expanded

        // Start with expanded size so it's immediately visible
        setContentSize(NSSize(width: 280, height: 200))

        let screenFrame = NSScreen.main?.visibleFrame ?? .zero
        var indicatorOrigin = point

        // Position above and to the right of the caret/cursor
        indicatorOrigin.x += 20
        indicatorOrigin.y += 20  // Position above the text

        // Keep within screen bounds (with padding)
        let padding: CGFloat = 20
        if indicatorOrigin.x + frame.width > screenFrame.maxX - padding {
            indicatorOrigin.x = point.x - frame.width - 20
        }
        if indicatorOrigin.x < screenFrame.minX + padding {
            indicatorOrigin.x = screenFrame.minX + padding
        }

        if indicatorOrigin.y < screenFrame.minY + padding {
            indicatorOrigin.y = screenFrame.minY + padding
        }

        if indicatorOrigin.y + frame.height > screenFrame.maxY - padding {
            indicatorOrigin.y = screenFrame.maxY - frame.height - padding
        }

        setFrameOrigin(indicatorOrigin)
        Debug.log("UI", "Final position: \(indicatorOrigin), size: \(frame.size)")

        alphaValue = 0
        orderFront(nil)

        animationController?.animateIn()
        animationController?.scheduleAutoDismiss()
        Debug.log("UI", "Indicator shown EXPANDED, auto-dismiss in 15s")
    }

    func expandToShowContent() {
        guard !isExpanded else { return }
        isExpanded = true
        Debug.log("UI", "Expanding indicator")

        updateContentView(expanded: true)

        // Animate panel size change
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            guard let self = self, let hostingView = self.hostingView else { return }

            let fittingSize = hostingView.fittingSize
            let currentFrame = self.frame

            // Expand upward and to the left if needed
            var newOrigin = currentFrame.origin
            let newSize = NSSize(
                width: max(fittingSize.width + 24, 280),
                height: max(fittingSize.height + 16, 140)
            )

            // Adjust origin to expand upward
            newOrigin.y = currentFrame.origin.y - (newSize.height - currentFrame.height)

            // Keep on screen
            let screenFrame = NSScreen.main?.visibleFrame ?? .zero
            if newOrigin.x + newSize.width > screenFrame.maxX {
                newOrigin.x = screenFrame.maxX - newSize.width - 10
            }
            if newOrigin.y < screenFrame.minY {
                newOrigin.y = screenFrame.minY + 10
            }

            let newFrame = NSRect(origin: newOrigin, size: newSize)

            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.2
                context.timingFunction = CAMediaTimingFunction(name: .easeOut)

                self.animator().setFrame(newFrame, display: true)
            }
        }
    }

    func collapseToIndicator() {
        guard isExpanded else { return }
        isExpanded = false
        Debug.log("UI", "Collapsing indicator")

        let currentFrame = self.frame
        let collapsedSize = NSSize(width: 44, height: 24)

        // Adjust origin to collapse downward
        var newOrigin = currentFrame.origin
        newOrigin.y = currentFrame.origin.y + (currentFrame.height - collapsedSize.height)

        let newFrame = NSRect(origin: newOrigin, size: collapsedSize)

        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.2
            context.timingFunction = CAMediaTimingFunction(name: .easeIn)

            self.animator().setFrame(newFrame, display: true)
        }, completionHandler: { [weak self] in
            self?.updateContentView(expanded: false)
        })
    }

    func dismiss() {
        Debug.log("UI", "=== DISMISS CALLED ===")
        // Print stack trace to see what's calling dismiss
        Thread.callStackSymbols.prefix(6).forEach { Debug.log("UI", "  \($0)") }

        animationController?.animateOut { [weak self] in
            self?.orderOut(nil)
            self?.cleanup()
            self?.onDismiss?()
        }
    }

    private func cleanup() {
        currentResult = nil
        isExpanded = false
        animationController?.cancelTimers()
    }

    func cancelAutoDismiss() {
        animationController?.cancelAutoDismissTimer()
    }

    func restartAutoDismiss() {
        animationController?.scheduleAutoDismiss()
    }

    /// Update suggestions (called when AI suggestions load)
    func updateSuggestions(_ suggestions: [ReframeSuggestion], isLoading: Bool) {
        self.reframeSuggestions = suggestions
        self.isLoadingSuggestions = isLoading
        updateContentView(expanded: isExpanded)

        // Resize panel if needed to fit new content
        if isExpanded {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
                guard let self = self, let hostingView = self.hostingView else { return }

                let fittingSize = hostingView.fittingSize
                let currentFrame = self.frame

                var newOrigin = currentFrame.origin
                let newSize = NSSize(
                    width: max(fittingSize.width + 24, 280),
                    height: max(fittingSize.height + 16, 160)
                )

                // Adjust origin if height changed
                if newSize.height != currentFrame.height {
                    newOrigin.y = currentFrame.origin.y - (newSize.height - currentFrame.height)
                }

                // Keep on screen
                let screenFrame = NSScreen.main?.visibleFrame ?? .zero
                if newOrigin.y < screenFrame.minY {
                    newOrigin.y = screenFrame.minY + 10
                }

                let newFrame = NSRect(origin: newOrigin, size: newSize)
                self.setFrame(newFrame, display: true)
            }
        }
    }
}
