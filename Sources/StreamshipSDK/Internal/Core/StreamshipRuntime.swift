import Foundation

actor StreamshipRuntime {
    private let config: StreamshipConfig
    private let keychain: TokenKeychainStore
    private let now: @Sendable () -> Date
    private let refreshSkew: TimeInterval

    private var cachedToken: StreamshipViewerToken?
    private var refreshTask: Task<StreamshipViewerToken, Error>?
    private var hasLoadedPersistedToken = false

    init(
        config: StreamshipConfig,
        keychain: TokenKeychainStore = TokenKeychainStore(),
        now: @escaping @Sendable () -> Date = { Date() },
        refreshSkew: TimeInterval = 60
    ) {
        self.config = config
        self.keychain = keychain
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
        return .tokenUnavailable
    }
}
