import SwiftUI

struct ReframeView: View {
    @EnvironmentObject var appState: AppState
    @State private var userReframe: String = ""
    @State private var showSuccessToast: Bool = false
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
        .overlay(alignment: .bottom) {
            // Success toast
            if showSuccessToast {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                    Text("Text replaced!")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(Color(nsColor: .windowBackgroundColor))
                        .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 2)
                )
                .padding(.bottom, 80)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: showSuccessToast)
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
            HStack {
                Text("Click a suggestion to replace your text:")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if appState.isLoadingReframes {
                    Spacer()
                    HStack(spacing: 6) {
                        ProgressView()
                            .scaleEffect(0.6)
                        Text("Getting AI suggestion...")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            // Error banner if there's an error
            if let error = appState.lastError {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button(action: { appState.lastError = nil }) {
                        Image(systemName: "xmark")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.orange.opacity(0.1))
                )
            }

            ForEach(appState.reframeSuggestions) { suggestion in
                SuggestionCard(
                    text: suggestion.text,
                    isAIGenerated: suggestion.isAIGenerated,
                    isDisabled: appState.isLoadingReframes
                ) {
                    applyReframe(suggestion.text)
                }
            }
        }
    }

    private func applyReframe(_ reframedText: String) {
        // Show success toast briefly before closing
        showSuccessToast = true

        // Close the window after a brief delay to show success
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            closeWindow()

            // Small delay to let the window close, then apply replacement
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                // Use the captured context to replace the text
                let success = TextContext.shared.applyReplacement(with: reframedText)

                // Clean up and set any error
                Task { @MainActor in
                    if !success {
                        appState.lastError = "Couldn't replace text. Try copying the suggestion manually."
                    }
                    appState.clearDetection()
                }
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
