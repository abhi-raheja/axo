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
    }

    func loadReframeSuggestions() {
        guard let detection = currentDetection else { return }

        // Get reframes from local library - instant, no network
        let suggestions = ReframeLibrary.shared.getReframes(for: detection.reframeKey)
        if !suggestions.isEmpty {
            reframeSuggestions = suggestions
        } else {
            // Fallback to category-based reframes
            reframeSuggestions = ReframeLibrary.shared.getReframes(for: detection.category)
        }
    }
}

extension Notification.Name {
    static let startMonitoring = Notification.Name("startMonitoring")
    static let stopMonitoring = Notification.Name("stopMonitoring")
    static let showIndicator = Notification.Name("showIndicator")
    static let dismissIndicator = Notification.Name("dismissIndicator")
}
