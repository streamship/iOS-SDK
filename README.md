# Streamship iOS SDK

A production-lean iOS SDK for embedding Streamship experiences with a calm integration surface.

## Requirements

- Swift 5.9+
- iOS 14+

## Installation (Swift Package Manager)

In Xcode:

1. `File > Add Package Dependencies...`
2. Use your repository URL
3. Select `StreamshipSDK`

## Quick Start

### SwiftUI

```swift
import SwiftUI
import StreamshipSDK

struct ContentView: View {
    var body: some View {
        StreamshipEmbedView(
            configuration: .init(
                workspaceSlug: "mom-clock",
                baseURL: URL(string: "http://localhost:3000")!,
                viewerToken: nil
            ),
            theme: .init(mode: .system),
            onEvent: { event in
                print("event", event)
            },
            onOpenExternalURL: { url in
                UIApplication.shared.open(url)
            }
        )
    }
}
```

### UIKit

```swift
import UIKit
import StreamshipSDK

let embed = StreamshipEmbedUIKitView(
    configuration: .init(
        workspaceSlug: "mom-clock",
        baseURL: URL(string: "http://localhost:3000")!
    ),
    theme: .init(mode: .light),
    onEvent: { print($0) },
    onOpenExternalURL: { print("external", $0) }
)
```

## Configuration + Theme

- `StreamshipConfiguration`: workspace, base URL, path, optional token, custom query, debug flag.
- `StreamshipTheme`: `system/light/dark`, optional accent, compact mode, white-label toggle.

## Docs

- [Integration Guide](Docs/INTEGRATION.md)
- [API Reference](Docs/API.md)
- [Embed Contract Placeholder](Docs/EMBED_CONTRACT.md)

## Example App

See `Examples/StreamshipExample` for a SwiftUI integration example.

## Next Steps

1. Implement the web-side embed contract.
2. Add a signed short-lived viewer token endpoint.
3. Add deep linking and host app routing rules.
