# Integration Guide

## Overview

Streamship iOS SDK v2 uses viewer tokens for all public API calls.

1. App calls your backend broker endpoint.
2. Broker mints viewer token from Streamship server-to-server endpoint using `x-api-key`.
3. App receives only `{ token, expiresAt }`.
4. SDK sends `Authorization: Bearer <viewer_token>` on each request.

## Configure SDK

Use `Streamship.configure(_:)` with:

- workspace slug
- Streamship API base URL
- async `viewerTokenProvider`
- optional keychain persistence

Call `try await Streamship.identify()` after login/app boot to warm token state.

## Token lifecycle behavior

- In-memory cache always enabled.
- Optional keychain restore when `persistTokenInKeychain` is true.
- Refresh when token is missing or expiring within 60 seconds.
- On 401: refresh once, retry once.
- On 429: max 2 exponential-backoff retries for retry-safe actions.

## Backend requirement

Your backend must expose a broker endpoint, e.g.:

- `POST /api/streamship/viewer-token`

Reference implementation:

- `Examples/nextjs-broker`

## Security notes

- Never ship Streamship API keys in iOS binaries.
- Never call the Streamship mint endpoint directly from iOS.
- Keep viewer tokens short-lived.
