import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        TabView {
            generalTab
                .tabItem {
                    Label("General", systemImage: "gear")
                }

            aboutTab
                .tabItem {
                    Label("About", systemImage: "info.circle")
                }
        }
        .frame(width: 400, height: 280)
    }

    private var generalTab: some View {
        Form {
            Section {
                LabeledContent("Accessibility") {
                    HStack {
                        if appState.hasAccessibilityPermission {
                            Label("Granted", systemImage: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                        } else {
                            Label("Not Granted", systemImage: "xmark.circle.fill")
                                .foregroundStyle(.red)

                            Button("Open Settings") {
                                PermissionManager.shared.openAccessibilitySettings()
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                        }
                    }
                }

                LabeledContent("Monitoring") {
                    Toggle("", isOn: Binding(
                        get: { appState.isMonitoring },
                        set: { _ in appState.toggleMonitoring() }
                    ))
                    .toggleStyle(.switch)
                    .disabled(!appState.hasAccessibilityPermission)
                }
            } header: {
                Text("Status")
            }

            Section {
                Text("Axo monitors your typing to detect self-critical language patterns. All detection and reframe suggestions happen locally on your device. No text is stored or sent anywhere.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } header: {
                Text("Privacy")
            }
        }
        .formStyle(.grouped)
        .padding()
    }

    private var aboutTab: some View {
        VStack(spacing: 20) {
            Image(systemName: "heart.fill")
                .font(.system(size: 60))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.pink, .pink.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            VStack(spacing: 4) {
                Text("Axo")
                    .font(.title)
                    .fontWeight(.bold)

                Text("Your gentle companion")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Text("Version 1.0.0")
                .font(.caption)
                .foregroundStyle(.secondary)

            Spacer()

            Text("Made with care for your wellbeing")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppState.shared)
}
