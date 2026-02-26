# Embed Contract (Placeholder)

Status: draft for alignment between iOS SDK and web embed runtime.

## URL contract

Required query params:

- `embed=1`

Optional common params:

- `theme=system|light|dark`
- `accent=<hex>`
- `compact=1`
- `hide_brand=1`
- `viewer_token=<short-lived-token>`

## Message channel

- `WKScriptMessageHandler` name: `streamship`

## Message shape

```json
{
  "type": "ready",
  "data": {
    "key": "value"
  }
}
```

## Event examples

```json
{ "type": "ready", "data": { "sdk": "ios" } }
{ "type": "requestCreated", "data": { "id": "req_123" } }
{ "type": "navigate", "data": { "url": "https://example.com/path" } }
{ "type": "error", "data": { "reason": "unauthorized" } }
```
