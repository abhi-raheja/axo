import Foundation
import Combine

@MainActor
class AppState: ObservableObject {
    static let shared = AppState()

    @Published var isMonitoring: Bool = false
    @Published var hasAccessibilityPermission: Bool = false
    @Published var hasRecentDetection: Bool = false
    @Published var currentDetection: DetectedPhrase?
    @Published var showingReframeSheet: Bool = false
    @Published var reframeSuggestions: [ReframeSuggestion] = []
    @Published var isIndicatorVisible: Bool = false
    @Published var isLoadingReframes: Bool = false
    @Published var lastError: String?

    private var cancellables = Set<AnyCancellable>()

    private init() {
        checkAccessibilityStatus()
    }

    func checkAccessibilityStatus() {
        hasAccessibilityPermission = PermissionManager.shared.hasAccessibilityPermission
    }

    func toggleMonitoring() {
        if isMonitoring {
            NotificationCenter.default.post(name: .stopMonitoring, object: nil)
            isMonitoring = false
        } else if hasAccessibilityPermission {
            NotificationCenter.default.post(name: .startMonitoring, object: nil)
            isMonitoring = true
        }
    }

    func clearDetection() {
        hasRecentDetection = false
        currentDetection = nil
        reframeSuggestions = []
        isIndicatorVisible = false
        isLoadingReframes = false
        lastError = nil
    }

    func loadReframeSuggestions() {
        guard let detection = currentDetection else { return }

        // Get reframes from local library first - instant, no network
        let localSuggestions = ReframeLibrary.shared.getReframes(for: detection.reframeKey)
        if !localSuggestions.isEmpty {
            reframeSuggestions = localSuggestions
        } else {
            // Fallback to category-based reframes
            reframeSuggestions = ReframeLibrary.shared.getReframes(for: detection.category)
        }

        // If API is configured, also fetch an AI-generated suggestion
        if ClaudeAPIService.shared.isConfigured {
            loadAISuggestion(for: detection)
        }
    }

    private func loadAISuggestion(for detection: DetectedPhrase) {
        isLoadingReframes = true
        lastError = nil

        Task {
            do {
                let aiReframe = try await ClaudeAPIService.shared.generateReframe(
                    for: detection.text,
                    category: detection.category.rawValue
                )

                // Insert AI suggestion at the beginning of the list
                let aiSuggestion = ReframeSuggestion(text: aiReframe, isAIGenerated: true)

                // Avoid duplicates - check if similar suggestion already exists
                let isDuplicate = reframeSuggestions.contains { existing in
                    existing.text.lowercased() == aiReframe.lowercased()
                }

                if !isDuplicate {
                    reframeSuggestions.insert(aiSuggestion, at: 0)
                }

                isLoadingReframes = false
            } catch {
                Debug.log("API", "Failed to get AI reframe: \(error.localizedDescription)")
                // Don't show error to user - local suggestions are still available
                isLoadingReframes = false
                // Only set lastError for actual failures, not "no API key" which is expected
                if case ClaudeAPIService.APIError.noAPIKey = error {
                    // Expected - user hasn't configured API
                } else {
                    lastError = error.localizedDescription
                }
            }
        }
    }
}

extension Notification.Name {
    static let startMonitoring = Notification.Name("startMonitoring")
    static let stopMonitoring = Notification.Name("stopMonitoring")
    static let showIndicator = Notification.Name("showIndicator")
    static let dismissIndicator = Notification.Name("dismissIndicator")
}
