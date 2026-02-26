import Foundation

public struct StreamshipTheme: Sendable, Equatable {
    public enum Mode: String, Sendable, Equatable {
        case system
        case light
        case dark
    }

    public var accentHex: String?
    public var mode: Mode
    public var hideBranding: Bool
    public var compact: Bool

    public init(
        accentHex: String? = nil,
        mode: Mode = .system,
        hideBranding: Bool = true,
        compact: Bool = false
    ) {
        self.accentHex = accentHex
        self.mode = mode
        self.hideBranding = hideBranding
        self.compact = compact
    }

    public func asQueryItems() -> [URLQueryItem] {
        var items: [URLQueryItem] = [
            URLQueryItem(name: "embed", value: "1"),
            URLQueryItem(name: "theme", value: mode.rawValue)
        ]

        if let accentHex, accentHex.isEmpty == false {
            items.append(URLQueryItem(name: "accent", value: accentHex))
        }

        if compact {
            items.append(URLQueryItem(name: "compact", value: "1"))
        }

        if hideBranding {
            items.append(URLQueryItem(name: "hide_brand", value: "1"))
        }

        return items
    }
}
