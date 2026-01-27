import Foundation
import AppKit
import Carbon.HIToolbox

class GlobalKeyboardMonitor {
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var textBuffer: TextBuffer
    private var isRunning = false

    // Debounce timer - triggers detection after user stops typing
    private var debounceTimer: Timer?
    private let debounceDelay: TimeInterval = 0.3  // 300ms after last keystroke

    var onTextBufferUpdate: ((String) -> Void)?

    init() {
        self.textBuffer = TextBuffer(maxLength: 500)
    }

    func start() {
        Debug.log("Monitor", "start() called")
        guard !isRunning else {
            Debug.log("Monitor", "Already running, skipping")
            return
        }

        let hasPermission = PermissionManager.shared.hasAccessibilityPermission
        Debug.log("Monitor", "Has accessibility permission: \(hasPermission)")

        guard hasPermission else {
            Debug.log("Monitor", "Accessibility permission not granted")
            return
        }

        let eventMask: CGEventMask = (1 << CGEventType.keyDown.rawValue)

        let callback: CGEventTapCallBack = { proxy, type, event, refcon in
            guard let refcon = refcon else { return Unmanaged.passRetained(event) }

            let monitor = Unmanaged<GlobalKeyboardMonitor>.fromOpaque(refcon).takeUnretainedValue()

            if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                Debug.log("Monitor", "Event tap was disabled, re-enabling...")
                CGEvent.tapEnable(tap: monitor.eventTap!, enable: true)
                return Unmanaged.passRetained(event)
            }

            monitor.handleKeyEvent(event)
            return Unmanaged.passRetained(event)
        }

        eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: eventMask,
            callback: callback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        )

        guard let eventTap = eventTap else {
            Debug.log("Monitor", "ERROR: Failed to create event tap - accessibility permission may not be properly granted")
            return
        }

        Debug.log("Monitor", "Event tap created successfully")

        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)

        guard let runLoopSource = runLoopSource else {
            Debug.log("Monitor", "ERROR: Failed to create run loop source")
            return
        }

        CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: eventTap, enable: true)

        isRunning = true
        Debug.log("Monitor", "Keyboard monitoring started successfully!")
    }

    func stop() {
        guard isRunning else { return }

        debounceTimer?.invalidate()
        debounceTimer = nil

        if let eventTap = eventTap {
            CGEvent.tapEnable(tap: eventTap, enable: false)
        }

        if let runLoopSource = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        }

        eventTap = nil
        runLoopSource = nil
        isRunning = false
        textBuffer.clear()

        Debug.log("Monitor", "Keyboard monitoring stopped")
    }

    private func handleKeyEvent(_ event: CGEvent) {
        guard let nsEvent = NSEvent(cgEvent: event) else { return }

        if let characters = nsEvent.characters {
            for char in characters {
                processCharacter(char, keyCode: nsEvent.keyCode)
            }
        }
    }

    private func processCharacter(_ char: Character, keyCode: UInt16) {
        switch keyCode {
        case UInt16(kVK_Delete):
            textBuffer.removeLastCharacter()
            scheduleDetection()
        case UInt16(kVK_Return), UInt16(kVK_ANSI_KeypadEnter):
            textBuffer.append(" ")
            triggerDetectionNow()
        case UInt16(kVK_Space):
            textBuffer.append(" ")
            scheduleDetection()
        case UInt16(kVK_Tab):
            textBuffer.append(" ")
        case UInt16(kVK_Escape):
            break
        default:
            if char.isLetter || char.isNumber || char.isPunctuation || char.isWhitespace {
                textBuffer.append(String(char))

                // Trigger immediately on sentence-ending punctuation
                if char == "." || char == "!" || char == "?" {
                    triggerDetectionNow()
                } else {
                    // Otherwise use debounce - trigger after user stops typing
                    scheduleDetection()
                }
            }
        }
    }

    /// Schedule detection with debounce - triggers after user stops typing
    private func scheduleDetection() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.debounceTimer?.invalidate()
            self.debounceTimer = Timer.scheduledTimer(withTimeInterval: self.debounceDelay, repeats: false) { [weak self] _ in
                self?.notifyBufferUpdate()
            }
        }
    }

    /// Trigger detection immediately (for Enter, punctuation)
    private func triggerDetectionNow() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.debounceTimer?.invalidate()
            self.debounceTimer = nil
            self.notifyBufferUpdate()
        }
    }

    private func notifyBufferUpdate() {
        let currentBuffer = textBuffer.content
        DispatchQueue.main.async { [weak self] in
            self?.onTextBufferUpdate?(currentBuffer)
        }
    }

    func clearBuffer() {
        textBuffer.clear()
    }
}
