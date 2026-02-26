export type ViewerTokenMintInput = {
  externalUserId: string;
  displayName?: string;
  email?: string;
  avatarUrl?: string;
  countryCode?: string;
  plan?: string;
  mrrCents?: number;
  traits?: Record<string, unknown>;
};

export type ViewerTokenMintResponse = {
  token: string;
  expiresAt: string;
};

export async function mintViewerToken(input: ViewerTokenMintInput): Promise<ViewerTokenMintResponse> {
  const baseURL = process.env.STREAMSHIP_API_BASE_URL;
  const apiKey = process.env.STREAMSHIP_API_KEY;

  if (!baseURL || !apiKey) {
    throw new Error("Missing STREAMSHIP_API_BASE_URL or STREAMSHIP_API_KEY");
  }

  const response = await fetch(`${baseURL}/api/public/v1/viewer-token`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "x-api-key": apiKey
    },
    body: JSON.stringify(input),
    cache: "no-store"
  });

  const text = await response.text();
  if (!response.ok) {
    throw new Error(`Streamship mint failed (${response.status}): ${text}`);
  }

  let parsed: ViewerTokenMintResponse;
  try {
    parsed = JSON.parse(text) as ViewerTokenMintResponse;
  } catch {
    throw new Error("Invalid JSON from Streamship mint endpoint");
  }

  if (!parsed.token || !parsed.expiresAt) {
    throw new Error("Mint response missing token or expiresAt");
  }

  return parsed;
}
