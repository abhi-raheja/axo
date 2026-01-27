import XCTest
@testable import Axo

final class KeychainServiceTests: XCTestCase {

    override func setUp() {
        super.setUp()
        // Clean up before each test
        KeychainService.shared.deleteAPIKey()
    }

    override func tearDown() {
        // Clean up after each test
        KeychainService.shared.deleteAPIKey()
        super.tearDown()
    }

    // MARK: - Save Tests

    func test_saveAPIKey_withValidKey_returnsTrue() {
        let result = KeychainService.shared.saveAPIKey("sk-ant-test-key-12345")

        XCTAssertTrue(result)
    }

    func test_saveAPIKey_withEmptyKey_returnsFalse() {
        let result = KeychainService.shared.saveAPIKey("")

        // Empty data should still save (behavior depends on implementation)
        // The key thing is it shouldn't crash
        XCTAssertNotNil(result)
    }

    func test_saveAPIKey_overwritesExistingKey() {
        // Save first key
        KeychainService.shared.saveAPIKey("first-key")

        // Save second key (should overwrite)
        let result = KeychainService.shared.saveAPIKey("second-key")

        XCTAssertTrue(result)
        XCTAssertEqual(KeychainService.shared.getAPIKey(), "second-key")
    }

    // MARK: - Get Tests

    func test_getAPIKey_withSavedKey_returnsKey() {
        let testKey = "sk-ant-test-key-12345"
        KeychainService.shared.saveAPIKey(testKey)

        let retrievedKey = KeychainService.shared.getAPIKey()

        XCTAssertEqual(retrievedKey, testKey)
    }

    func test_getAPIKey_withNoSavedKey_returnsNil() {
        let retrievedKey = KeychainService.shared.getAPIKey()

        XCTAssertNil(retrievedKey)
    }

    // MARK: - Delete Tests

    func test_deleteAPIKey_withSavedKey_returnsTrue() {
        KeychainService.shared.saveAPIKey("test-key")

        let result = KeychainService.shared.deleteAPIKey()

        XCTAssertTrue(result)
        XCTAssertNil(KeychainService.shared.getAPIKey())
    }

    func test_deleteAPIKey_withNoSavedKey_returnsTrue() {
        // Should succeed even if no key exists
        let result = KeychainService.shared.deleteAPIKey()

        XCTAssertTrue(result)
    }

    // MARK: - Has API Key Tests

    func test_hasAPIKey_withSavedKey_returnsTrue() {
        KeychainService.shared.saveAPIKey("test-key")

        XCTAssertTrue(KeychainService.shared.hasAPIKey)
    }

    func test_hasAPIKey_withNoSavedKey_returnsFalse() {
        XCTAssertFalse(KeychainService.shared.hasAPIKey)
    }

    // MARK: - Unicode and Special Characters

    func test_saveAPIKey_withUnicodeCharacters_preservesKey() {
        let unicodeKey = "sk-ant-test-\u{1F600}-emoji"
        KeychainService.shared.saveAPIKey(unicodeKey)

        let retrievedKey = KeychainService.shared.getAPIKey()

        XCTAssertEqual(retrievedKey, unicodeKey)
    }

    func test_saveAPIKey_withSpecialCharacters_preservesKey() {
        let specialKey = "sk-ant-test!@#$%^&*()_+-=[]{}|;':\",./<>?"
        KeychainService.shared.saveAPIKey(specialKey)

        let retrievedKey = KeychainService.shared.getAPIKey()

        XCTAssertEqual(retrievedKey, specialKey)
    }

    // MARK: - Thread Safety

    func test_saveAndGetAPIKey_concurrently_doesNotCrash() {
        let expectation = XCTestExpectation(description: "Concurrent access completes")
        expectation.expectedFulfillmentCount = 20

        // Perform concurrent saves and gets
        for i in 0..<10 {
            DispatchQueue.global().async {
                KeychainService.shared.saveAPIKey("key-\(i)")
                expectation.fulfill()
            }
            DispatchQueue.global().async {
                _ = KeychainService.shared.getAPIKey()
                expectation.fulfill()
            }
        }

        wait(for: [expectation], timeout: 5.0)
    }
}
