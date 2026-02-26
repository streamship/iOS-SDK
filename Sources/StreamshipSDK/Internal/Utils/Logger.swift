import Foundation

enum Logger {
    static func debug(_ message: @autoclosure () -> String, isEnabled: Bool) {
        guard isEnabled else { return }
        print("[StreamshipSDK] \(message())")
    }
}
