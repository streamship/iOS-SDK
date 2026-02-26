import Foundation

public struct StreamshipConfiguration: Sendable, Equatable {
    public let workspaceSlug: String
    public let baseURL: URL
    public var path: String
    public var viewerToken: String?
    public var query: [String: String]
    public var debug: Bool

    public init(
        workspaceSlug: String,
        baseURL: URL,
        path: String = "/",
        viewerToken: String? = nil,
        query: [String: String] = [:],
        debug: Bool = false
    ) {
        self.workspaceSlug = workspaceSlug
        self.baseURL = baseURL
        self.path = path
        self.viewerToken = viewerToken
        self.query = query
        self.debug = debug
    }
}
