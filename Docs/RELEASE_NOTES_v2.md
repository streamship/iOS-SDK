# Streamship iOS SDK v2 Release Notes

## Breaking

- Viewer-token-based auth is now required.
- `viewerTokenProvider` is mandatory in config.
- App-side API key auth is removed.

## Added

- Actor-based token lifecycle with single-flight refresh.
- Optional keychain token persistence.
- Auto refresh/retry on 401 (single retry).
- Rate-limit handling for retry-safe operations.
- Public async actions: vote, unvote, comment, createRequest, track.

## Migration

See [MIGRATION.md](../MIGRATION.md).
