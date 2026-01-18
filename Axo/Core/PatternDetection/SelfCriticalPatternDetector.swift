import Foundation
import NaturalLanguage

class SelfCriticalPatternDetector {
    private let patternLibrary = PatternLibrary.shared
    private let sentimentAnalyzer = NLTagger(tagSchemes: [.sentimentScore])
    private var lastDetectionTime: Date?
    private let cooldownInterval: TimeInterval = 10.0

    func detect(in text: String) -> DetectionResult? {
        // Cooldown check
        if let lastTime = lastDetectionTime,
           Date().timeIntervalSince(lastTime) < cooldownInterval {
            return nil
        }

        let normalizedText = text.lowercased()

        // Find pattern matches using hand-crafted lexicon
        let patternMatches = patternLibrary.findMatches(in: normalizedText)

        guard let bestMatch = patternMatches.first else {
            return nil
        }

        // Use sentiment analysis to boost confidence
        let sentimentBoost = analyzeSentiment(text: text)
        let adjustedConfidence = min(bestMatch.confidence + sentimentBoost, 1.0)

        if adjustedConfidence >= 0.8 {
            lastDetectionTime = Date()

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

    func resetCooldown() {
        lastDetectionTime = nil
    }
}
