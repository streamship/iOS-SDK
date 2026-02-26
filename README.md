# Streamship iOS SDK

Streamship iOS SDK v2 ships a secure viewer-token model for Swift apps.

## Requirements

- Swift 5.9+
- iOS 14+

## Install

Add `StreamshipSDK` with Swift Package Manager.

## v2 Quickstart

```swift
import StreamshipSDK

Streamship.configure(
    .init(
        workspaceSlug: "mom-clock",
        apiBaseURL: URL(string: "https://api.streamship.app")!,
        viewerTokenProvider: {
            var request = URLRequest(url: URL(string: "https://api.yourapp.com/api/streamship/viewer-token")!)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode([
                "externalUserId": "user_123",
                "displayName": "Luo"
            ])

            let (data, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else {
                throw StreamshipError.tokenUnavailable
            }

            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(StreamshipViewerToken.self, from: data)
        },
        persistTokenInKeychain: true
    )
)

try await Streamship.identify()
try await Streamship.vote(requestId: "req_123")
try await Streamship.comment(requestId: "req_123", body: "Need this soon")
let request = try await Streamship.createRequest(title: "Offline mode", description: "Plane-friendly workflow")
print(request.id)
```

## Security Model

```text
iOS app --(user-authenticated request)--> Your backend broker
Your backend --(x-api-key, server-to-server)--> Streamship mint endpoint
Your backend --(viewer token only)--> iOS app
iOS app --(Authorization: Bearer viewer_token)--> Streamship public APIs
```

- API keys remain server-side only.
- SDK never accepts or transmits Streamship API keys.

## Public API (v2)

- `Streamship.configure(_:)`
- `Streamship.identify()`
- `Streamship.refreshViewerToken(force:)`
- `Streamship.vote(requestId:)`
- `Streamship.unvote(requestId:)`
- `Streamship.comment(requestId:body:)`
- `Streamship.createRequest(title:description:)`
- `Streamship.track(_:metadata:)`

## Broker Reference

A drop-in Next.js App Router reference endpoint lives at:

- `Examples/nextjs-broker`

## Docs

- [Integration Guide](Docs/INTEGRATION.md)
- [API Reference](Docs/API.md)
- [Migration Guide](MIGRATION.md)
- [Embed Contract Placeholder](Docs/EMBED_CONTRACT.md)
- [v2 Release Notes](Docs/RELEASE_NOTES_v2.md)
