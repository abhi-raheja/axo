import Foundation

/// Debug logging utility - only logs in DEBUG builds
enum Debug {
    /// Log a message only in debug builds
    static func log(_ message: @autoclosure () -> String) {
        #if DEBUG
        print("[Axo] \(message())")
        #endif
    }

    /// Log a message with a specific category
    static func log(_ category: String, _ message: @autoclosure () -> String) {
        #if DEBUG
        print("[Axo:\(category)] \(message())")
        #endif
    }
}
