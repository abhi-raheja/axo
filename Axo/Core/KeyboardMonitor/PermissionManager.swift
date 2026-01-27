import Foundation
import AppKit
import ApplicationServices

class PermissionManager {
    static let shared = PermissionManager()

    // Store timer reference to prevent deallocation during polling
    private var pollingTimer: Timer?
    private var revocationCheckTimer: Timer?
    private let revocationCheckInterval: TimeInterval = 30.0  // Check every 30 seconds

    /// Callback when permission is revoked during active monitoring
    var onPermissionRevoked: (() -> Void)?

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

        // Cancel any existing timer
        pollingTimer?.invalidate()

        // Store timer reference to prevent deallocation
        pollingTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            pollCount += 1

            if self?.hasAccessibilityPermission == true {
                timer.invalidate()
                self?.pollingTimer = nil
                DispatchQueue.main.async {
                    completion(true)
                }
            } else if pollCount >= maxPolls {
                timer.invalidate()
                self?.pollingTimer = nil
                DispatchQueue.main.async {
                    completion(false)
                }
            }
        }
    }

    func openAccessibilitySettings() {
        // Safe URL creation with fallback
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") else {
            Debug.log("Permission", "Failed to create settings URL")
            return
        }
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

    // MARK: - Permission Revocation Detection

    /// Start monitoring for permission revocation
    func startRevocationMonitoring() {
        stopRevocationMonitoring()  // Ensure no duplicate timers

        Debug.log("Permission", "Starting revocation monitoring (interval: \(revocationCheckInterval)s)")

        revocationCheckTimer = Timer.scheduledTimer(withTimeInterval: revocationCheckInterval, repeats: true) { [weak self] _ in
            self?.checkForRevocation()
        }
    }

    /// Stop monitoring for permission revocation
    func stopRevocationMonitoring() {
        revocationCheckTimer?.invalidate()
        revocationCheckTimer = nil
    }

    private func checkForRevocation() {
        if !hasAccessibilityPermission {
            Debug.log("Permission", "Permission revoked - notifying delegates")
            stopRevocationMonitoring()
            DispatchQueue.main.async { [weak self] in
                self?.onPermissionRevoked?()
                self?.showPermissionRevokedAlert()
            }
        }
    }

    private func showPermissionRevokedAlert() {
        let alert = NSAlert()
        alert.messageText = "Accessibility Permission Lost"
        alert.informativeText = "Axo has lost accessibility permission and can no longer detect self-critical language.\n\nPlease re-grant permission in System Settings to continue using Axo."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Open Settings")
        alert.addButton(withTitle: "OK")

        let response = alert.runModal()

        if response == .alertFirstButtonReturn {
            openAccessibilitySettings()
        }
    }
}
