import Foundation

/// Service for generating compassionate reframe suggestions using the Claude API
class ClaudeAPIService {
    static let shared = ClaudeAPIService()

    private let baseURL = "https://api.anthropic.com/v1/messages"
    private let model = "claude-3-haiku-20240307"  // Fast and cost-effective for this use case

    private init() {}

    /// Error types for API operations
    enum APIError: LocalizedError {
        case noAPIKey
        case invalidURL
        case networkError(Error)
        case invalidResponse
        case apiError(String)
        case decodingError(Error)

        var errorDescription: String? {
            switch self {
            case .noAPIKey:
                return "No API key configured. Please add your Anthropic API key in Settings."
            case .invalidURL:
                return "Invalid API URL configuration."
            case .networkError(let error):
                return "Network error: \(error.localizedDescription)"
            case .invalidResponse:
                return "Received invalid response from API."
            case .apiError(let message):
                return "API error: \(message)"
            case .decodingError(let error):
                return "Failed to parse response: \(error.localizedDescription)"
            }
        }
    }

    /// Response structure for Claude API
    private struct ClaudeResponse: Codable {
        struct Content: Codable {
            let type: String
            let text: String
        }
        let content: [Content]
    }

    /// Error response structure
    private struct ErrorResponse: Codable {
        struct Error: Codable {
            let message: String
        }
        let error: Error
    }

    /// Generate a compassionate reframe suggestion for detected self-critical text
    /// - Parameters:
    ///   - detectedText: The self-critical phrase that was detected
    ///   - category: The category of self-critical pattern (e.g., "self_labeling", "catastrophizing")
    /// - Returns: A compassionate reframe suggestion
    func generateReframe(
        for detectedText: String,
        category: String
    ) async throws -> String {
        guard let apiKey = KeychainService.shared.getAPIKey() else {
            throw APIError.noAPIKey
        }

        guard let url = URL(string: baseURL) else {
            throw APIError.invalidURL
        }

        let systemPrompt = """
        You are a compassionate inner voice helping someone reframe self-critical thoughts. \
        Your role is to gently offer a kinder perspective without dismissing their feelings.

        Guidelines:
        - Be warm and understanding, not preachy
        - Acknowledge the feeling behind the thought
        - Offer a gentler alternative perspective
        - Keep responses brief (1-2 sentences)
        - Don't use phrases like "It's okay" or "Don't worry"
        - Speak directly as if you're their supportive inner voice
        """

        let userPrompt = """
        Someone just typed: "\(detectedText)"

        This appears to be \(formatCategory(category)) thinking.

        Offer a brief, compassionate reframe that acknowledges their feeling while suggesting a kinder perspective.
        """

        let requestBody: [String: Any] = [
            "model": model,
            "max_tokens": 150,
            "system": systemPrompt,
            "messages": [
                ["role": "user", "content": userPrompt]
            ]
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        Debug.log("API", "Sending reframe request for: \(detectedText)")

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        if httpResponse.statusCode != 200 {
            if let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
                throw APIError.apiError(errorResponse.error.message)
            }
            throw APIError.apiError("HTTP \(httpResponse.statusCode)")
        }

        let claudeResponse = try JSONDecoder().decode(ClaudeResponse.self, from: data)

        guard let text = claudeResponse.content.first?.text else {
            throw APIError.invalidResponse
        }

        Debug.log("API", "Received reframe: \(text)")
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Format category name for human-readable prompt
    private func formatCategory(_ category: String) -> String {
        let formatted = category
            .replacingOccurrences(of: "_", with: " ")
            .lowercased()

        // Add article
        let vowels: Set<Character> = ["a", "e", "i", "o", "u"]
        if let first = formatted.first, vowels.contains(first) {
            return "an \(formatted)"
        }
        return "a \(formatted)"
    }

    /// Check if API is configured and ready to use
    var isConfigured: Bool {
        KeychainService.shared.hasAPIKey
    }
}
