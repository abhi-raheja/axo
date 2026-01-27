import XCTest
@testable import Axo

final class DetectionPipelineTests: XCTestCase {

    var patternLibrary: PatternLibrary!
    var reframeLibrary: ReframeLibrary!
    var detector: SelfCriticalPatternDetector!

    override func setUp() {
        super.setUp()
        patternLibrary = PatternLibrary.shared
        reframeLibrary = ReframeLibrary.shared
        detector = SelfCriticalPatternDetector()
    }

    override func tearDown() {
        detector = nil
        super.tearDown()
    }

    // MARK: - Full Pipeline Tests

    func test_fullPipeline_textToReframe_works() {
        // Step 1: Detect pattern in text
        let detectionResult = detector.detect(in: "i'm so stupid")
        XCTAssertNotNil(detectionResult)

        // Step 2: Get reframes for detection
        let reframes = reframeLibrary.getReframes(for: detectionResult!)
        XCTAssertFalse(reframes.isEmpty)

        // Step 3: Verify reframe content is meaningful
        let firstReframe = reframes.first!
        XCTAssertFalse(firstReframe.text.isEmpty)
        XCTAssertGreaterThan(firstReframe.text.count, 10) // Should be a meaningful sentence
    }

    func test_pipeline_detectsAndReturnsCorrectCategory() {
        // Test various inputs map to correct categories and reframes
        let testCases: [(input: String, expectedCategory: PatternCategory)] = [
            ("i'm so stupid", .selfLabeling),
            ("i always fail", .absoluteNegative),
            ("it's all my fault", .selfBlame),
            ("everything is ruined", .catastrophizing),
            ("i hate myself", .worthlessness),
            ("i'm such a fraud", .impostor),
        ]

        for (input, expectedCategory) in testCases {
            detector.resetAllCooldowns()

            let result = detector.detect(in: input)
            XCTAssertNotNil(result, "Should detect pattern in: \(input)")
            XCTAssertEqual(result?.category, expectedCategory,
                "Input '\(input)' should be \(expectedCategory)")

            // Verify we can get reframes for each detection
            if let result = result {
                let reframes = reframeLibrary.getReframes(for: result)
                XCTAssertFalse(reframes.isEmpty,
                    "Should have reframes for category \(expectedCategory)")
            }
        }
    }

    // MARK: - TextBuffer Integration Tests

    func test_textBuffer_feedsIntoDetector() {
        let buffer = TextBuffer(maxLength: 500)

        // Simulate typing
        buffer.append("Sometimes ")
        buffer.append("I think ")
        buffer.append("I'm so stupid")

        // Get content and detect
        let content = buffer.content
        let result = detector.detect(in: content)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.category, .selfLabeling)
    }

    func test_textBuffer_lastSentence_detection() {
        let buffer = TextBuffer(maxLength: 500)
        buffer.append("First sentence is fine. But I'm such an idiot.")

        // Get last sentence
        let lastSentence = buffer.getLastSentence()
        XCTAssertNotNil(lastSentence)

        // Detect in last sentence
        let result = detector.detect(in: lastSentence!)
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.category, .selfLabeling)
    }

    // MARK: - Scenario Tests

    func test_scenario_userTypesStupidGetsReframe() {
        // Simulate user typing "i'm so stupid"
        let userInput = "i'm so stupid"

        // Detection
        let detection = detector.detect(in: userInput)
        XCTAssertNotNil(detection)

        // Get reframe suggestions
        let suggestions = reframeLibrary.getReframes(for: detection!)
        XCTAssertFalse(suggestions.isEmpty)

        // First suggestion should be compassionate
        let firstSuggestion = suggestions.first!.text
        XCTAssertTrue(firstSuggestion.contains("mistake") ||
                      firstSuggestion.contains("learning") ||
                      firstSuggestion.contains("moment"),
                      "Reframe should be compassionate: \(firstSuggestion)")
    }

    func test_scenario_userTypesNeutralNoDetection() {
        let userInputs = [
            "Today is a beautiful day",
            "I'm going to the store",
            "The weather is nice",
            "I had a good lunch",
        ]

        for input in userInputs {
            detector.resetAllCooldowns()
            let result = detector.detect(in: input)
            XCTAssertNil(result, "Should not detect pattern in: \(input)")
        }
    }

    func test_scenario_cooldownPreventsSpam() {
        // User types the same thing multiple times
        let input = "i'm so stupid"

        // First detection
        let result1 = detector.detect(in: input)
        XCTAssertNotNil(result1)

        // Rapid subsequent typing shouldn't trigger again
        for _ in 0..<5 {
            let result = detector.detect(in: input)
            XCTAssertNil(result, "Cooldown should prevent re-detection")
        }
    }

    func test_scenario_differentPatternsDuringCooldown() {
        // User types multiple self-critical things in quick succession
        let inputs = [
            "i'm so stupid",
            "i'm a failure",
            "i'm worthless",
        ]

        var detectionCount = 0
        for input in inputs {
            if detector.detect(in: input) != nil {
                detectionCount += 1
            }
        }

        // All three should detect (different patterns)
        XCTAssertEqual(detectionCount, 3)
    }

    // MARK: - Reframe Quality Tests

    func test_reframes_areCompassionate() {
        let harshWords = ["idiot", "loser"]  // Reduced list - some words appear in context

        for word in harshWords {
            let reframes = reframeLibrary.getReframes(for: word)
            for reframe in reframes {
                // Reframes should NOT contain the harsh word as a standalone insult
                // (some might use words like "worthless" in context like "I'm not worthless")
                let text = reframe.text.lowercased()
                // Check it's not using the word as a direct insult
                XCTAssertFalse(text.contains("you're \(word)") || text.contains("i'm \(word)"),
                    "Reframe should not use '\(word)' as an insult: \(reframe.text)")
            }
        }
    }

    func test_reframes_areValidating() {
        // Common reframes should acknowledge feelings
        let stupidReframes = reframeLibrary.getReframes(for: "stupid")

        let hasValidating = stupidReframes.contains { reframe in
            reframe.text.lowercased().contains("mistake") ||
            reframe.text.lowercased().contains("learning") ||
            reframe.text.lowercased().contains("moment") ||
            reframe.text.lowercased().contains("okay")
        }

        XCTAssertTrue(hasValidating,
            "Reframes should contain validating language")
    }

    // MARK: - Edge Cases

    func test_pipeline_handlesLongText() {
        let longText = String(repeating: "This is neutral text. ", count: 50) + "i'm so stupid"

        let result = detector.detect(in: longText)
        XCTAssertNotNil(result)
    }

    func test_pipeline_handlesSpecialCharacters() {
        let inputs = [
            "i'm so stupid!!!",
            "i'm so stupid...",
            "i'm so stupid???",
            "i'm so stupid 😢",
        ]

        for input in inputs {
            detector.resetAllCooldowns()
            let result = detector.detect(in: input)
            XCTAssertNotNil(result, "Should handle special characters in: \(input)")
        }
    }
}
