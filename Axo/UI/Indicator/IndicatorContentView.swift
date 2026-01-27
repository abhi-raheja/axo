import SwiftUI

struct IndicatorContentView: View {
    var detectedText: String = ""
    var reframeSuggestion: String = ""
    var isExpanded: Bool = false
    var onDismiss: () -> Void = {}
    var onHelpRequested: () -> Void = {}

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
            Text("Try thinking:")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)

            // Reframe suggestion box
            Text("\"\(reframeSuggestion)\"")
                .font(.system(size: 12))
                .foregroundStyle(.primary)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.green.opacity(0.1))
                )
                .fixedSize(horizontal: false, vertical: true)

            // Help me button
            Button(action: onHelpRequested) {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 11, weight: .medium))
                    Text("Reframe this")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.pink)
                )
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .frame(width: 260)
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
        reframeSuggestion: "I made a mistake, and that's part of learning.",
        isExpanded: true,
        onHelpRequested: { print("Help requested") }
    )
    .padding()
    .background(.gray.opacity(0.2))
}
