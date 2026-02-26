import { NextRequest, NextResponse } from "next/server";
import { mintViewerToken, type ViewerTokenMintInput } from "../../../../lib/streamship";

type BrokerRequestBody = {
  externalUserId?: string;
  displayName?: string;
  email?: string;
  avatarUrl?: string;
  countryCode?: string;
  plan?: string;
  mrrCents?: number;
  traits?: Record<string, unknown>;
};

type AuthenticatedUser = {
  id: string;
  email?: string;
  displayName?: string;
};

const RATE_LIMIT_WINDOW_MS = 60_000;
const RATE_LIMIT_MAX = 30;
const requestTimestampsByUser = new Map<string, number[]>();

export async function POST(request: NextRequest): Promise<NextResponse> {
  try {
    const user = await getAuthenticatedUser(request);
    if (!user) {
      return NextResponse.json({ error: "Unauthorized" }, { status: 401 });
    }

    if (!passesRateLimit(user.id)) {
      return NextResponse.json({ error: "Rate limit exceeded" }, { status: 429 });
    }

    const body = await parseAndValidateBody(request);

    const externalUserId = body.externalUserId ?? user.id;
    if (externalUserId !== user.id) {
      return NextResponse.json({ error: "externalUserId mismatch" }, { status: 403 });
    }

    const mintPayload: ViewerTokenMintInput = {
      externalUserId,
      displayName: body.displayName ?? user.displayName,
      email: body.email ?? user.email,
      avatarUrl: body.avatarUrl,
      countryCode: body.countryCode,
      plan: body.plan,
      mrrCents: body.mrrCents,
      traits: body.traits
    };

    const token = await mintViewerToken(mintPayload);
    return NextResponse.json(token, { status: 200 });
  } catch (error) {
    const message = error instanceof Error ? error.message : "Unknown error";
    return NextResponse.json({ error: message }, { status: 400 });
  }
}

async function getAuthenticatedUser(request: NextRequest): Promise<AuthenticatedUser | null> {
  // Replace with your auth provider (NextAuth, Clerk, custom session, etc.)
  const id = request.headers.get("x-user-id");
  if (!id) {
    return null;
  }

  return {
    id,
    email: request.headers.get("x-user-email") ?? undefined,
    displayName: request.headers.get("x-user-name") ?? undefined
  };
}

async function parseAndValidateBody(request: NextRequest): Promise<BrokerRequestBody> {
  const body = (await request.json()) as Record<string, unknown>;

  const allowlist = new Set([
    "externalUserId",
    "displayName",
    "email",
    "avatarUrl",
    "countryCode",
    "plan",
    "mrrCents",
    "traits"
  ]);

  for (const key of Object.keys(body)) {
    if (!allowlist.has(key)) {
      throw new Error(`Unexpected field: ${key}`);
    }
  }

  const parsed: BrokerRequestBody = {
    externalUserId: asOptionalString(body.externalUserId),
    displayName: asOptionalString(body.displayName),
    email: asOptionalString(body.email),
    avatarUrl: asOptionalString(body.avatarUrl),
    countryCode: asOptionalString(body.countryCode),
    plan: asOptionalString(body.plan),
    mrrCents: asOptionalNumber(body.mrrCents),
    traits: asOptionalObject(body.traits)
  };

  if (parsed.externalUserId && parsed.externalUserId.length > 128) {
    throw new Error("externalUserId too long");
  }

  enforceMaxLength(parsed.displayName, 256, "displayName");
  enforceMaxLength(parsed.email, 320, "email");
  enforceMaxLength(parsed.avatarUrl, 2048, "avatarUrl");
  enforceMaxLength(parsed.countryCode, 8, "countryCode");
  enforceMaxLength(parsed.plan, 64, "plan");

  if (parsed.traits) {
    const traitsBytes = new TextEncoder().encode(JSON.stringify(parsed.traits)).byteLength;
    if (traitsBytes > 8 * 1024) {
      throw new Error("traits payload too large");
    }
  }

  return parsed;
}

function enforceMaxLength(value: string | undefined, max: number, name: string): void {
  if (value && value.length > max) {
    throw new Error(`${name} too long`);
  }
}

function asOptionalString(value: unknown): string | undefined {
  if (value === undefined || value === null) {
    return undefined;
  }
  if (typeof value !== "string") {
    throw new Error("Expected string value");
  }
  return value;
}

function asOptionalNumber(value: unknown): number | undefined {
  if (value === undefined || value === null) {
    return undefined;
  }
  if (typeof value !== "number" || Number.isFinite(value) === false) {
    throw new Error("Expected finite number value");
  }
  return value;
}

function asOptionalObject(value: unknown): Record<string, unknown> | undefined {
  if (value === undefined || value === null) {
    return undefined;
  }
  if (typeof value !== "object" || Array.isArray(value)) {
    throw new Error("Expected object value");
  }
  return value as Record<string, unknown>;
}

function passesRateLimit(userId: string): boolean {
  const now = Date.now();
  const threshold = now - RATE_LIMIT_WINDOW_MS;

  const timestamps = requestTimestampsByUser.get(userId) ?? [];
  const recent = timestamps.filter((ts) => ts >= threshold);

  if (recent.length >= RATE_LIMIT_MAX) {
    requestTimestampsByUser.set(userId, recent);
    return false;
  }

  recent.push(now);
  requestTimestampsByUser.set(userId, recent);
  return true;
}
