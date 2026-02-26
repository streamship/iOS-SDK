# Migration Guide: v1 -> v2

## Breaking changes

1. SDK now requires `viewerTokenProvider` during `Streamship.configure(_:)`.
2. Public SDK calls no longer use or accept raw `externalUserId`.
3. API-key-based client auth is removed from app-side integration.

## Backend requirement

Implement a broker endpoint on your backend:

- `POST /api/streamship/viewer-token`

Broker responsibilities:

- authenticate app user
- validate/derive user identity
- call Streamship mint endpoint using `x-api-key`
- return only `{ token, expiresAt }`

## App integration steps

1. Configure SDK with `viewerTokenProvider`.
2. On app launch or post-login: `try await Streamship.identify()`.
3. Replace v1 actions with v2 calls:
   - `vote(requestId:)`
   - `unvote(requestId:)`
   - `comment(requestId:body:)`
   - `createRequest(title:description:)`

## Token storage options

- `persistTokenInKeychain = false`: memory only, stricter ephemeral behavior.
- `persistTokenInKeychain = true`: reuse token across app relaunches.

## Common pitfalls

- 401 loops: ensure broker returns fresh, unexpired tokens.
- Missing provider: `configure(_:)` must be called before actions.
- Expired tokens: check clock skew and `expiresAt` formatting (ISO 8601).
- Security regressions: do not send Streamship API keys to the app.
- Contract mismatch: do not post `externalUserId` directly to Streamship public action endpoints.
