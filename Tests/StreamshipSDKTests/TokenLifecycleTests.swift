import XCTest
@testable import StreamshipSDK

final class TokenLifecycleTests: XCTestCase {
    func testTokenCachingUsesProviderOnceWhenStillValid() async throws {
        let counter = Counter()
        let now = Date(timeIntervalSince1970: 1_700_000_000)

        let runtime = StreamshipRuntime(
            config: StreamshipConfig(
                workspaceSlug: "mom-clock",
                apiBaseURL: URL(string: "https://api.streamship.test")!,
                viewerTokenProvider: {
                    await counter.increment()
                    return StreamshipViewerToken(token: "tkn", expiresAt: now.addingTimeInterval(600))
                }
            ),
            now: { now },
            refreshSkew: 60
        )

        _ = try await runtime.refreshViewerToken(force: false)
        _ = try await runtime.refreshViewerToken(force: false)

        let count = await counter.value
        XCTAssertEqual(count, 1)
    }

    func testRefreshesWhenTokenExpiringSoon() async throws {
        let counter = Counter()
        let now = Date(timeIntervalSince1970: 1_700_000_000)

        let runtime = StreamshipRuntime(
            config: StreamshipConfig(
                workspaceSlug: "mom-clock",
                apiBaseURL: URL(string: "https://api.streamship.test")!,
                viewerTokenProvider: {
                    let c = await counter.incrementAndGet()
                    let token = "token-\(c)"
                    let ttl: TimeInterval = c == 1 ? 30 : 600
                    return StreamshipViewerToken(token: token, expiresAt: now.addingTimeInterval(ttl))
                }
            ),
            now: { now },
            refreshSkew: 60
        )

        let first = try await runtime.refreshViewerToken(force: false)
        let second = try await runtime.refreshViewerToken(force: false)

        XCTAssertEqual(first.token, "token-1")
        XCTAssertEqual(second.token, "token-2")
    }
}

actor Counter {
    private(set) var value = 0

    func increment() {
        value += 1
    }

    func incrementAndGet() -> Int {
        value += 1
        return value
    }
}
