import Foundation
import Security

/// Service for securely storing and retrieving API keys using macOS Keychain
class KeychainService {
    static let shared = KeychainService()

    private let service = "com.axo.app"
    private let apiKeyAccount = "anthropic-api-key"

    private init() {}

    // MARK: - API Key Operations

    /// Save the Anthropic API key to Keychain
    /// - Parameter apiKey: The API key to store
    /// - Returns: True if saved successfully
    @discardableResult
    func saveAPIKey(_ apiKey: String) -> Bool {
        guard let data = apiKey.data(using: .utf8) else {
            Debug.log("Keychain", "Failed to encode API key")
            return false
        }

        // Delete existing key first
        deleteAPIKey()

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: apiKeyAccount,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]

        let status = SecItemAdd(query as CFDictionary, nil)

        if status == errSecSuccess {
            Debug.log("Keychain", "API key saved successfully")
            return true
        } else {
            Debug.log("Keychain", "Failed to save API key: \(status)")
            return false
        }
    }

    /// Retrieve the Anthropic API key from Keychain
    /// - Returns: The stored API key, or nil if not found
    func getAPIKey() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: apiKeyAccount,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess,
              let data = result as? Data,
              let apiKey = String(data: data, encoding: .utf8) else {
            if status != errSecItemNotFound {
                Debug.log("Keychain", "Failed to retrieve API key: \(status)")
            }
            return nil
        }

        return apiKey
    }

    /// Delete the stored API key from Keychain
    /// - Returns: True if deleted successfully (or didn't exist)
    @discardableResult
    func deleteAPIKey() -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: apiKeyAccount
        ]

        let status = SecItemDelete(query as CFDictionary)

        if status == errSecSuccess || status == errSecItemNotFound {
            Debug.log("Keychain", "API key deleted")
            return true
        } else {
            Debug.log("Keychain", "Failed to delete API key: \(status)")
            return false
        }
    }

    /// Check if an API key is stored
    var hasAPIKey: Bool {
        getAPIKey() != nil
    }
}
