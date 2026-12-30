import type { SupabaseClient } from "npm:@supabase/supabase-js@2";

import { decryptSecret, encryptSecret } from "./crypto.ts";
import {
  detailGmailMessage,
  fetchGmailMessage,
  listGmailMessages,
  type GmailMessageDetail,
  type GmailMessageSummary,
} from "./gmail.ts";
import {
  CALENDAR_READONLY_SCOPE,
  fetchUpcomingEvents,
  GMAIL_READONLY_SCOPE,
  hasScope,
  refreshGoogleAccessToken,
  type CalendarEvent,
} from "./google.ts";

export type GoogleConnectionRow = {
  user_id: string;
  google_email: string | null;
  google_sub: string | null;
  scopes: string[] | null;
  refresh_token_encrypted: string;
  access_token_encrypted: string | null;
  access_token_expires_at: string | null;
};

function encKey(): string {
  const key = Deno.env.get("GOOGLE_TOKEN_ENC_KEY")?.trim();
  if (!key) throw new Error("missing_google_token_enc_key");
  return key;
}

export async function loadGoogleConnection(
  admin: SupabaseClient,
  userId: string,
): Promise<GoogleConnectionRow | null> {
  const { data, error } = await admin
    .from("google_connections")
    .select(
      "user_id, google_email, google_sub, scopes, refresh_token_encrypted, access_token_encrypted, access_token_expires_at",
    )
    .eq("user_id", userId)
    .maybeSingle();
  if (error) throw error;
  return data as GoogleConnectionRow | null;
}

export async function saveGoogleConnection(
  admin: SupabaseClient,
  row: {
    userId: string;
    email?: string | null;
    sub?: string | null;
    scopes: string[];
    refreshToken: string;
    accessToken: string;
    expiresAt: Date;
  },
): Promise<void> {
  const key = encKey();
  const { error } = await admin.from("google_connections").upsert({
    user_id: row.userId,
    google_email: row.email ?? null,
    google_sub: row.sub ?? null,
    scopes: row.scopes,
    refresh_token_encrypted: await encryptSecret(row.refreshToken, key),
    access_token_encrypted: await encryptSecret(row.accessToken, key),
    access_token_expires_at: row.expiresAt.toISOString(),
    updated_at: new Date().toISOString(),
  });
  if (error) throw error;
}

export async function getValidAccessToken(
  admin: SupabaseClient,
  connection: GoogleConnectionRow,
): Promise<string> {
  const key = encKey();
  const expiresAt = connection.access_token_expires_at
    ? Date.parse(connection.access_token_expires_at)
    : 0;
  if (
    connection.access_token_encrypted &&
    Number.isFinite(expiresAt) &&
    expiresAt - Date.now() > 60_000
  ) {
    return decryptSecret(connection.access_token_encrypted, key);
  }

  const refreshToken = await decryptSecret(connection.refresh_token_encrypted, key);
  const clientId = Deno.env.get("GOOGLE_CLIENT_ID") ?? "";
  const clientSecret = Deno.env.get("GOOGLE_CLIENT_SECRET") ?? "";
  const refreshed = await refreshGoogleAccessToken({
    refreshToken,
    clientId,
    clientSecret,
  });
  const accessToken = refreshed.access_token!;
  const expires = new Date(Date.now() + (refreshed.expires_in ?? 3600) * 1000);
  const { error } = await admin
    .from("google_connections")
    .update({
      access_token_encrypted: await encryptSecret(accessToken, key),
      access_token_expires_at: expires.toISOString(),
      updated_at: new Date().toISOString(),
    })
    .eq("user_id", connection.user_id);
  if (error) throw error;
  return accessToken;
}

export async function loadCalendarEventsForUser(
  admin: SupabaseClient,
  userId: string,
): Promise<CalendarEvent[] | null> {
  const connection = await loadGoogleConnection(admin, userId);
  if (!connection || !hasScope(connection.scopes, CALENDAR_READONLY_SCOPE)) {
    return null;
  }
  const accessToken = await getValidAccessToken(admin, connection);
  return fetchUpcomingEvents(accessToken);
}

export async function loadGmailConnection(
  admin: SupabaseClient,
  userId: string,
): Promise<GoogleConnectionRow | null> {
  const connection = await loadGoogleConnection(admin, userId);
  if (!connection || !hasScope(connection.scopes, GMAIL_READONLY_SCOPE)) {
    return null;
  }
  return connection;
}

export async function loadGmailMessagesForUser(
  admin: SupabaseClient,
  userId: string,
  query = "",
): Promise<GmailMessageSummary[] | null> {
  const connection = await loadGmailConnection(admin, userId);
  if (!connection) return null;
  const accessToken = await getValidAccessToken(admin, connection);
  return listGmailMessages(accessToken, query);
}

export async function loadGmailMessageForUser(
  admin: SupabaseClient,
  userId: string,
  messageId: string,
): Promise<GmailMessageDetail | null> {
  const connection = await loadGmailConnection(admin, userId);
  if (!connection) return null;
  const accessToken = await getValidAccessToken(admin, connection);
  const message = await fetchGmailMessage(accessToken, messageId, "full");
  return detailGmailMessage(message);
}
