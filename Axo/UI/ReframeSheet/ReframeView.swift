import SwiftUI

struct ReframeView: View {
    @EnvironmentObject var appState: AppState
    @State private var userReframe: String = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            headerSection

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    originalPhraseSection

                    suggestionsSection

                    userInputSection
                }
                .padding(20)
            }

            Divider()

            footerSection
        }
        .frame(width: 400, height: 480)
        .background(Color(nsColor: .windowBackgroundColor))
        .onAppear {
            appState.loadReframeSuggestions()
        }
    }

    private var headerSection: some View {
        HStack {
            Image(systemName: "heart.fill")
                .foregroundStyle(.pink)

            Text("Reframe Your Thought")
                .font(.headline)

            Spacer()

            Button(action: { dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding()
    }

    private var originalPhraseSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("You wrote:")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let detection = appState.currentDetection {
                Text("\"\(detection.text)\"")
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundStyle(.pink)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.pink.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                HStack {
                    Label(detection.category.rawValue, systemImage: "tag.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Spacer()

                    Text(detection.category.reframePrompt)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .italic()
                }
            }
        }
    }

    private var suggestionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Click a suggestion to replace your text:")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            ForEach(appState.reframeSuggestions) { suggestion in
                SuggestionCard(text: suggestion.text) {
                    applyReframe(suggestion.text)
                }
            }
        }
    }

    private func applyReframe(_ reframedText: String) {
        // Close the window first so it doesn't interfere
        closeWindow()

        // Small delay to let the window close, then apply replacement
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            // Use the captured context to replace the text
            TextContext.shared.applyReplacement(with: reframedText)

            // Clean up
            Task { @MainActor in
                appState.clearDetection()
            }
        }
    }

    private var userInputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Or write your own:")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            TextField("How could you say that more gently?", text: $userReframe, axis: .vertical)
                .textFieldStyle(.plain)
                .padding(12)
                .background(Color(nsColor: .controlBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .lineLimit(3...6)
        }
    }

    private var footerSection: some View {
        HStack {
            Button("Cancel") {
                closeWindow()
            }
            .keyboardShortcut(.cancelAction)

            Spacer()

            Button("Use This") {
                if !userReframe.isEmpty {
                    applyReframe(userReframe)
                }
            }
            .keyboardShortcut(.defaultAction)
            .buttonStyle(.borderedProminent)
            .tint(.pink)
            .disabled(userReframe.isEmpty)
        }
        .padding()
    }

    private func closeWindow() {
        NSApp.keyWindow?.close()
    }
}

#Preview {
    ReframeView()
        .environmentObject(AppState.shared)
}
