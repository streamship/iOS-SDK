import Foundation

actor StreamshipRuntime {
    private let config: StreamshipConfig
    private let keychain: TokenKeychainStore
    private let session: URLSession
    private let sleep: @Sendable (UInt64) async throws -> Void
    private let now: @Sendable () -> Date
    private let refreshSkew: TimeInterval

    private var cachedToken: StreamshipViewerToken?
    private var refreshTask: Task<StreamshipViewerToken, Error>?
    private var hasLoadedPersistedToken = false

    init(
        config: StreamshipConfig,
        keychain: TokenKeychainStore = TokenKeychainStore(),
        session: URLSession = .shared,
        sleep: @escaping @Sendable (UInt64) async throws -> Void = { try await Task.sleep(nanoseconds: $0) },
        now: @escaping @Sendable () -> Date = { Date() },
        refreshSkew: TimeInterval = 60
    ) {
        self.config = config
        self.keychain = keychain
        self.session = session
        self.sleep = sleep
        self.now = now
        self.refreshSkew = refreshSkew
    }

    func identify() async throws {
        _ = try await refreshViewerToken(force: true)
    }

    func refreshViewerToken(force: Bool) async throws -> StreamshipViewerToken {
        if force == false {
            if let token = try await validCachedToken() {
                return token
            }
        }

        if let refreshTask {
            return try await refreshTask.value
        }

        let task = Task { () throws -> StreamshipViewerToken in
            let token = try await config.viewerTokenProvider()
            guard token.token.isEmpty == false else {
                throw StreamshipError.tokenUnavailable
            }
            return token
        }

        refreshTask = task
        defer { refreshTask = nil }

        do {
            let token = try await task.value
            cachedToken = token
            persistIfNeeded(token)
            return token
        } catch {
            throw mapError(error)
        }
    }

    func validTokenForRequest() async throws -> String {
        let token = try await refreshViewerToken(force: false)
        if isExpiring(token) {
            return try await refreshViewerToken(force: true).token
        }
        return token.token
    }

    func vote(requestId: String) async throws {
        _ = try await performNoResponse(
            method: "POST",
            path: ["request", requestId, "vote"],
            body: nil,
            isRateLimitRetrySafe: true
        )
    }

    func unvote(requestId: String) async throws {
        _ = try await performNoResponse(
            method: "DELETE",
            path: ["request", requestId, "vote"],
            body: nil,
            isRateLimitRetrySafe: true
        )
    }

    func comment(requestId: String, body: String) async throws {
        let payload = AnyEncodable(CommentPayload(body: body))
        _ = try await performNoResponse(
            method: "POST",
            path: ["request", requestId, "comment"],
            body: payload,
            isRateLimitRetrySafe: false
        )
    }

    func createRequest(title: String, description: String?) async throws -> StreamshipRequest {
        let payload = AnyEncodable(CreateRequestPayload(title: title, description: description))
        do {
            return try await perform(
                responseType: StreamshipRequest.self,
                method: "POST",
                path: ["request"],
                body: payload,
                isRateLimitRetrySafe: false
            )
        } catch StreamshipError.decodingError {
            let wrapped: CreateRequestEnvelope = try await perform(
                responseType: CreateRequestEnvelope.self,
                method: "POST",
                path: ["request"],
                body: payload,
                isRateLimitRetrySafe: false
            )
            return wrapped.request
        }
    }

    func track(_ event: String, metadata: [String: AnyEncodable]?) async throws {
        let payload = AnyEncodable(TrackPayload(event: event, metadata: metadata))
        _ = try await performNoResponse(
            method: "POST",
            path: ["track"],
            body: payload,
            isRateLimitRetrySafe: true
        )
    }

    private func validCachedToken() async throws -> StreamshipViewerToken? {
        if cachedToken == nil {
            loadPersistedTokenIfNeeded()
        }

        guard let cachedToken else {
            return nil
        }

        if isExpiring(cachedToken) {
            return nil
        }

        return cachedToken
    }

    private func isExpiring(_ token: StreamshipViewerToken) -> Bool {
        token.expiresAt.timeIntervalSince(now()) <= refreshSkew
    }

    private func loadPersistedTokenIfNeeded() {
        guard config.persistTokenInKeychain, hasLoadedPersistedToken == false else {
            return
        }

        hasLoadedPersistedToken = true
        cachedToken = keychain.load(for: keychainKey)
    }

    private func persistIfNeeded(_ token: StreamshipViewerToken) {
        guard config.persistTokenInKeychain else { return }
        keychain.save(token, for: keychainKey)
    }

    private var keychainKey: String {
        let host = config.apiBaseURL.host ?? "unknown-host"
        return "\(host)::\(config.workspaceSlug)"
    }

    private func mapError(_ error: Error) -> StreamshipError {
        if let typed = error as? StreamshipError {
            return typed
        }
        return .networkError(error.localizedDescription)
    }

    private func performNoResponse(
        method: String,
        path: [String],
        body: AnyEncodable?,
        isRateLimitRetrySafe: Bool
    ) async throws -> VoidResponse {
        try await perform(
            responseType: VoidResponse.self,
            method: method,
            path: path,
            body: body,
            isRateLimitRetrySafe: isRateLimitRetrySafe
        )
    }

    private func perform<Response: Decodable>(
        responseType: Response.Type,
        method: String,
        path: [String],
        body: AnyEncodable?,
        isRateLimitRetrySafe: Bool,
        hasRetriedUnauthorized: Bool = false,
        rateLimitRetryCount: Int = 0
    ) async throws -> Response {
        let token = try await validTokenForRequest()
        let request = try makeRequest(
            method: method,
            path: path,
            body: body,
            token: token
        )

        do {
            let (data, rawResponse) = try await session.data(for: request)
            guard let response = rawResponse as? HTTPURLResponse else {
                throw StreamshipError.networkError("Invalid server response.")
            }

            if (200 ... 299).contains(response.statusCode) {
                if Response.self == VoidResponse.self {
                    return VoidResponse() as! Response
                }
                do {
                    return try makeDecoder().decode(Response.self, from: data)
                } catch {
                    throw StreamshipError.decodingError(error.localizedDescription)
                }
            }

            if response.statusCode == 401 {
                if hasRetriedUnauthorized {
                    throw StreamshipError.unauthorized
                }
                _ = try await refreshViewerToken(force: true)
                return try await perform(
                    responseType: responseType,
                    method: method,
                    path: path,
                    body: body,
                    isRateLimitRetrySafe: isRateLimitRetrySafe,
                    hasRetriedUnauthorized: true,
                    rateLimitRetryCount: rateLimitRetryCount
                )
            }

            if response.statusCode == 429 {
                let retryAfter = parseRetryAfter(response)
                if isRateLimitRetrySafe, rateLimitRetryCount < 2 {
                    let defaultDelay = pow(2.0, Double(rateLimitRetryCount)) * 0.5
                    let delay = max(0.1, retryAfter ?? defaultDelay)
                    try await sleep(UInt64(delay * 1_000_000_000))
                    return try await perform(
                        responseType: responseType,
                        method: method,
                        path: path,
                        body: body,
                        isRateLimitRetrySafe: isRateLimitRetrySafe,
                        hasRetriedUnauthorized: hasRetriedUnauthorized,
                        rateLimitRetryCount: rateLimitRetryCount + 1
                    )
                }
                throw StreamshipError.rateLimited(retryAfter: retryAfter)
            }

            let bodyString = String(data: data, encoding: .utf8) ?? ""
            throw StreamshipError.serverError(status: response.statusCode, body: bodyString)
        } catch let error as StreamshipError {
            throw error
        } catch {
            throw StreamshipError.networkError(error.localizedDescription)
        }
    }

    private func makeRequest(
        method: String,
        path: [String],
        body: AnyEncodable?,
        token: String
    ) throws -> URLRequest {
        let url = try makeURL(path: path)
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.timeoutInterval = 30
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        if let body {
            request.httpBody = try JSONEncoder().encode(body)
        }
        return request
    }

    private func makeURL(path: [String]) throws -> URL {
        guard let scheme = config.apiBaseURL.scheme?.lowercased(), scheme == "https" || scheme == "http" else {
            throw StreamshipError.invalidConfig("apiBaseURL must use http or https.")
        }

        let workspace = config.workspaceSlug.trimmingCharacters(in: .whitespacesAndNewlines)
        guard workspace.isEmpty == false else {
            throw StreamshipError.invalidConfig("workspaceSlug is required.")
        }

        guard var components = URLComponents(url: config.apiBaseURL, resolvingAgainstBaseURL: false) else {
            throw StreamshipError.invalidConfig("apiBaseURL is invalid.")
        }

        let pathComponents = [workspace] + path
        let escaped = pathComponents.map { component in
            component.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? component
        }
        components.path = "/" + escaped.joined(separator: "/")

        guard let url = components.url else {
            throw StreamshipError.invalidConfig("Unable to build endpoint URL.")
        }
        return url
    }

    private func parseRetryAfter(_ response: HTTPURLResponse) -> TimeInterval? {
        guard let value = response.value(forHTTPHeaderField: "Retry-After") else {
            return nil
        }
        return TimeInterval(value)
    }

    private func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }
}

private struct VoidResponse: Decodable {}

private struct CommentPayload: Encodable {
    let body: String
}

private struct CreateRequestPayload: Encodable {
    let title: String
    let description: String?
}

private struct CreateRequestEnvelope: Decodable {
    let request: StreamshipRequest
}

private struct TrackPayload: Encodable {
    let event: String
    let metadata: [String: AnyEncodable]?
}
