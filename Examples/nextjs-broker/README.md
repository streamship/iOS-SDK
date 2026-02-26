# Next.js Viewer Token Broker (Reference)

This is a reference App Router implementation for:

- `POST /api/streamship/viewer-token`

## Environment

- `STREAMSHIP_API_BASE_URL` (example: `https://api.streamship.app`)
- `STREAMSHIP_API_KEY` (server secret)

## Why this exists

- Keeps `x-api-key` on your backend only.
- Returns only short-lived viewer tokens to iOS clients.

## Security checklist

- Replace demo header auth with your real auth/session checks.
- Validate request body against allowlist and size limits.
- Enforce per-user rate limiting.
