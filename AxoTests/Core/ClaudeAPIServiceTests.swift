import XCTest
@testable import Axo

final class ClaudeAPIServiceTests: XCTestCase {

    // MARK: - API Error Tests

    func test_apiError_noAPIKey_hasCorrectDescription() {
        let error = ClaudeAPIService.APIError.noAPIKey

        XCTAssertNotNil(error.errorDescription)
        XCTAssertTrue(error.errorDescription!.contains("API key"))
    }

    func test_apiError_invalidAPIKeyFormat_hasCorrectDescription() {
        let error = ClaudeAPIService.APIError.invalidAPIKeyFormat

        XCTAssertNotNil(error.errorDescription)
        XCTAssertTrue(error.errorDescription!.contains("sk-ant-"))
    }

    func test_apiError_timeout_hasCorrectDescription() {
        let error = ClaudeAPIService.APIError.timeout

        XCTAssertNotNil(error.errorDescription)
        XCTAssertTrue(error.errorDescription!.contains("timed out"))
    }

    func test_apiError_rateLimited_hasCorrectDescription() {
        let error = ClaudeAPIService.APIError.rateLimited

        XCTAssertNotNil(error.errorDescription)
        XCTAssertTrue(error.errorDescription!.contains("Rate limited"))
    }

    func test_apiError_emptyResponse_hasCorrectDescription() {
        let error = ClaudeAPIService.APIError.emptyResponse

        XCTAssertNotNil(error.errorDescription)
        XCTAssertTrue(error.errorDescription!.contains("empty"))
    }

    // MARK: - Retry Logic Tests

    func test_apiError_networkError_isRetryable() {
        let error = ClaudeAPIService.APIError.networkError(NSError(domain: "", code: 0))

        XCTAssertTrue(error.isRetryable)
    }

    func test_apiError_timeout_isRetryable() {
        let error = ClaudeAPIService.APIError.timeout

        XCTAssertTrue(error.isRetryable)
    }

    func test_apiError_rateLimited_isNotRetryable() {
        let error = ClaudeAPIService.APIError.rateLimited

        XCTAssertFalse(error.isRetryable)
    }

    func test_apiError_noAPIKey_isNotRetryable() {
        let error = ClaudeAPIService.APIError.noAPIKey

        XCTAssertFalse(error.isRetryable)
    }

    func test_apiError_invalidAPIKeyFormat_isNotRetryable() {
        let error = ClaudeAPIService.APIError.invalidAPIKeyFormat

        XCTAssertFalse(error.isRetryable)
    }

    // MARK: - Configuration Tests

    func test_isConfigured_withoutAPIKey_returnsFalse() {
        // Clear any existing key
        KeychainService.shared.deleteAPIKey()

        XCTAssertFalse(ClaudeAPIService.shared.isConfigured)
    }

    func test_isConfigured_withAPIKey_returnsTrue() {
        // Save a test key
        KeychainService.shared.saveAPIKey("sk-ant-test-key-12345")

        XCTAssertTrue(ClaudeAPIService.shared.isConfigured)

        // Clean up
        KeychainService.shared.deleteAPIKey()
    }

    // MARK: - API Key Validation Tests

    func test_generateReframe_withInvalidKeyFormat_throwsError() async {
        // Save a key with invalid format
        KeychainService.shared.saveAPIKey("invalid-key-format")

        do {
            _ = try await ClaudeAPIService.shared.generateReframe(for: "test", category: "test")
            XCTFail("Should have thrown invalidAPIKeyFormat error")
        } catch let error as ClaudeAPIService.APIError {
            XCTAssertEqual(error, ClaudeAPIService.APIError.invalidAPIKeyFormat)
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }

        // Clean up
        KeychainService.shared.deleteAPIKey()
    }

    func test_generateReframe_withNoAPIKey_throwsError() async {
        // Ensure no key is saved
        KeychainService.shared.deleteAPIKey()

        do {
            _ = try await ClaudeAPIService.shared.generateReframe(for: "test", category: "test")
            XCTFail("Should have thrown noAPIKey error")
        } catch let error as ClaudeAPIService.APIError {
            XCTAssertEqual(error, ClaudeAPIService.APIError.noAPIKey)
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }
}

// Extension to make APIError equatable for testing
extension ClaudeAPIService.APIError: Equatable {
    public static func == (lhs: ClaudeAPIService.APIError, rhs: ClaudeAPIService.APIError) -> Bool {
        switch (lhs, rhs) {
        case (.noAPIKey, .noAPIKey),
             (.invalidAPIKeyFormat, .invalidAPIKeyFormat),
             (.invalidURL, .invalidURL),
             (.timeout, .timeout),
             (.invalidResponse, .invalidResponse),
             (.emptyResponse, .emptyResponse),
             (.rateLimited, .rateLimited):
            return true
        case (.networkError, .networkError),
             (.apiError, .apiError),
             (.decodingError, .decodingError):
            return true  // Simplified - just check error type, not contents
        default:
            return false
        }
    }
}
