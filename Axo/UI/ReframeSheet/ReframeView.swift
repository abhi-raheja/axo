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
            Text("Try saying it this way:")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            ForEach(appState.reframeSuggestions) { suggestion in
                SuggestionCard(text: suggestion.text) {
                    userReframe = suggestion.text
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
                dismiss()
            }
            .keyboardShortcut(.cancelAction)

            Spacer()

            Button("Done") {
                appState.clearDetection()
                dismiss()
            }
            .keyboardShortcut(.defaultAction)
            .buttonStyle(.borderedProminent)
            .tint(.pink)
        }
        .padding()
    }
}

#Preview {
    ReframeView()
        .environmentObject(AppState.shared)
}
