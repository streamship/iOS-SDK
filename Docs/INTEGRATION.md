# Integration Guide

## Integration model

`StreamshipSDK` uses `WKWebView` to embed a Streamship workspace experience.

- Same-origin navigation stays in-app.
- External links are surfaced via `onOpenExternalURL`.
- Web events arrive through `window.webkit.messageHandlers.streamship`.

## Token minting

For v1, `viewerToken` is sent as `viewer_token` query param.

Recommendations:

- Issue short-lived signed tokens.
- Scope claims to workspace and user capabilities.
- Avoid long-lived secrets in client code.

## White-label defaults

`StreamshipTheme.hideBranding` defaults to `true`.

You can adjust by environment or customer contract.

## Event handling

Use the event callback to react to the embedded lifecycle:

- `.ready`: mark embed as interactive
- `.requestCreated`: sync host-side counters
- `.navigate`: coordinate deep links or analytics
- `.error`: capture SDK or contract mismatches

## Security notes

- SDK verifies message host matches `baseURL.host` when available.
- SDK does not execute arbitrary JavaScript from event payloads.
