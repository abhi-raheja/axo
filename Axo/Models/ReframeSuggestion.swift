import Foundation

struct ReframeSuggestion: Identifiable, Equatable {
    let id: UUID
    let text: String

    init(text: String) {
        self.id = UUID()
        self.text = text
    }

    static func == (lhs: ReframeSuggestion, rhs: ReframeSuggestion) -> Bool {
        lhs.id == rhs.id
    }
}
