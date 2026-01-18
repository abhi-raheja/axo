import Foundation

struct DetectionResult {
    let matchedText: String
    let category: PatternCategory
    let confidence: Double
    let pattern: String
    let reframeKey: String
    let range: Range<String.Index>

    var isHighConfidence: Bool {
        confidence >= 0.8
    }
}
