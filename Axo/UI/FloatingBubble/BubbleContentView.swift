import SwiftUI

struct BubbleContentView: View {
    var detectedText: String = ""
    var category: PatternCategory = .selfLabeling
    var onDismiss: () -> Void = {}
    var onReframe: () -> Void = {}

    @State private var isExpanded: Bool = false
    @State private var isHovering: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            heartIcon

            if isExpanded {
                expandedContent
            }
        }
        .padding(.horizontal, isExpanded ? 16 : 12)
        .padding(.vertical, isExpanded ? 12 : 10)
        .background(bubbleBackground)
        .clipShape(RoundedRectangle(cornerRadius: isExpanded ? 16 : 24))
        .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 4)
        .onHover { hovering in
            isHovering = hovering
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: isExpanded)
        .animation(.easeInOut(duration: 0.2), value: isHovering)
    }

    @ViewBuilder
    private var heartIcon: some View {
        let baseIcon = Image(systemName: "heart.fill")
            .font(.system(size: isExpanded ? 20 : 24))
            .foregroundStyle(
                LinearGradient(
                    colors: [.pink, .pink.opacity(0.7)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )

        if #available(macOS 14.0, *) {
            baseIcon.symbolEffect(.pulse, options: .repeating, value: !isExpanded)
        } else {
            baseIcon
        }
    }

    private var expandedContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("I noticed you wrote:")
                .font(.caption)
                .foregroundStyle(.secondary)

            Text("\"\(detectedText)\"")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(.pink)
                .fixedSize(horizontal: false, vertical: true)

            Text("Would you like to reframe that?")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                Button("Yes, help me") {
                    onReframe()
                }
                .buttonStyle(.borderedProminent)
                .tint(.pink)
                .controlSize(.small)

                Button("Dismiss") {
                    onDismiss()
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
        .frame(maxWidth: 220)
        .transition(.opacity.combined(with: .move(edge: .leading)))
    }

    private var bubbleBackground: some View {
        ZStack {
            if #available(macOS 14.0, *) {
                RoundedRectangle(cornerRadius: isExpanded ? 16 : 24)
                    .fill(.ultraThinMaterial)
            } else {
                RoundedRectangle(cornerRadius: isExpanded ? 16 : 24)
                    .fill(Color(nsColor: .windowBackgroundColor))
            }
        }
    }

    func expand() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            isExpanded = true
        }
    }
}

#Preview("Collapsed") {
    BubbleContentView()
        .padding()
        .background(.gray.opacity(0.2))
}

#Preview("Expanded") {
    BubbleContentView(
        detectedText: "I always mess up",
        category: .absoluteNegative
    )
    .onAppear {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
        }
    }
    .padding()
    .background(.gray.opacity(0.2))
}
