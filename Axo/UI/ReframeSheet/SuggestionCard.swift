import SwiftUI

struct SuggestionCard: View {
    let text: String
    var isAIGenerated: Bool = false
    var isDisabled: Bool = false
    var onSelect: (() -> Void)?

    @State private var isHovering = false

    var body: some View {
        Button(action: {
            onSelect?()
        }) {
            VStack(alignment: .leading, spacing: 8) {
                // AI badge for AI-generated suggestions
                if isAIGenerated {
                    HStack(spacing: 4) {
                        Image(systemName: "sparkles")
                            .font(.caption2)
                        Text("AI Suggestion")
                            .font(.caption2)
                            .fontWeight(.medium)
                    }
                    .foregroundStyle(.purple)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        Capsule()
                            .fill(Color.purple.opacity(0.15))
                    )
                }

                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "quote.opening")
                        .font(.caption)
                        .foregroundStyle(.pink.opacity(0.6))

                    Text(text)
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Spacer(minLength: 0)

                    Image(systemName: "arrow.right.circle")
                        .foregroundStyle(.pink)
                        .opacity(isHovering ? 1 : 0.5)
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isHovering && !isDisabled ? Color.pink.opacity(0.1) : Color(nsColor: .controlBackgroundColor))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(isHovering && !isDisabled ? Color.pink.opacity(0.3) : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.6 : 1.0)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovering = hovering
            }
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        SuggestionCard(text: "I'm still learning, and that's okay.", isAIGenerated: true)
        SuggestionCard(text: "This is challenging, but I'm doing my best.")
        SuggestionCard(text: "Everyone makes mistakes - it's part of growth.", isDisabled: true)
    }
    .padding()
    .frame(width: 350)
}
