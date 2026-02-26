import Foundation

public enum StreamshipEventType: String, Codable, Sendable {
    case ready
    case requestCreated
    case voteChanged
    case commentCreated
    case navigate
    case error
}

public enum CodableValue: Codable, Sendable, Equatable {
    case string(String)
    case int(Int)
    case double(Double)
    case bool(Bool)
    case object([String: CodableValue])
    case array([CodableValue])
    case null

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()

        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode(String.self) {
            self = .string(value)
        } else if let value = try? container.decode(Int.self) {
            self = .int(value)
        } else if let value = try? container.decode(Double.self) {
            self = .double(value)
        } else if let value = try? container.decode(Bool.self) {
            self = .bool(value)
        } else if let value = try? container.decode([String: CodableValue].self) {
            self = .object(value)
        } else if let value = try? container.decode([CodableValue].self) {
            self = .array(value)
        } else {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Unsupported JSON value"
            )
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()

        switch self {
        case let .string(value):
            try container.encode(value)
        case let .int(value):
            try container.encode(value)
        case let .double(value):
            try container.encode(value)
        case let .bool(value):
            try container.encode(value)
        case let .object(value):
            try container.encode(value)
        case let .array(value):
            try container.encode(value)
        case .null:
            try container.encodeNil()
        }
    }
}

public struct StreamshipEvent: Codable, Sendable, Equatable {
    public let type: StreamshipEventType
    public let data: [String: CodableValue]

    public init(type: StreamshipEventType, data: [String: CodableValue] = [:]) {
        self.type = type
        self.data = data
    }
}

struct StreamshipRawEvent: Codable {
    let type: String
    let data: [String: CodableValue]?

    func toEvent() -> StreamshipEvent {
        let eventType = StreamshipEventType(rawValue: type) ?? .error
        var payload = data ?? [:]

        if StreamshipEventType(rawValue: type) == nil {
            payload["unknownType"] = .string(type)
        }

        return StreamshipEvent(type: eventType, data: payload)
    }
}

enum StreamshipEventDecoder {
    static func decode(_ data: Data) throws -> StreamshipEvent {
        let raw = try JSONCoders.decoder.decode(StreamshipRawEvent.self, from: data)
        return raw.toEvent()
    }
}
