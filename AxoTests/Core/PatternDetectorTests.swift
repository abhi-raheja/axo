import XCTest
@testable import Axo

final class PatternDetectorTests: XCTestCase {

    var detector: SelfCriticalPatternDetector!

    override func setUp() {
        super.setUp()
        detector = SelfCriticalPatternDetector()
    }

    override func tearDown() {
        detector = nil
        super.tearDown()
    }

    // MARK: - Detection Tests

    func test_detect_withMatchingPattern_returnsResult() {
        let result = detector.detect(in: "i'm so stupid")

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.category, .selfLabeling)
        XCTAssertEqual(result?.reframeKey, "stupid")
    }

    func test_detect_withNoMatch_returnsNil() {
        let result = detector.detect(in: "Today is a beautiful day")

        XCTAssertNil(result)
    }

    func test_detect_withEmptyString_returnsNil() {
        let result = detector.detect(in: "")

        XCTAssertNil(result)
    }

    func test_detect_returnsHighConfidenceMatch() {
        let result = detector.detect(in: "i'm such an idiot")

        XCTAssertNotNil(result)
        XCTAssertTrue(result!.isHighConfidence)
        XCTAssertGreaterThanOrEqual(result!.confidence, 0.8)
    }

    // MARK: - Cooldown Behavior Tests

    func test_detect_withinCooldown_returnsNil() {
        // First detection should succeed
        let result1 = detector.detect(in: "i'm so stupid")
        XCTAssertNotNil(result1)

        // Immediate second detection of same pattern should be blocked
        let result2 = detector.detect(in: "i'm so stupid")
        XCTAssertNil(result2)
    }

    func test_detect_differentPatterns_haveSeparateCooldowns() {
        // First pattern detection
        let result1 = detector.detect(in: "i'm so stupid")
        XCTAssertNotNil(result1)

        // Different pattern should still work
        let result2 = detector.detect(in: "i'm a failure")
        XCTAssertNotNil(result2)
    }

    func test_resetCooldown_allowsImmediateRedetection() {
        // First detection
        let result1 = detector.detect(in: "i'm so stupid")
        XCTAssertNotNil(result1)

        // Reset the cooldown for this pattern
        detector.resetCooldown(for: "stupid")

        // Should now detect again
        let result2 = detector.detect(in: "i'm so stupid")
        XCTAssertNotNil(result2)
    }

    func test_resetAllCooldowns_clearsAll() {
        // Trigger multiple patterns
        _ = detector.detect(in: "i'm so stupid")
        _ = detector.detect(in: "i'm a failure")
        _ = detector.detect(in: "i'm worthless")

        // Reset all cooldowns
        detector.resetAllCooldowns()

        // All patterns should detect again
        XCTAssertNotNil(detector.detect(in: "i'm so stupid"))
        XCTAssertNotNil(detector.detect(in: "i'm a failure"))
        XCTAssertNotNil(detector.detect(in: "i'm worthless"))
    }

    // MARK: - Detection Result Tests

    func test_detect_resultContainsMatchedText() {
        let result = detector.detect(in: "i'm so stupid sometimes")

        XCTAssertNotNil(result)
        XCTAssertFalse(result!.matchedText.isEmpty)
    }

    func test_detect_resultContainsCategory() {
        let result = detector.detect(in: "i'm such a failure")

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.category, .selfLabeling)
    }

    func test_detect_resultContainsReframeKey() {
        let result = detector.detect(in: "i always mess up")

        XCTAssertNotNil(result)
        XCTAssertFalse(result!.reframeKey.isEmpty)
    }

    // MARK: - Various Pattern Category Tests

    func test_detect_selfLabelingPattern() {
        detector.resetAllCooldowns()
        let result = detector.detect(in: "i'm such a loser")

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.category, .selfLabeling)
    }

    func test_detect_absoluteNegativePattern() {
        detector.resetAllCooldowns()
        let result = detector.detect(in: "i never get anything right")

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.category, .absoluteNegative)
    }

    func test_detect_selfBlamePattern() {
        detector.resetAllCooldowns()
        let result = detector.detect(in: "it's all my fault")

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.category, .selfBlame)
    }

    func test_detect_catastrophizingPattern() {
        detector.resetAllCooldowns()
        let result = detector.detect(in: "everything is ruined")

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.category, .catastrophizing)
    }

    func test_detect_worthlessnessPattern() {
        detector.resetAllCooldowns()
        let result = detector.detect(in: "i hate myself")

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.category, .worthlessness)
    }

    func test_detect_impostorPattern() {
        detector.resetAllCooldowns()
        let result = detector.detect(in: "i'm such a fraud")

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.category, .impostor)
    }

    // MARK: - Case Insensitivity Tests

    func test_detect_caseInsensitive() {
        detector.resetAllCooldowns()
        let result = detector.detect(in: "I'M SO STUPID")

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.category, .selfLabeling)
    }

    // MARK: - High Confidence Threshold Tests

    func test_detectReturnsIsHighConfidence() {
        let result = detector.detect(in: "i'm so stupid")

        XCTAssertNotNil(result)
        XCTAssertTrue(result!.isHighConfidence)
    }
}
