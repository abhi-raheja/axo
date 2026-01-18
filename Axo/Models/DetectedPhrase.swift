import Foundation

struct DetectedPhrase: Identifiable, Equatable {
    let id: UUID
    let text: String
    let category: PatternCategory
    let confidence: Double
    let reframeKey: String
    let detectedAt: Date

    init(text: String, category: PatternCategory, confidence: Double, reframeKey: String) {
        self.id = UUID()
        self.text = text
        self.category = category
        self.confidence = confidence
        self.reframeKey = reframeKey
        self.detectedAt = Date()
    }

    static func == (lhs: DetectedPhrase, rhs: DetectedPhrase) -> Bool {
        lhs.id == rhs.id
    }
}
