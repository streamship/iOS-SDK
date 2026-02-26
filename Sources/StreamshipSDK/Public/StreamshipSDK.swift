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

    public static func vote(requestId: String) async throws {
        let runtime = try currentRuntime()
        try await runtime.vote(requestId: requestId)
    }

    public static func unvote(requestId: String) async throws {
        let runtime = try currentRuntime()
        try await runtime.unvote(requestId: requestId)
    }

    public static func comment(requestId: String, body: String) async throws {
        let runtime = try currentRuntime()
        try await runtime.comment(requestId: requestId, body: body)
    }

    public static func createRequest(title: String, description: String?) async throws -> StreamshipRequest {
        let runtime = try currentRuntime()
        return try await runtime.createRequest(title: title, description: description)
    }

    public static func track(_ event: String, metadata: [String: AnyEncodable]? = nil) async throws {
        let runtime = try currentRuntime()
        try await runtime.track(event, metadata: metadata)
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
