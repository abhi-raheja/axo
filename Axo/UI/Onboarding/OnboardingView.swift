import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentStep: OnboardingStep = .welcome
    @State private var apiKey: String = ""
    @State private var isTestingAPI: Bool = false
    @State private var apiTestResult: APITestResult?

    var onComplete: () -> Void

    enum OnboardingStep: Int, CaseIterable {
        case welcome
        case privacy
        case accessibility
        case apiSetup
        case complete
    }

    enum APITestResult: Equatable {
        case success
        case failure(String)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Progress indicator
            progressIndicator
                .padding(.top, 20)

            // Content area
            Group {
                switch currentStep {
                case .welcome:
                    welcomeStep
                case .privacy:
                    privacyStep
                case .accessibility:
                    accessibilityStep
                case .apiSetup:
                    apiSetupStep
                case .complete:
                    completeStep
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Navigation buttons
            navigationButtons
                .padding(.bottom, 20)
        }
        .frame(width: 500, height: 450)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    // MARK: - Progress Indicator

    private var progressIndicator: some View {
        HStack(spacing: 8) {
            ForEach(OnboardingStep.allCases, id: \.rawValue) { step in
                Circle()
                    .fill(step.rawValue <= currentStep.rawValue ? Color.pink : Color.gray.opacity(0.3))
                    .frame(width: 8, height: 8)
            }
        }
    }

    // MARK: - Welcome Step

    private var welcomeStep: some View {
        VStack(spacing: 24) {
            Image(systemName: "heart.fill")
                .font(.system(size: 80))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.pink, .pink.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            VStack(spacing: 8) {
                Text("Welcome to Axo")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Your gentle companion for kinder self-talk")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }

            Text("Axo gently notices when you're being hard on yourself and offers compassionate alternatives.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .padding(40)
    }

    // MARK: - Privacy Step

    private var privacyStep: some View {
        VStack(spacing: 24) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 60))
                .foregroundStyle(.green)

            VStack(spacing: 8) {
                Text("Your Privacy Matters")
                    .font(.title)
                    .fontWeight(.bold)

                Text("Everything stays on your device")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 16) {
                privacyItem(
                    icon: "laptopcomputer",
                    title: "Local Processing",
                    description: "All detection happens on your Mac. Your text never leaves your device."
                )

                privacyItem(
                    icon: "trash.slash",
                    title: "No Storage",
                    description: "Axo doesn't save or log what you type. Text is analyzed in memory only."
                )

                privacyItem(
                    icon: "network.slash",
                    title: "No Tracking",
                    description: "No analytics, no telemetry. Axo doesn't phone home."
                )
            }
            .padding(.horizontal, 40)
        }
        .padding(40)
    }

    private func privacyItem(icon: String, title: String, description: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.green)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Accessibility Step

    private var accessibilityStep: some View {
        VStack(spacing: 24) {
            Image(systemName: appState.hasAccessibilityPermission ? "checkmark.circle.fill" : "accessibility")
                .font(.system(size: 60))
                .foregroundStyle(appState.hasAccessibilityPermission ? .green : .orange)

            VStack(spacing: 8) {
                Text("Accessibility Permission")
                    .font(.title)
                    .fontWeight(.bold)

                Text(appState.hasAccessibilityPermission ?
                     "Permission granted" :
                     "Required to detect typing")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }

            if appState.hasAccessibilityPermission {
                VStack(spacing: 12) {
                    Label("Axo can now detect self-critical language", systemImage: "checkmark")
                        .foregroundStyle(.green)

                    Text("You can manage this permission anytime in System Settings.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            } else {
                VStack(spacing: 16) {
                    Text("Axo needs accessibility access to read your keystrokes and offer support when you're being hard on yourself.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)

                    Button("Grant Permission") {
                        PermissionManager.shared.requestAccessibilityPermission { granted in
                            Task { @MainActor in
                                appState.hasAccessibilityPermission = granted
                            }
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.pink)

                    Text("A system dialog will appear. Click 'Open System Settings', then toggle Axo on.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
        }
        .padding(40)
    }

    // MARK: - API Setup Step

    private var apiSetupStep: some View {
        VStack(spacing: 24) {
            Image(systemName: "sparkles")
                .font(.system(size: 60))
                .foregroundStyle(.purple)

            VStack(spacing: 8) {
                Text("AI-Powered Suggestions")
                    .font(.title)
                    .fontWeight(.bold)

                Text("Optional: Personalized reframes")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 16) {
                Text("Add an Anthropic API key to get personalized reframe suggestions tailored to your specific thoughts.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                VStack(alignment: .leading, spacing: 8) {
                    Text("API Key")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    SecureField("sk-ant-...", text: $apiKey)
                        .textFieldStyle(.roundedBorder)

                    if let result = apiTestResult {
                        switch result {
                        case .success:
                            Label("API key is valid!", systemImage: "checkmark.circle.fill")
                                .font(.caption)
                                .foregroundStyle(.green)
                        case .failure(let message):
                            Label(message, systemImage: "exclamationmark.triangle.fill")
                                .font(.caption)
                                .foregroundStyle(.red)
                        }
                    }
                }

                HStack(spacing: 12) {
                    Button("Save & Test") {
                        testAPIKey()
                    }
                    .disabled(apiKey.isEmpty || isTestingAPI)

                    if isTestingAPI {
                        ProgressView()
                            .scaleEffect(0.7)
                    }
                }

                Link("Get an API key from Anthropic",
                     destination: URL(string: "https://console.anthropic.com/settings/keys")!)
                    .font(.caption)

                Text("You can skip this and add an API key later in Settings.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 40)
        }
        .padding(40)
    }

    private func testAPIKey() {
        guard !apiKey.isEmpty else { return }

        isTestingAPI = true
        apiTestResult = nil

        // Save the key first
        KeychainService.shared.saveAPIKey(apiKey)

        Task {
            do {
                _ = try await ClaudeAPIService.shared.generateReframe(
                    for: "test",
                    category: "test"
                )
                await MainActor.run {
                    isTestingAPI = false
                    apiTestResult = .success
                }
            } catch {
                await MainActor.run {
                    isTestingAPI = false
                    apiTestResult = .failure(error.localizedDescription)
                    // Remove invalid key
                    KeychainService.shared.deleteAPIKey()
                }
            }
        }
    }

    // MARK: - Complete Step

    private var completeStep: some View {
        VStack(spacing: 24) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(.green)

            VStack(spacing: 8) {
                Text("You're All Set!")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Axo is ready to support you")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 12) {
                featureItem(
                    icon: "eye",
                    text: "Look for the red squiggle when Axo notices harsh self-talk"
                )
                featureItem(
                    icon: "arrow.triangle.2.circlepath",
                    text: "Click 'Reframe this' to see gentler alternatives"
                )
                featureItem(
                    icon: "menubar.rectangle",
                    text: "Access settings anytime from the menu bar icon"
                )
            }
            .padding(.horizontal, 40)
        }
        .padding(40)
    }

    private func featureItem(icon: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.pink)
                .frame(width: 24)

            Text(text)
                .font(.body)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Navigation

    private var navigationButtons: some View {
        HStack {
            if currentStep != .welcome {
                Button("Back") {
                    withAnimation {
                        currentStep = OnboardingStep(rawValue: currentStep.rawValue - 1) ?? .welcome
                    }
                }
            }

            Spacer()

            if currentStep == .complete {
                Button("Get Started") {
                    completeOnboarding()
                }
                .buttonStyle(.borderedProminent)
                .tint(.pink)
            } else if currentStep == .apiSetup {
                Button("Skip") {
                    withAnimation {
                        currentStep = .complete
                    }
                }

                if apiTestResult == .success {
                    Button("Continue") {
                        withAnimation {
                            currentStep = .complete
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.pink)
                }
            } else if currentStep == .accessibility && !appState.hasAccessibilityPermission {
                // Can't proceed without accessibility permission
                Button("Continue") {
                    withAnimation {
                        currentStep = OnboardingStep(rawValue: currentStep.rawValue + 1) ?? .complete
                    }
                }
                .disabled(true)
            } else {
                Button("Continue") {
                    withAnimation {
                        currentStep = OnboardingStep(rawValue: currentStep.rawValue + 1) ?? .complete
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.pink)
            }
        }
        .padding(.horizontal, 40)
    }

    private func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        onComplete()
    }
}

// MARK: - Onboarding Manager

class OnboardingManager {
    static let shared = OnboardingManager()

    private init() {}

    var hasCompletedOnboarding: Bool {
        UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    }

    func resetOnboarding() {
        UserDefaults.standard.removeObject(forKey: "hasCompletedOnboarding")
    }
}

#Preview {
    OnboardingView(onComplete: {})
        .environmentObject(AppState.shared)
}
