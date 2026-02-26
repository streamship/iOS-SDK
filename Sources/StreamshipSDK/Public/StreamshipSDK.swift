import Foundation

public enum Streamship {
    public static let version = "2.0.0"

    private static let lock = NSLock()
    private static var runtime: StreamshipRuntime?

    public static func configure(_ config: StreamshipConfig) {
        lock.lock()
        defer { lock.unlock() }
        runtime = StreamshipRuntime(config: config)
    }

    public static func identify() async throws {
        let runtime = try currentRuntime()
        try await runtime.identify()
    }

    public static func refreshViewerToken(force: Bool = false) async throws {
        let runtime = try currentRuntime()
        _ = try await runtime.refreshViewerToken(force: force)
    }

    static func runtimeOrThrow() throws -> StreamshipRuntime {
        try currentRuntime()
    }

    private static func currentRuntime() throws -> StreamshipRuntime {
        lock.lock()
        defer { lock.unlock() }
        guard let runtime else {
            throw StreamshipError.invalidConfig("Streamship.configure(_:) must be called before using the SDK.")
        }
        return runtime
    }
}
