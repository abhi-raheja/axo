import AppKit
import SwiftUI

class BubbleAnimationController {
    private weak var panel: BubblePanel?
    private var expansionTimer: Timer?
    private var dismissTimer: Timer?

    private let expansionDelay: TimeInterval = 3.0
    private let autoDismissDelay: TimeInterval = 8.0

    init(panel: BubblePanel) {
        self.panel = panel
    }

    func animateIn() {
        guard let panel = panel else { return }

        panel.alphaValue = 0

        let initialFrame = panel.frame
        let startFrame = NSRect(
            x: initialFrame.origin.x,
            y: initialFrame.origin.y - 10,
            width: initialFrame.width,
            height: initialFrame.height
        )
        panel.setFrame(startFrame, display: false)

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.3
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)

            panel.animator().alphaValue = 1
            panel.animator().setFrame(initialFrame, display: true)
        }
    }

    func animateOut(completion: @escaping () -> Void) {
        guard let panel = panel else {
            completion()
            return
        }

        cancelTimers()

        let currentFrame = panel.frame
        let endFrame = NSRect(
            x: currentFrame.origin.x,
            y: currentFrame.origin.y + 10,
            width: currentFrame.width,
            height: currentFrame.height
        )

        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.25
            context.timingFunction = CAMediaTimingFunction(name: .easeIn)

            panel.animator().alphaValue = 0
            panel.animator().setFrame(endFrame, display: true)
        }, completionHandler: completion)
    }

    func scheduleExpansion() {
        cancelExpansionTimer()

        expansionTimer = Timer.scheduledTimer(withTimeInterval: expansionDelay, repeats: false) { [weak self] _ in
            self?.expandBubble()
        }
    }

    func scheduleAutoDismiss() {
        cancelDismissTimer()

        dismissTimer = Timer.scheduledTimer(withTimeInterval: autoDismissDelay, repeats: false) { [weak self] _ in
            self?.panel?.fadeOut()
        }
    }

    func cancelTimers() {
        cancelExpansionTimer()
        cancelDismissTimer()
    }

    private func cancelExpansionTimer() {
        expansionTimer?.invalidate()
        expansionTimer = nil
    }

    private func cancelDismissTimer() {
        dismissTimer?.invalidate()
        dismissTimer = nil
    }

    private func expandBubble() {
        guard let panel = panel,
              let hostingView = panel.contentView as? NSHostingView<BubbleContentView> else {
            return
        }

        hostingView.rootView.expand()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let fittingSize = hostingView.fittingSize
            let currentFrame = panel.frame

            let newFrame = NSRect(
                x: currentFrame.origin.x,
                y: currentFrame.origin.y - (fittingSize.height - currentFrame.height),
                width: max(fittingSize.width + 20, 300),
                height: fittingSize.height + 20
            )

            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.3
                context.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

                panel.animator().setFrame(newFrame, display: true)
            }
        }
    }

    deinit {
        cancelTimers()
    }
}
