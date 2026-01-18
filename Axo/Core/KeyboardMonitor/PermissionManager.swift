import Foundation
import AppKit
import ApplicationServices

class PermissionManager {
    static let shared = PermissionManager()

    private init() {}

    var hasAccessibilityPermission: Bool {
        AXIsProcessTrusted()
    }

    func requestAccessibilityPermission(completion: @escaping (Bool) -> Void) {
        if hasAccessibilityPermission {
            completion(true)
            return
        }

        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        let trusted = AXIsProcessTrustedWithOptions(options)

        if trusted {
            completion(true)
        } else {
            pollForPermission(completion: completion)
        }
    }

    private func pollForPermission(completion: @escaping (Bool) -> Void) {
        var pollCount = 0
        let maxPolls = 60

        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            pollCount += 1

            if self?.hasAccessibilityPermission == true {
                timer.invalidate()
                DispatchQueue.main.async {
                    completion(true)
                }
            } else if pollCount >= maxPolls {
                timer.invalidate()
                DispatchQueue.main.async {
                    completion(false)
                }
            }
        }
    }

    func openAccessibilitySettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
        NSWorkspace.shared.open(url)
    }

    func checkAndPromptIfNeeded() -> Bool {
        if hasAccessibilityPermission {
            return true
        }

        let alert = NSAlert()
        alert.messageText = "Accessibility Permission Required"
        alert.informativeText = "Axo needs accessibility access to detect self-critical language as you type. All detection happens locally on your device.\n\nClick 'Open Settings' to grant permission."
        alert.alertStyle = .informational
        alert.addButton(withTitle: "Open Settings")
        alert.addButton(withTitle: "Cancel")

        let response = alert.runModal()

        if response == .alertFirstButtonReturn {
            openAccessibilitySettings()
        }

        return false
    }
}
