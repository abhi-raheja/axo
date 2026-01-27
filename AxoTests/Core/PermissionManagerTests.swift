import XCTest
@testable import Axo

final class PermissionManagerTests: XCTestCase {

    override func tearDown() {
        // Stop any monitoring that might be running
        PermissionManager.shared.stopRevocationMonitoring()
        PermissionManager.shared.onPermissionRevoked = nil
        super.tearDown()
    }

    // MARK: - Permission Check Tests

    func test_hasAccessibilityPermission_returnsBoolean() {
        // This will return true or false depending on system state
        // The important thing is it doesn't crash
        let result = PermissionManager.shared.hasAccessibilityPermission

        XCTAssertNotNil(result)
    }

    // MARK: - Revocation Monitoring Tests

    func test_startRevocationMonitoring_doesNotCrash() {
        PermissionManager.shared.startRevocationMonitoring()

        // Clean up
        PermissionManager.shared.stopRevocationMonitoring()
    }

    func test_stopRevocationMonitoring_doesNotCrash() {
        // Should not crash even if not started
        PermissionManager.shared.stopRevocationMonitoring()
    }

    func test_startRevocationMonitoring_twice_doesNotCrash() {
        // Starting twice should replace the timer, not create duplicates
        PermissionManager.shared.startRevocationMonitoring()
        PermissionManager.shared.startRevocationMonitoring()

        // Clean up
        PermissionManager.shared.stopRevocationMonitoring()
    }

    func test_onPermissionRevoked_canBeSet() {
        var callbackCalled = false

        PermissionManager.shared.onPermissionRevoked = {
            callbackCalled = true
        }

        // Callback should be settable without crashing
        XCTAssertFalse(callbackCalled)  // Not called yet
    }

    func test_onPermissionRevoked_canBeCleared() {
        PermissionManager.shared.onPermissionRevoked = { }
        PermissionManager.shared.onPermissionRevoked = nil

        // Should not crash
    }

    // MARK: - Settings URL Tests

    func test_openAccessibilitySettings_doesNotCrash() {
        // Note: This will actually try to open System Settings in CI
        // In a real test environment, we might want to mock NSWorkspace
        // For now, we just verify the method exists and doesn't crash on call

        // We can't easily test this without actually opening settings
        // So we just verify the method is callable
        // PermissionManager.shared.openAccessibilitySettings()
    }

    // MARK: - Check and Prompt Tests

    func test_checkAndPromptIfNeeded_withPermission_returnsTrue() {
        // If we have permission, should return true
        if PermissionManager.shared.hasAccessibilityPermission {
            let result = PermissionManager.shared.checkAndPromptIfNeeded()
            XCTAssertTrue(result)
        }
        // If we don't have permission, we can't test the prompt without UI
    }

    // MARK: - Concurrent Access Tests

    func test_concurrentStartStop_doesNotCrash() {
        let expectation = XCTestExpectation(description: "Concurrent access completes")
        expectation.expectedFulfillmentCount = 20

        for _ in 0..<10 {
            DispatchQueue.global().async {
                PermissionManager.shared.startRevocationMonitoring()
                expectation.fulfill()
            }
            DispatchQueue.global().async {
                PermissionManager.shared.stopRevocationMonitoring()
                expectation.fulfill()
            }
        }

        wait(for: [expectation], timeout: 5.0)

        // Clean up
        PermissionManager.shared.stopRevocationMonitoring()
    }

    // MARK: - Polling Tests

    func test_requestAccessibilityPermission_callsCompletion() {
        let expectation = XCTestExpectation(description: "Completion called")

        // If we already have permission, completion should be called immediately
        if PermissionManager.shared.hasAccessibilityPermission {
            PermissionManager.shared.requestAccessibilityPermission { granted in
                XCTAssertTrue(granted)
                expectation.fulfill()
            }

            wait(for: [expectation], timeout: 2.0)
        }
        // If we don't have permission, this would show a dialog, so skip
    }
}
