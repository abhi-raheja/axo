import Foundation
import AppKit
import Carbon.HIToolbox

class GlobalKeyboardMonitor {
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var textBuffer: TextBuffer
    private var isRunning = false

    var onTextBufferUpdate: ((String) -> Void)?

    init() {
        self.textBuffer = TextBuffer(maxLength: 500)
    }

    func start() {
        print("[Axo] GlobalKeyboardMonitor.start() called")
        guard !isRunning else {
            print("[Axo] Already running, skipping")
            return
        }

        let hasPermission = PermissionManager.shared.hasAccessibilityPermission
        print("[Axo] Has accessibility permission: \(hasPermission)")

        guard hasPermission else {
            print("[Axo] Accessibility permission not granted")
            return
        }

        let eventMask: CGEventMask = (1 << CGEventType.keyDown.rawValue)
        print("[Axo] Event mask: \(eventMask)")

        let callback: CGEventTapCallBack = { proxy, type, event, refcon in
            guard let refcon = refcon else { return Unmanaged.passRetained(event) }

            let monitor = Unmanaged<GlobalKeyboardMonitor>.fromOpaque(refcon).takeUnretainedValue()

            if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                print("[Axo] Event tap was disabled, re-enabling...")
                CGEvent.tapEnable(tap: monitor.eventTap!, enable: true)
                return Unmanaged.passRetained(event)
            }

            print("[Axo] Key event received!")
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
            print("[Axo] ERROR: Failed to create event tap - this usually means accessibility permission is not properly granted")
            return
        }

        print("[Axo] Event tap created successfully")

        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)

        guard let runLoopSource = runLoopSource else {
            print("[Axo] ERROR: Failed to create run loop source")
            return
        }

        print("[Axo] Run loop source created")

        CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: eventTap, enable: true)

        isRunning = true
        print("[Axo] Keyboard monitoring started successfully!")
    }

    func stop() {
        guard isRunning else { return }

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

        print("Keyboard monitoring stopped")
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
        case UInt16(kVK_Return), UInt16(kVK_ANSI_KeypadEnter):
            textBuffer.append(" ")
            notifyBufferUpdate()
        case UInt16(kVK_Space):
            textBuffer.append(" ")
            notifyBufferUpdate()
        case UInt16(kVK_Tab):
            textBuffer.append(" ")
        case UInt16(kVK_Escape):
            break
        default:
            if char.isLetter || char.isNumber || char.isPunctuation || char.isWhitespace {
                textBuffer.append(String(char))

                if char == " " || char == "." || char == "!" || char == "?" {
                    notifyBufferUpdate()
                }
            }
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
