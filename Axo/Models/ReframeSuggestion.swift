import Foundation

struct ReframeSuggestion: Identifiable, Equatable {
    let id: UUID
    let text: String
    let isAIGenerated: Bool

    init(text: String, isAIGenerated: Bool = false) {
        self.id = UUID()
        self.text = text
        self.isAIGenerated = isAIGenerated
    }

    static func == (lhs: ReframeSuggestion, rhs: ReframeSuggestion) -> Bool {
        lhs.id == rhs.id
    }
}
