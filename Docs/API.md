# API Reference

## `StreamshipSDK`

- `static let version: String`

## `StreamshipConfiguration`

- `workspaceSlug: String` (required)
- `baseURL: URL` (required)
- `path: String` (default `"/"`)
- `viewerToken: String?` (default `nil`)
- `query: [String: String]` (default empty)
- `debug: Bool` (default `false`)

## `StreamshipTheme`

- `accentHex: String?`
- `mode: Mode` (`system`, `light`, `dark`)
- `hideBranding: Bool` (default `true`)
- `compact: Bool` (default `false`)
- `asQueryItems() -> [URLQueryItem]`

## `StreamshipEventType`

- `ready`
- `requestCreated`
- `voteChanged`
- `commentCreated`
- `navigate`
- `error`

## `StreamshipEvent`

- `type: StreamshipEventType`
- `data: [String: CodableValue]`

## `StreamshipEmbedView` (SwiftUI)

Initializer:

- `configuration: StreamshipConfiguration`
- `theme: StreamshipTheme`
- `onEvent: (StreamshipEvent) -> Void`
- `onOpenExternalURL: ((URL) -> Void)?`

## `StreamshipEmbedUIKitView` (UIKit)

Initializer:

- `configuration: StreamshipConfiguration`
- `theme: StreamshipTheme`
- `onEvent: (StreamshipEvent) -> Void`
- `onOpenExternalURL: ((URL) -> Void)?`

Methods:

- `setConfiguration(_:theme:)`
