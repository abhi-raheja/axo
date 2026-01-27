import Foundation

/// Service for generating compassionate reframe suggestions using the Claude API
class ClaudeAPIService {
    static let shared = ClaudeAPIService()

    private let baseURL = "https://api.anthropic.com/v1/messages"
    private let model = "claude-3-haiku-20240307"  // Fast and cost-effective for this use case
    private let timeout: TimeInterval = 10.0  // 10 second timeout
    private let maxRetries = 3
    private let baseRetryDelay: TimeInterval = 1.0  // Exponential backoff starts at 1s

    private init() {}

    /// Error types for API operations
    enum APIError: LocalizedError {
        case noAPIKey
        case invalidAPIKeyFormat
        case invalidURL
        case networkError(Error)
        case timeout
        case invalidResponse
        case emptyResponse
        case apiError(String)
        case rateLimited
        case decodingError(Error)

        var errorDescription: String? {
            switch self {
            case .noAPIKey:
                return "No API key configured. Please add your Anthropic API key in Settings."
            case .invalidAPIKeyFormat:
                return "Invalid API key format. Anthropic API keys should start with 'sk-ant-'."
            case .invalidURL:
                return "Invalid API URL configuration."
            case .networkError(let error):
                return "Network error: \(error.localizedDescription)"
            case .timeout:
                return "Request timed out. Please try again."
            case .invalidResponse:
                return "Received invalid response from API."
            case .emptyResponse:
                return "API returned an empty response."
            case .apiError(let message):
                return "API error: \(message)"
            case .rateLimited:
                return "Rate limited. Please wait a moment before trying again."
            case .decodingError(let error):
                return "Failed to parse response: \(error.localizedDescription)"
            }
        }

        /// Whether this error is worth retrying
        var isRetryable: Bool {
            switch self {
            case .networkError, .timeout, .invalidResponse:
                return true
            case .rateLimited:
                return false  // Don't retry rate limits, let user try later
            default:
                return false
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

        // Validate API key format
        guard apiKey.hasPrefix("sk-ant-") else {
            throw APIError.invalidAPIKeyFormat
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

        // Build request
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.timeoutInterval = timeout
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        Debug.log("API", "Sending reframe request for: \(detectedText)")

        // Retry logic with exponential backoff
        var lastError: Error = APIError.invalidResponse
        for attempt in 0..<maxRetries {
            do {
                let result = try await performRequest(request)
                return result
            } catch let error as APIError {
                lastError = error
                if !error.isRetryable || attempt == maxRetries - 1 {
                    throw error
                }
                // Exponential backoff: 1s, 2s, 4s
                let delay = baseRetryDelay * pow(2.0, Double(attempt))
                Debug.log("API", "Attempt \(attempt + 1) failed, retrying in \(delay)s: \(error.localizedDescription ?? "unknown")")
                try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            } catch {
                lastError = error
                // Check if it's a timeout
                if (error as NSError).code == NSURLErrorTimedOut {
                    lastError = APIError.timeout
                    if attempt < maxRetries - 1 {
                        let delay = baseRetryDelay * pow(2.0, Double(attempt))
                        Debug.log("API", "Request timed out, retrying in \(delay)s")
                        try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                        continue
                    }
                }
                throw APIError.networkError(error)
            }
        }
        throw lastError
    }

    /// Perform the actual API request
    private func performRequest(_ request: URLRequest) async throws -> String {
        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        // Handle rate limiting specifically
        if httpResponse.statusCode == 429 {
            throw APIError.rateLimited
        }

        if httpResponse.statusCode != 200 {
            if let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
                throw APIError.apiError(errorResponse.error.message)
            }
            throw APIError.apiError("HTTP \(httpResponse.statusCode)")
        }

        let claudeResponse: ClaudeResponse
        do {
            claudeResponse = try JSONDecoder().decode(ClaudeResponse.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }

        guard let text = claudeResponse.content.first?.text else {
            throw APIError.emptyResponse
        }

        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedText.isEmpty {
            throw APIError.emptyResponse
        }

        Debug.log("API", "Received reframe: \(trimmedText)")
        return trimmedText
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
