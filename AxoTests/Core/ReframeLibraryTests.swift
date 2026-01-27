import XCTest
@testable import Axo

final class ReframeLibraryTests: XCTestCase {

    var reframeLibrary: ReframeLibrary!

    override func setUp() {
        super.setUp()
        reframeLibrary = ReframeLibrary.shared
    }

    // MARK: - Direct Key Lookup Tests

    func test_getReframes_forStupid_returnsSuggestions() {
        let reframes = reframeLibrary.getReframes(for: "stupid")

        XCTAssertFalse(reframes.isEmpty)
        XCTAssertGreaterThanOrEqual(reframes.count, 1)
    }

    func test_getReframes_forIdiot_returnsSuggestions() {
        let reframes = reframeLibrary.getReframes(for: "idiot")

        XCTAssertFalse(reframes.isEmpty)
        XCTAssertGreaterThanOrEqual(reframes.count, 1)
    }

    func test_getReframes_forFailure_returnsSuggestions() {
        let reframes = reframeLibrary.getReframes(for: "failure")

        XCTAssertFalse(reframes.isEmpty)
        XCTAssertGreaterThanOrEqual(reframes.count, 1)
    }

    func test_getReframes_forWorthless_returnsSuggestions() {
        let reframes = reframeLibrary.getReframes(for: "worthless")

        XCTAssertFalse(reframes.isEmpty)
    }

    func test_getReframes_forUnknownKey_returnsEmpty() {
        let reframes = reframeLibrary.getReframes(for: "nonexistent_key_12345")

        XCTAssertTrue(reframes.isEmpty)
    }

    // MARK: - Category Fallback Tests

    func test_getReframes_forSelfLabelingCategory_returnsFallbacks() {
        let reframes = reframeLibrary.getReframes(for: .selfLabeling)

        XCTAssertFalse(reframes.isEmpty)
        XCTAssertGreaterThanOrEqual(reframes.count, 1)
    }

    func test_getReframes_forAbsoluteNegativeCategory_returnsFallbacks() {
        let reframes = reframeLibrary.getReframes(for: .absoluteNegative)

        XCTAssertFalse(reframes.isEmpty)
    }

    func test_getReframes_forCatastrophizingCategory_returnsFallbacks() {
        let reframes = reframeLibrary.getReframes(for: .catastrophizing)

        XCTAssertFalse(reframes.isEmpty)
    }

    func test_getReframes_forWortlessnesCategory_returnsFallbacks() {
        let reframes = reframeLibrary.getReframes(for: .worthlessness)

        XCTAssertFalse(reframes.isEmpty)
    }

    func test_getReframes_forImpostorCategory_returnsFallbacks() {
        let reframes = reframeLibrary.getReframes(for: .impostor)

        XCTAssertFalse(reframes.isEmpty)
    }

    // MARK: - Detection Result Tests

    func test_getReframes_forDetectionResult_prefersSpecific() {
        // Create a DetectionResult with a known reframeKey
        let result = DetectionResult(
            matchedText: "i'm stupid",
            category: .selfLabeling,
            confidence: 0.95,
            pattern: "test pattern",
            reframeKey: "stupid",
            range: "test".startIndex..<"test".endIndex
        )

        let reframes = reframeLibrary.getReframes(for: result)

        XCTAssertFalse(reframes.isEmpty)
        // Should get the specific "stupid" reframes
        XCTAssertGreaterThanOrEqual(reframes.count, 1)
    }

    func test_getReframes_forDetectionResult_fallsBackToCategory() {
        // Create a DetectionResult with an unknown reframeKey
        let result = DetectionResult(
            matchedText: "unknown pattern",
            category: .selfLabeling,
            confidence: 0.95,
            pattern: "test pattern",
            reframeKey: "nonexistent_key",
            range: "test".startIndex..<"test".endIndex
        )

        let reframes = reframeLibrary.getReframes(for: result)

        // Should fall back to category reframes
        XCTAssertFalse(reframes.isEmpty)
    }

    // MARK: - Content Validation Tests

    func test_allReframes_areNonEmpty() {
        let testKeys = ["stupid", "idiot", "failure", "worthless", "loser", "pathetic"]

        for key in testKeys {
            let reframes = reframeLibrary.getReframes(for: key)
            for reframe in reframes {
                XCTAssertFalse(reframe.text.isEmpty, "Reframe for '\(key)' should not be empty")
            }
        }
    }

    func test_allReframes_areReasonableLength() {
        let testKeys = ["stupid", "idiot", "failure", "worthless", "loser"]

        for key in testKeys {
            let reframes = reframeLibrary.getReframes(for: key)
            for reframe in reframes {
                // Reframes should be concise (under 150 characters)
                XCTAssertLessThanOrEqual(reframe.text.count, 150,
                    "Reframe '\(reframe.text)' for '\(key)' is too long")
            }
        }
    }

    func test_allCategoriesHaveFallbacks() {
        let categoriesToTest: [PatternCategory] = [
            .selfLabeling, .absoluteNegative, .selfBlame, .catastrophizing,
            .worthlessness, .hopelessness, .socialComparison, .mindReading,
            .fortuneTelling, .emotionalReasoning, .shouldStatements, .discounting,
            .impostor, .helplessness, .selfDoubt, .regret, .anxiety
        ]

        for category in categoriesToTest {
            let reframes = reframeLibrary.getReframes(for: category)
            XCTAssertFalse(reframes.isEmpty,
                "Category \(category) should have fallback reframes")
        }
    }

    // MARK: - Common Reframe Key Tests

    func test_commonReframeKeys_haveSuggestions() {
        let commonKeys = [
            "stupid", "idiot", "failure", "loser", "worthless", "worst",
            "terrible_at", "suck", "always_mess_up", "never_right",
            "my_fault", "should_have", "hate_myself", "dont_deserve",
            "fraud", "dont_belong", "hopeless", "nothing_works"
        ]

        for key in commonKeys {
            let reframes = reframeLibrary.getReframes(for: key)
            XCTAssertFalse(reframes.isEmpty,
                "Key '\(key)' should have reframe suggestions")
        }
    }

    // MARK: - ReframeSuggestion Model Tests

    func test_reframeSuggestion_hasCorrectText() {
        let reframes = reframeLibrary.getReframes(for: "stupid")

        XCTAssertFalse(reframes.isEmpty)
        XCTAssertTrue(reframes.first!.text.count > 0)
    }

    func test_reframeSuggestion_isIdentifiable() {
        let reframes = reframeLibrary.getReframes(for: "stupid")

        XCTAssertFalse(reframes.isEmpty)
        // Each ReframeSuggestion should have a unique id
        let ids = Set(reframes.map { $0.id })
        XCTAssertEqual(ids.count, reframes.count, "All reframes should have unique IDs")
    }
}
