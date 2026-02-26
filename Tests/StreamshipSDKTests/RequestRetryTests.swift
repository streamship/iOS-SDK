import XCTest
@testable import StreamshipSDK

final class RequestRetryTests: XCTestCase {
    override func setUp() {
        super.setUp()
        MockURLProtocol.reset()
    }

    func testRetriesOnceAfter401WithTokenRefresh() async throws {
        let tokenCounter = Counter()

        let sessionConfig = URLSessionConfiguration.ephemeral
        sessionConfig.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: sessionConfig)

        MockURLProtocol.handler = { request in
            let token = request.value(forHTTPHeaderField: "Authorization") ?? ""
            let status = token == "Bearer token-1" ? 401 : 200
            return (
                status,
                Data()
            )
        }

        let runtime = StreamshipRuntime(
            config: StreamshipConfig(
                workspaceSlug: "mom-clock",
                apiBaseURL: URL(string: "https://api.streamship.test")!,
                viewerTokenProvider: {
                    let value = await tokenCounter.incrementAndGet()
                    return StreamshipViewerToken(
                        token: "token-\(value)",
                        expiresAt: Date().addingTimeInterval(3600)
                    )
                }
            ),
            session: session
        )

        try await runtime.vote(requestId: "req_123")

        let tokenRefreshCount = await tokenCounter.value
        XCTAssertEqual(tokenRefreshCount, 2)
        XCTAssertEqual(MockURLProtocol.requestCount, 2)
    }
}

private final class MockURLProtocol: URLProtocol {
    static var handler: ((URLRequest) -> (Int, Data))?

    private static let lock = NSLock()
    private static var _requestCount = 0

    static var requestCount: Int {
        lock.lock()
        defer { lock.unlock() }
        return _requestCount
    }

    static func reset() {
        lock.lock()
        defer { lock.unlock() }
        _requestCount = 0
        handler = nil
    }

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let handler = Self.handler else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }

        Self.lock.lock()
        Self._requestCount += 1
        Self.lock.unlock()

        let (statusCode, data) = handler(request)
        let response = HTTPURLResponse(
            url: request.url!,
            statusCode: statusCode,
            httpVersion: "HTTP/1.1",
            headerFields: nil
        )!

        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: data)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
