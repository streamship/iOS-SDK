import XCTest
@testable import StreamshipSDK

final class MessageBridgeTests: XCTestCase {
    func testDecodesKnownEventType() throws {
        let data = Data("{\"type\":\"ready\",\"data\":{\"version\":\"1\"}}".utf8)
        let event = try StreamshipEventDecoder.decode(data)

        XCTAssertEqual(event.type, .ready)
        XCTAssertEqual(event.data["version"], .string("1"))
    }

    func testUnknownEventTypeFallsBackToError() throws {
        let data = Data("{\"type\":\"unknown_type\",\"data\":{\"foo\":\"bar\"}}".utf8)
        let event = try StreamshipEventDecoder.decode(data)

        XCTAssertEqual(event.type, .error)
        XCTAssertEqual(event.data["unknownType"], .string("unknown_type"))
        XCTAssertEqual(event.data["foo"], .string("bar"))
    }
}
