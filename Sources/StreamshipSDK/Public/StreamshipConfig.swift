import Foundation

public struct StreamshipConfig: Sendable {
    public let workspaceSlug: String
    public let apiBaseURL: URL
    public let viewerTokenProvider: @Sendable () async throws -> StreamshipViewerToken
    public let persistTokenInKeychain: Bool

    public init(
        workspaceSlug: String,
        apiBaseURL: URL,
        viewerTokenProvider: @escaping @Sendable () async throws -> StreamshipViewerToken,
        persistTokenInKeychain: Bool = false
    ) {
        self.workspaceSlug = workspaceSlug
        self.apiBaseURL = apiBaseURL
        self.viewerTokenProvider = viewerTokenProvider
        self.persistTokenInKeychain = persistTokenInKeychain
    }
}
