import SwiftUI
import ServiceManagement

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var apiKey: String = ""
    @State private var isTestingConnection: Bool = false
    @State private var connectionTestResult: ConnectionTestResult?
    @State private var launchAtLogin: Bool = false
    @State private var launchAtLoginError: String?

    enum ConnectionTestResult {
        case success
        case failure(String)
    }

    var body: some View {
        TabView {
            generalTab
                .tabItem {
                    Label("General", systemImage: "gear")
                }

            apiTab
                .tabItem {
                    Label("API", systemImage: "key.fill")
                }

            aboutTab
                .tabItem {
                    Label("About", systemImage: "info.circle")
                }
        }
        .frame(width: 400, height: 340)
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

            Section {
                LabeledContent("Launch at Login") {
                    Toggle("", isOn: Binding(
                        get: { launchAtLogin },
                        set: { newValue in
                            launchAtLogin = newValue
                            setLaunchAtLogin(enabled: newValue)
                        }
                    ))
                    .toggleStyle(.switch)
                }

                if let error = launchAtLoginError {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            } header: {
                Text("Startup")
            }
        }
        .formStyle(.grouped)
        .padding()
        .onAppear {
            updateLaunchAtLoginStatus()
        }
    }

    private func updateLaunchAtLoginStatus() {
        if #available(macOS 13.0, *) {
            launchAtLogin = SMAppService.mainApp.status == .enabled
        }
    }

    private func setLaunchAtLogin(enabled: Bool) {
        if #available(macOS 13.0, *) {
            do {
                if enabled {
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
                launchAtLoginError = nil
            } catch {
                launchAtLoginError = "Failed to \(enabled ? "enable" : "disable") launch at login: \(error.localizedDescription)"
                // Revert the toggle to match actual state
                launchAtLogin = SMAppService.mainApp.status == .enabled
            }
        }
    }

    private var apiTab: some View {
        Form {
            Section {
                // API Key status
                LabeledContent("Status") {
                    if KeychainService.shared.hasAPIKey {
                        Label("Configured", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    } else {
                        Label("Not Configured", systemImage: "xmark.circle.fill")
                            .foregroundStyle(.orange)
                    }
                }

                // API Key input
                LabeledContent("API Key") {
                    SecureField("sk-ant-...", text: $apiKey)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 200)
                }

                // Action buttons
                HStack(spacing: 12) {
                    Button("Save") {
                        saveAPIKey()
                    }
                    .disabled(apiKey.isEmpty)

                    Button("Test Connection") {
                        testConnection()
                    }
                    .disabled(apiKey.isEmpty && !KeychainService.shared.hasAPIKey)

                    if KeychainService.shared.hasAPIKey {
                        Button("Clear", role: .destructive) {
                            clearAPIKey()
                        }
                    }
                }

                // Test result feedback
                if isTestingConnection {
                    HStack {
                        ProgressView()
                            .scaleEffect(0.7)
                        Text("Testing connection...")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } else if let result = connectionTestResult {
                    switch result {
                    case .success:
                        Label("Connection successful!", systemImage: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.green)
                    case .failure(let message):
                        Label(message, systemImage: "exclamationmark.triangle.fill")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
            } header: {
                Text("Anthropic API")
            }

            Section {
                Text("Adding an API key enables AI-generated reframe suggestions tailored to your specific thoughts. Without an API key, Axo uses locally-stored suggestions.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Link("Get an API key from Anthropic",
                     destination: URL(string: "https://console.anthropic.com/settings/keys")!)
                    .font(.caption)
            } header: {
                Text("About API Keys")
            }

            Section {
                Text("Your API key is stored securely in the macOS Keychain. It is only sent to Anthropic when you request AI-generated reframes.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } header: {
                Text("Security")
            }
        }
        .formStyle(.grouped)
        .padding()
        .onAppear {
            // Load existing key for display (masked)
            if KeychainService.shared.hasAPIKey {
                apiKey = "" // Don't show existing key, just indicate it exists
            }
        }
    }

    private func saveAPIKey() {
        guard !apiKey.isEmpty else { return }
        if KeychainService.shared.saveAPIKey(apiKey) {
            connectionTestResult = .success
            apiKey = "" // Clear the field after saving
        } else {
            connectionTestResult = .failure("Failed to save API key")
        }
    }

    private func testConnection() {
        isTestingConnection = true
        connectionTestResult = nil

        // Use existing key if field is empty but key is saved
        let keyToTest = apiKey.isEmpty ? KeychainService.shared.getAPIKey() : apiKey

        guard let key = keyToTest, !key.isEmpty else {
            isTestingConnection = false
            connectionTestResult = .failure("No API key provided")
            return
        }

        // Temporarily save the key if it's new (for the test)
        let wasEmpty = !KeychainService.shared.hasAPIKey
        if !apiKey.isEmpty {
            KeychainService.shared.saveAPIKey(apiKey)
        }

        Task {
            do {
                // Make a minimal API call to test the key
                _ = try await ClaudeAPIService.shared.generateReframe(
                    for: "test",
                    category: "test"
                )
                await MainActor.run {
                    isTestingConnection = false
                    connectionTestResult = .success
                    apiKey = "" // Clear after successful test
                }
            } catch {
                await MainActor.run {
                    isTestingConnection = false
                    connectionTestResult = .failure(error.localizedDescription)
                    // Remove the key if it was just added and failed
                    if wasEmpty {
                        KeychainService.shared.deleteAPIKey()
                    }
                }
            }
        }
    }

    private func clearAPIKey() {
        KeychainService.shared.deleteAPIKey()
        apiKey = ""
        connectionTestResult = nil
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
