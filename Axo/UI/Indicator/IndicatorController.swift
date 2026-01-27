import AppKit

/// Controls the indicator panel animations and auto-dismiss timer.
class IndicatorController {
    private weak var panel: IndicatorPanel?
    private var autoDismissTimer: Timer?

    private let autoDismissDelay: TimeInterval = 15.0

    init(panel: IndicatorPanel) {
        self.panel = panel
    }

    // MARK: - Animation Methods

    func animateIn() {
        guard let panel = panel else { return }

        panel.alphaValue = 0

        let initialFrame = panel.frame
        let startFrame = NSRect(
            x: initialFrame.origin.x,
            y: initialFrame.origin.y - 8,
            width: initialFrame.width,
            height: initialFrame.height
        )
        panel.setFrame(startFrame, display: false)

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.2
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
            y: currentFrame.origin.y + 8,
            width: currentFrame.width,
            height: currentFrame.height
        )

        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.2
            context.timingFunction = CAMediaTimingFunction(name: .easeIn)

            panel.animator().alphaValue = 0
            panel.animator().setFrame(endFrame, display: true)
        }, completionHandler: completion)
    }

    // MARK: - Timer Management

    func scheduleAutoDismiss() {
        cancelAutoDismissTimer()

        autoDismissTimer = Timer.scheduledTimer(withTimeInterval: autoDismissDelay, repeats: false) { [weak self] _ in
            self?.panel?.dismiss()
        }
    }

    func cancelAutoDismissTimer() {
        autoDismissTimer?.invalidate()
        autoDismissTimer = nil
    }

    func cancelTimers() {
        cancelAutoDismissTimer()
    }

    deinit {
        cancelTimers()
    }
}
