import XCTest
@testable import StreamshipSDK

final class URLBuilderTests: XCTestCase {
    func testBuildsWorkspaceAndPath() {
        let configuration = StreamshipConfiguration(
            workspaceSlug: "mom-clock",
            baseURL: URL(string: "https://streamship.app")!,
            path: "/board/alpha"
        )

        let url = StreamshipURLBuilder().makeURL(
            configuration: configuration,
            theme: StreamshipTheme()
        )

        XCTAssertEqual(url?.scheme, "https")
        XCTAssertEqual(url?.host, "streamship.app")
        XCTAssertEqual(url?.path, "/mom-clock/board/alpha")
    }

    func testMergesThemeAndCustomQueryAndToken() {
        let configuration = StreamshipConfiguration(
            workspaceSlug: "demo",
            baseURL: URL(string: "https://streamship.app")!,
            path: "/",
            viewerToken: "token-123",
            query: ["utm_source": "ios"]
        )

        let theme = StreamshipTheme(accentHex: "#0EA5E9", mode: .dark, hideBranding: true, compact: true)
        let url = StreamshipURLBuilder().makeURL(configuration: configuration, theme: theme)

        let query = URLComponents(url: url!, resolvingAgainstBaseURL: false)?.queryItems ?? []
        XCTAssertTrue(query.contains(URLQueryItem(name: "embed", value: "1")))
        XCTAssertTrue(query.contains(URLQueryItem(name: "accent", value: "#0EA5E9")))
        XCTAssertTrue(query.contains(URLQueryItem(name: "theme", value: "dark")))
        XCTAssertTrue(query.contains(URLQueryItem(name: "compact", value: "1")))
        XCTAssertTrue(query.contains(URLQueryItem(name: "hide_brand", value: "1")))
        XCTAssertTrue(query.contains(URLQueryItem(name: "viewer_token", value: "token-123")))
        XCTAssertTrue(query.contains(URLQueryItem(name: "utm_source", value: "ios")))
    }

    func testThemeQueryItemsDefaults() {
        let queryItems = StreamshipTheme().asQueryItems()
        XCTAssertTrue(queryItems.contains(URLQueryItem(name: "embed", value: "1")))
        XCTAssertTrue(queryItems.contains(URLQueryItem(name: "theme", value: "system")))
        XCTAssertTrue(queryItems.contains(URLQueryItem(name: "hide_brand", value: "1")))
    }
}
