import SwiftUI

struct IndicatorContentView: View {
    var detectedText: String = ""
    var reframeSuggestions: [ReframeSuggestion] = []
    var isLoadingSuggestions: Bool = false
    var isExpanded: Bool = false
    var onDismiss: () -> Void = {}
    var onSuggestionSelected: (ReframeSuggestion) -> Void = { _ in }
    var onMoreOptions: () -> Void = {}

    // For backward compatibility
    var reframeSuggestion: String {
        reframeSuggestions.first?.text ?? ""
    }

    var body: some View {
        Group {
            if isExpanded {
                expandedContent
            } else {
                collapsedContent
            }
        }
        .background(backgroundView)
        .clipShape(RoundedRectangle(cornerRadius: isExpanded ? 12 : 6))
        .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 2)
    }

    // MARK: - Collapsed State (Red Squiggle)

    private var collapsedContent: some View {
        HStack(spacing: 4) {
            SquiggleShape()
                .stroke(Color.red.opacity(0.9), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .frame(width: 28, height: 10)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 7)
    }

    // MARK: - Expanded State

    private var expandedContent: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header with squiggle and dismiss
            HStack {
                SquiggleShape()
                    .stroke(Color.red.opacity(0.9), style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    .frame(width: 20, height: 8)

                Spacer()

                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .padding(6)
                        .background(Circle().fill(Color.primary.opacity(0.08)))
                }
                .buttonStyle(.plain)
            }

            // Detected phrase
            Text("\"\(detectedText)\"")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.red.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
                .lineLimit(2)

            // Reframe label
            HStack {
                Text("Click to replace:")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)

                if isLoadingSuggestions {
                    ProgressView()
                        .scaleEffect(0.5)
                        .frame(width: 12, height: 12)
                }
            }

            // Clickable suggestion cards (show up to 3)
            VStack(spacing: 6) {
                ForEach(Array(reframeSuggestions.prefix(3).enumerated()), id: \.offset) { index, suggestion in
                    SuggestionButton(
                        suggestion: suggestion,
                        action: { onSuggestionSelected(suggestion) }
                    )
                }
            }

            // More options button (if there are more suggestions or for full view)
            if reframeSuggestions.count > 3 || !reframeSuggestions.isEmpty {
                Button(action: onMoreOptions) {
                    HStack(spacing: 4) {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 10))
                        Text("More options")
                            .font(.system(size: 11))
                    }
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .frame(width: 280)
    }

    private var backgroundView: some View {
        Group {
            if #available(macOS 14.0, *) {
                RoundedRectangle(cornerRadius: isExpanded ? 12 : 6)
                    .fill(.ultraThinMaterial)
            } else {
                RoundedRectangle(cornerRadius: isExpanded ? 12 : 6)
                    .fill(Color(nsColor: .windowBackgroundColor))
            }
        }
    }
}

// MARK: - Suggestion Button

private struct SuggestionButton: View {
    let suggestion: ReframeSuggestion
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text("\"\(suggestion.text)\"")
                    .font(.system(size: 12))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(3)

                Spacer(minLength: 4)

                if suggestion.isAIGenerated {
                    Image(systemName: "sparkles")
                        .font(.system(size: 10))
                        .foregroundStyle(.purple.opacity(0.7))
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.green.opacity(0.1))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.green.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
    }
}

// MARK: - Squiggle Shape (Red wavy underline like spell-check)

struct SquiggleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()

        let waveHeight: CGFloat = rect.height / 2
        let waveLength: CGFloat = 6
        let startY = rect.midY

        path.move(to: CGPoint(x: rect.minX, y: startY))

        var x = rect.minX
        var isUp = true

        while x < rect.maxX {
            let nextX = min(x + waveLength, rect.maxX)
            let controlY = isUp ? startY - waveHeight : startY + waveHeight
            let controlX = x + waveLength / 2

            path.addQuadCurve(
                to: CGPoint(x: nextX, y: startY),
                control: CGPoint(x: controlX, y: controlY)
            )

            x = nextX
            isUp.toggle()
        }

        return path
    }
}

// MARK: - Previews

#Preview("Collapsed") {
    IndicatorContentView(isExpanded: false)
        .padding()
        .background(.gray.opacity(0.2))
}

#Preview("Expanded") {
    IndicatorContentView(
        detectedText: "I'm so stupid",
        reframeSuggestions: [
            ReframeSuggestion(text: "I made a mistake, and that's part of learning.", isAIGenerated: true),
            ReframeSuggestion(text: "I'm still learning, and that's okay.", isAIGenerated: false),
            ReframeSuggestion(text: "One moment doesn't measure my worth.", isAIGenerated: false)
        ],
        isExpanded: true,
        onSuggestionSelected: { suggestion in print("Selected: \(suggestion.text)") },
        onMoreOptions: { print("More options") }
    )
    .padding()
    .background(.gray.opacity(0.2))
}

#Preview("Loading") {
    IndicatorContentView(
        detectedText: "I'm a failure",
        reframeSuggestions: [
            ReframeSuggestion(text: "I'm facing challenges, and that's part of growth.", isAIGenerated: false)
        ],
        isLoadingSuggestions: true,
        isExpanded: true
    )
    .padding()
    .background(.gray.opacity(0.2))
}
