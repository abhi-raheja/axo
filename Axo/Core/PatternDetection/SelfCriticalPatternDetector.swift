import Foundation
import NaturalLanguage

class SelfCriticalPatternDetector {
    private let patternLibrary = PatternLibrary.shared
    private let sentimentAnalyzer = NLTagger(tagSchemes: [.sentimentScore])

    // Per-pattern cooldown: tracks last detection time for each pattern
    private var patternCooldowns: [String: Date] = [:]
    private let cooldownInterval: TimeInterval = 10.0

    func detect(in text: String) -> DetectionResult? {
        let normalizedText = text.lowercased()

        // Find pattern matches using hand-crafted lexicon
        let patternMatches = patternLibrary.findMatches(in: normalizedText)

        Debug.log("Detector", "Checking text (\(normalizedText.count) chars)")
        Debug.log("Detector", "Found \(patternMatches.count) pattern matches")

        guard let bestMatch = patternMatches.first else {
            return nil
        }

        Debug.log("Detector", "Best match: '\(bestMatch.matchedText)' (confidence: \(bestMatch.confidence))")

        // Per-pattern cooldown check - same phrase won't re-trigger, but different phrases will
        if let lastTime = patternCooldowns[bestMatch.reframeKey],
           Date().timeIntervalSince(lastTime) < cooldownInterval {
            Debug.log("Detector", "Cooldown active for pattern '\(bestMatch.reframeKey)' - skipping")
            return nil
        }

        // Use sentiment analysis to boost confidence
        let sentimentBoost = analyzeSentiment(text: text)
        let adjustedConfidence = min(bestMatch.confidence + sentimentBoost, 1.0)

        if adjustedConfidence >= 0.8 {
            // Set cooldown for this specific pattern
            patternCooldowns[bestMatch.reframeKey] = Date()
            Debug.log("Detector", "Detection triggered for '\(bestMatch.matchedText)' (pattern: \(bestMatch.reframeKey))")

            return DetectionResult(
                matchedText: bestMatch.matchedText,
                category: bestMatch.category,
                confidence: adjustedConfidence,
                pattern: bestMatch.pattern,
                reframeKey: bestMatch.reframeKey,
                range: bestMatch.range
            )
        }

        return nil
    }

    private func analyzeSentiment(text: String) -> Double {
        sentimentAnalyzer.string = text

        var totalScore: Double = 0
        var count: Int = 0

        sentimentAnalyzer.enumerateTags(
            in: text.startIndex..<text.endIndex,
            unit: .sentence,
            scheme: .sentimentScore,
            options: [.omitWhitespace]
        ) { tag, range in
            if let tag = tag, let score = Double(tag.rawValue) {
                totalScore += score
                count += 1
            }
            return true
        }

        guard count > 0 else { return 0 }

        let averageScore = totalScore / Double(count)

        // Boost confidence for negative sentiment
        if averageScore < -0.5 {
            return 0.1
        } else if averageScore < -0.2 {
            return 0.05
        } else {
            return 0
        }
    }

    /// Reset cooldown for a specific pattern (called when user dismisses indicator)
    func resetCooldown(for reframeKey: String) {
        patternCooldowns.removeValue(forKey: reframeKey)
        Debug.log("Detector", "Cooldown reset for pattern '\(reframeKey)'")
    }

    /// Reset all cooldowns
    func resetAllCooldowns() {
        patternCooldowns.removeAll()
        Debug.log("Detector", "All cooldowns reset")
    }
}
