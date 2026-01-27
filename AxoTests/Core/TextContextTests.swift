import XCTest
@testable import Axo

final class TextContextTests: XCTestCase {

    override func setUp() {
        super.setUp()
        // Clear any existing context
        TextContext.shared.clearContext()
    }

    override func tearDown() {
        TextContext.shared.clearContext()
        super.tearDown()
    }

    // MARK: - Context State Tests

    func test_hasContext_withoutCapture_returnsFalse() {
        XCTAssertFalse(TextContext.shared.hasContext)
    }

    func test_clearContext_resetsState() {
        // We can't easily capture a real context in tests,
        // but we can verify clearContext doesn't crash
        TextContext.shared.clearContext()

        XCTAssertFalse(TextContext.shared.hasContext)
    }

    // MARK: - Replacement Without Context Tests

    func test_applyReplacement_withoutContext_returnsTrue() {
        // Without captured context, it should fall back to clipboard method
        // which always returns true (attempted)
        let result = TextContext.shared.applyReplacement(with: "test replacement")

        // The clipboard fallback returns true
        XCTAssertTrue(result)
    }

    func test_applyReplacement_withEmptyText_returnsTrue() {
        let result = TextContext.shared.applyReplacement(with: "")

        XCTAssertTrue(result)
    }

    func test_applyReplacement_withLongText_returnsTrue() {
        let longText = String(repeating: "This is a very long replacement text. ", count: 100)
        let result = TextContext.shared.applyReplacement(with: longText)

        XCTAssertTrue(result)
    }

    // MARK: - Context Capture Tests (Limited without UI)

    func test_captureContext_withEmptyText_doesNotCrash() {
        // Should not crash with empty text
        TextContext.shared.captureContext(detectedText: "")

        // Context may or may not be captured depending on system state
        // The important thing is it doesn't crash
    }

    func test_captureContext_withValidText_doesNotCrash() {
        // Should not crash with valid text
        TextContext.shared.captureContext(detectedText: "test phrase")

        // Context may or may not be captured depending on system state
    }

    // MARK: - Unicode Text Tests

    func test_applyReplacement_withUnicodeText_doesNotCrash() {
        let unicodeText = "This has emoji \u{1F600} and special chars \u{2764}"
        let result = TextContext.shared.applyReplacement(with: unicodeText)

        XCTAssertTrue(result)
    }

    func test_captureContext_withUnicodeText_doesNotCrash() {
        TextContext.shared.captureContext(detectedText: "I'm feeling \u{1F622}")
    }

    // MARK: - Multiple Operations Tests

    func test_multipleCaptures_doesNotCrash() {
        // Rapid captures should not cause issues
        for i in 0..<10 {
            TextContext.shared.captureContext(detectedText: "test \(i)")
        }
    }

    func test_multipleReplacements_doesNotCrash() {
        // Rapid replacements should not cause issues
        for i in 0..<10 {
            _ = TextContext.shared.applyReplacement(with: "replacement \(i)")
        }
    }

    func test_captureAndClear_cycle_doesNotCrash() {
        for _ in 0..<5 {
            TextContext.shared.captureContext(detectedText: "test")
            TextContext.shared.clearContext()
        }

        XCTAssertFalse(TextContext.shared.hasContext)
    }
}
