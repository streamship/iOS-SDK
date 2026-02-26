# API Reference

## `StreamshipConfig`

- `workspaceSlug: String`
- `apiBaseURL: URL`
- `viewerTokenProvider: @Sendable () async throws -> StreamshipViewerToken`
- `persistTokenInKeychain: Bool`

## `StreamshipViewerToken`

- `token: String`
- `expiresAt: Date`

## `StreamshipRequest`

- `id: String`
- `title: String`
- `description: String?`
- `status: String?`
- `createdAt: Date?`
- `updatedAt: Date?`

## `StreamshipError`

- `invalidConfig(String)`
- `tokenUnavailable`
- `unauthorized`
- `rateLimited(retryAfter: TimeInterval?)`
- `networkError(String)`
- `decodingError(String)`
- `serverError(status:body:)`

## `Streamship`

- `static let version: String`
- `configure(_ config: StreamshipConfig)`
- `identify() async throws`
- `refreshViewerToken(force: Bool = false) async throws`
- `vote(requestId: String) async throws`
- `unvote(requestId: String) async throws`
- `comment(requestId: String, body: String) async throws`
- `createRequest(title: String, description: String?) async throws -> StreamshipRequest`
- `track(_ event: String, metadata: [String: AnyEncodable]?) async throws`
