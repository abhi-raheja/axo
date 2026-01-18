import SwiftUI

struct SuggestionCard: View {
    let text: String
    var onSelect: (() -> Void)?

    @State private var isHovering = false

    var body: some View {
        Button(action: {
            onSelect?()
        }) {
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
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isHovering ? Color.pink.opacity(0.1) : Color(nsColor: .controlBackgroundColor))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(isHovering ? Color.pink.opacity(0.3) : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovering = hovering
            }
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        SuggestionCard(text: "I'm still learning, and that's okay.")
        SuggestionCard(text: "This is challenging, but I'm doing my best.")
        SuggestionCard(text: "Everyone makes mistakes - it's part of growth.")
    }
    .padding()
    .frame(width: 350)
}
