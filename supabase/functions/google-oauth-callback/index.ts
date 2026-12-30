import { corsResponse } from "../_shared/cors.ts";
import { decryptSecret, encryptSecret, randomState, sha256Hex } from "../_shared/crypto.ts";
import {
  appRedirectUrl,
  exchangeGoogleCode,
  fetchGoogleEmail,
  mergeScopes,
} from "../_shared/google.ts";
import { adminClient } from "../_shared/supabase.ts";
import { loadGoogleConnection } from "../_shared/tokens.ts";

function redirect(
  flag: "pending" | "error",
  ticket?: string,
  returnTo?: string | null,
): Response {
  return corsResponse(
    new Request("https://helloelpis.com"),
    null,
    {
      status: 302,
      headers: { Location: appRedirectUrl(flag, ticket, returnTo) },
    },
  );
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS" || req.method !== "GET") {
    return redirect("error");
  }

  let returnTo: string | null = null;
  try {
    const url = new URL(req.url);
    const errorParam = url.searchParams.get("error");
    const code = url.searchParams.get("code");
    const state = url.searchParams.get("state");
    if (errorParam || !code || !state) {
      return redirect("error");
    }

    const admin = adminClient();
    const stateHash = await sha256Hex(state);
    const now = new Date().toISOString();
    const { data: stored, error: stateError } = await admin
      .from("google_oauth_states")
      .update({ used_at: now })
      .eq("state_hash", stateHash)
      .is("used_at", null)
      .gt("expires_at", now)
      .select("user_id, user_id_hash, nonce_hash, scopes, return_to")
      .maybeSingle();
    if (stateError || !stored?.nonce_hash || !stored.user_id_hash) {
      return redirect("error");
    }
    returnTo = stored.return_to ?? null;
    if (stored.user_id_hash !== await sha256Hex(stored.user_id)) {
      return redirect("error", undefined, returnTo);
    }

    const clientId = Deno.env.get("GOOGLE_CLIENT_ID")?.trim() ?? "";
    const clientSecret = Deno.env.get("GOOGLE_CLIENT_SECRET")?.trim() ?? "";
    const encKey = Deno.env.get("GOOGLE_TOKEN_ENC_KEY")?.trim() ?? "";
    if (!clientId || !clientSecret || !encKey) {
      return redirect("error", undefined, returnTo);
    }

    const tokens = await exchangeGoogleCode({
      code,
      clientId,
      clientSecret,
    });
    const existing = await loadGoogleConnection(admin, stored.user_id);
    let refreshToken = tokens.refresh_token ?? "";
    if (!refreshToken && existing) {
      refreshToken = await decryptSecret(existing.refresh_token_encrypted, encKey);
    }
    if (!refreshToken || !tokens.access_token) {
      return redirect("error", undefined, returnTo);
    }

    const profile = await fetchGoogleEmail(tokens.access_token);
    const granted = (tokens.scope ?? "")
      .split(/\s+/)
      .map((item) => item.trim())
      .filter(Boolean);
    const scopes = mergeScopes(existing?.scopes, granted.length ? granted : stored.scopes);
    const expiresAt = new Date(Date.now() + (tokens.expires_in ?? 3600) * 1000);
    const ticket = randomState();

    const { error: pendingError } = await admin.from("google_oauth_pending").insert({
      ticket_hash: await sha256Hex(ticket),
      user_id: stored.user_id,
      nonce_hash: stored.nonce_hash,
      google_email: profile.email ?? existing?.google_email ?? null,
      google_sub: profile.sub ?? existing?.google_sub ?? null,
      scopes,
      refresh_token_encrypted: await encryptSecret(refreshToken, encKey),
      access_token_encrypted: await encryptSecret(tokens.access_token, encKey),
      access_token_expires_at: expiresAt.toISOString(),
      expires_at: new Date(Date.now() + 10 * 60 * 1000).toISOString(),
    });
    if (pendingError) throw pendingError;

    return redirect("pending", ticket, returnTo);
  } catch (error) {
    console.error("google-oauth-callback failed", error);
    return redirect("error", undefined, returnTo);
  }
});
