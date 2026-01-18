import AppKit
import SwiftUI

class BubblePanel: NSPanel {
    private var hostingView: NSHostingView<BubbleContentView>?
    private var animationController: BubbleAnimationController?
    private var currentResult: DetectionResult?

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    init() {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 300, height: 100),
            styleMask: [.nonactivatingPanel, .fullSizeContentView, .borderless],
            backing: .buffered,
            defer: false
        )

        setupPanel()
        setupAnimationController()
    }

    private func setupPanel() {
        level = .floating
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        isMovableByWindowBackground = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        let contentView = BubbleContentView(
            onDismiss: { [weak self] in
                self?.fadeOut()
            },
            onReframe: { [weak self] in
                self?.showReframeSheet()
            }
        )

        hostingView = NSHostingView(rootView: contentView)
        hostingView?.frame = contentRect(forFrameRect: frame)

        self.contentView = hostingView
    }

    private func setupAnimationController() {
        animationController = BubbleAnimationController(panel: self)
    }

    func show(near point: NSPoint, with result: DetectionResult) {
        currentResult = result

        updateContent(with: result)

        let screenFrame = NSScreen.main?.visibleFrame ?? .zero
        var bubbleOrigin = point

        bubbleOrigin.x += 20
        bubbleOrigin.y -= 60

        if bubbleOrigin.x + frame.width > screenFrame.maxX {
            bubbleOrigin.x = point.x - frame.width - 20
        }

        if bubbleOrigin.y < screenFrame.minY {
            bubbleOrigin.y = screenFrame.minY + 10
        }

        if bubbleOrigin.y + frame.height > screenFrame.maxY {
            bubbleOrigin.y = screenFrame.maxY - frame.height - 10
        }

        setFrameOrigin(bubbleOrigin)

        alphaValue = 0
        orderFront(nil)

        animationController?.animateIn()
        animationController?.scheduleExpansion()
        animationController?.scheduleAutoDismiss()
    }

    private func updateContent(with result: DetectionResult) {
        let contentView = BubbleContentView(
            detectedText: result.matchedText,
            category: result.category,
            onDismiss: { [weak self] in
                self?.fadeOut()
            },
            onReframe: { [weak self] in
                self?.showReframeSheet()
            }
        )

        hostingView?.rootView = contentView
    }

    func fadeOut() {
        animationController?.animateOut { [weak self] in
            self?.orderOut(nil)
            self?.cleanup()
        }
    }

    private func showReframeSheet() {
        animationController?.cancelTimers()
        AppState.shared.showingReframeSheet = true
        fadeOut()
    }

    private func cleanup() {
        currentResult = nil
        animationController?.cancelTimers()
    }
}
