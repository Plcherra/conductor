export const GOOGLE_REDIRECT_URI =
  "https://pkowdlmebkayaapdcrnn.supabase.co/functions/v1/google-oauth-callback";

export const CALENDAR_READONLY_SCOPE =
  "https://www.googleapis.com/auth/calendar.readonly";
export const GMAIL_READONLY_SCOPE =
  "https://www.googleapis.com/auth/gmail.readonly";

export const DEFAULT_GOOGLE_SCOPES = [
  "openid",
  "email",
  CALENDAR_READONLY_SCOPE,
  GMAIL_READONLY_SCOPE,
];

export function hasScope(scopes: string[] | null | undefined, scope: string): boolean {
  return (scopes ?? []).includes(scope);
}

export function mergeScopes(
  existing: string[] | null | undefined,
  incoming: string[] | null | undefined,
): string[] {
  return [...new Set([...(existing ?? []), ...(incoming ?? [])])];
}

export function googleConsentUrl(options: {
  clientId: string;
  state: string;
  scopes?: string[];
}): string {
  const params = new URLSearchParams({
    client_id: options.clientId,
    redirect_uri: GOOGLE_REDIRECT_URI,
    response_type: "code",
    scope: (options.scopes ?? DEFAULT_GOOGLE_SCOPES).join(" "),
    access_type: "offline",
    prompt: "consent",
    include_granted_scopes: "true",
    state: options.state,
  });
  return `https://accounts.google.com/o/oauth2/v2/auth?${params.toString()}`;
}

const DEFAULT_APP_REDIRECT = "https://helloelpis.com/app/";
const MOBILE_APP_REDIRECT = "com.helloelpis.app://login-callback/";
const ALLOWED_RETURN_TO = new Set([
  "https://helloelpis.com/app/",
  "https://www.helloelpis.com/app/",
  "https://helloelpis.com/auth/callback",
  "https://www.helloelpis.com/auth/callback",
  MOBILE_APP_REDIRECT,
  "com.helloelpis.app://login-callback",
]);

export function allowedReturnTo(value: unknown): string | null {
  if (typeof value !== "string") return null;
  const trimmed = value.trim();
  if (!trimmed) return null;
  if (ALLOWED_RETURN_TO.has(trimmed)) return trimmed;
  try {
    const url = new URL(trimmed);
    const host = url.hostname.toLowerCase();
    if (
      (url.protocol === "http:" || url.protocol === "https:") &&
      (host === "localhost" || host === "127.0.0.1")
    ) {
      return trimmed;
    }
  } catch {
    return null;
  }
  return null;
}

export function appRedirectUrl(
  flag: "connected" | "error" | "pending",
  ticket?: string,
  returnTo?: string | null,
): string {
  const fallback = (Deno.env.get("APP_REDIRECT_URL") ?? DEFAULT_APP_REDIRECT).trim();
  const base = allowedReturnTo(returnTo) ?? fallback;
  const url = new URL(base.endsWith("/") || base.includes("://login-callback") ? base : `${base}/`);
  url.searchParams.set("calendar", flag);
  if (ticket) url.searchParams.set("ticket", ticket);
  return url.toString();
}

export type GoogleTokenResponse = {
  access_token?: string;
  refresh_token?: string;
  expires_in?: number;
  scope?: string;
  token_type?: string;
  id_token?: string;
};

export async function exchangeGoogleCode(options: {
  code: string;
  clientId: string;
  clientSecret: string;
}): Promise<GoogleTokenResponse> {
  const body = new URLSearchParams({
    code: options.code,
    client_id: options.clientId,
    client_secret: options.clientSecret,
    redirect_uri: GOOGLE_REDIRECT_URI,
    grant_type: "authorization_code",
  });
  const response = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body,
  });
  const json = await response.json() as GoogleTokenResponse & { error?: string };
  if (!response.ok || !json.access_token) {
    throw new Error(json.error ?? "token_exchange_failed");
  }
  return json;
}

export async function refreshGoogleAccessToken(options: {
  refreshToken: string;
  clientId: string;
  clientSecret: string;
}): Promise<GoogleTokenResponse> {
  const body = new URLSearchParams({
    refresh_token: options.refreshToken,
    client_id: options.clientId,
    client_secret: options.clientSecret,
    grant_type: "refresh_token",
  });
  const response = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body,
  });
  const json = await response.json() as GoogleTokenResponse & { error?: string };
  if (!response.ok || !json.access_token) {
    throw new Error(json.error ?? "token_refresh_failed");
  }
  return json;
}

export async function revokeGoogleToken(token: string): Promise<void> {
  await fetch("https://oauth2.googleapis.com/revoke", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({ token }),
  });
}

export async function fetchGoogleEmail(accessToken: string): Promise<{ email?: string; sub?: string }> {
  const response = await fetch("https://openidconnect.googleapis.com/v1/userinfo", {
    headers: { Authorization: `Bearer ${accessToken}` },
  });
  if (!response.ok) return {};
  const json = await response.json() as { email?: string; sub?: string };
  return { email: json.email, sub: json.sub };
}

export type CalendarEvent = {
  id: string;
  summary: string;
  start: string | null;
  end: string | null;
  location: string | null;
  htmlLink: string | null;
};

export async function fetchUpcomingEvents(accessToken: string): Promise<CalendarEvent[]> {
  const timeMin = new Date();
  const timeMax = new Date(timeMin.getTime() + 14 * 24 * 60 * 60 * 1000);
  const params = new URLSearchParams({
    timeMin: timeMin.toISOString(),
    timeMax: timeMax.toISOString(),
    singleEvents: "true",
    orderBy: "startTime",
    maxResults: "50",
  });
  const response = await fetch(
    `https://www.googleapis.com/calendar/v3/calendars/primary/events?${params}`,
    { headers: { Authorization: `Bearer ${accessToken}` } },
  );
  if (!response.ok) {
    throw new Error("calendar_fetch_failed");
  }
  const json = await response.json() as {
    items?: Array<{
      id?: string;
      summary?: string;
      location?: string;
      htmlLink?: string;
      start?: { dateTime?: string; date?: string };
      end?: { dateTime?: string; date?: string };
    }>;
  };
  return (json.items ?? []).map((item) => ({
    id: item.id ?? "",
    summary: item.summary?.trim() || "(No title)",
    start: item.start?.dateTime ?? item.start?.date ?? null,
    end: item.end?.dateTime ?? item.end?.date ?? null,
    location: item.location ?? null,
    htmlLink: item.htmlLink ?? null,
  }));
}

export function formatEventsForPrompt(events: CalendarEvent[]): string {
  if (events.length === 0) return "The user has no events in the next 14 days.";
  return events
    .map((event) => {
      const when = event.start ?? "unknown time";
      const location = event.location ? ` at ${event.location}` : "";
      return `- ${when}: ${event.summary}${location}`;
    })
    .join("\n");
}
