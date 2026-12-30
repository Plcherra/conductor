import { corsResponse } from "../_shared/cors.ts";
import { decryptSecret, sha256Hex } from "../_shared/crypto.ts";
import {
  appRedirectUrl,
  exchangeGoogleCode,
  fetchGoogleEmail,
  mergeScopes,
} from "../_shared/google.ts";
import { adminClient } from "../_shared/supabase.ts";
import { loadGoogleConnection, saveGoogleConnection } from "../_shared/tokens.ts";

function redirect(flag: "connected" | "error"): Response {
  return corsResponse(
    new Request("https://helloelpis.com"),
    null,
    {
      status: 302,
      headers: { Location: appRedirectUrl(flag) },
    },
  );
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return redirect("error");
  }
  if (req.method !== "GET") {
    return redirect("error");
  }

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
      .select("user_id, scopes")
      .maybeSingle();
    if (stateError || !stored) {
      return redirect("error");
    }

    const clientId = Deno.env.get("GOOGLE_CLIENT_ID")?.trim() ?? "";
    const clientSecret = Deno.env.get("GOOGLE_CLIENT_SECRET")?.trim() ?? "";
    if (!clientId || !clientSecret) {
      return redirect("error");
    }

    const tokens = await exchangeGoogleCode({
      code,
      clientId,
      clientSecret,
    });
    const existing = await loadGoogleConnection(admin, stored.user_id);
    let refreshToken = tokens.refresh_token ?? "";
    if (!refreshToken && existing) {
      const key = Deno.env.get("GOOGLE_TOKEN_ENC_KEY") ?? "";
      refreshToken = await decryptSecret(existing.refresh_token_encrypted, key);
    }
    if (!refreshToken || !tokens.access_token) {
      return redirect("error");
    }

    const profile = await fetchGoogleEmail(tokens.access_token);
    const granted = (tokens.scope ?? "")
      .split(/\s+/)
      .map((item) => item.trim())
      .filter(Boolean);
    const scopes = mergeScopes(existing?.scopes, granted.length ? granted : stored.scopes);
    const expiresAt = new Date(Date.now() + (tokens.expires_in ?? 3600) * 1000);

    await saveGoogleConnection(admin, {
      userId: stored.user_id,
      email: profile.email ?? existing?.google_email,
      sub: profile.sub ?? existing?.google_sub,
      scopes,
      refreshToken,
      accessToken: tokens.access_token,
      expiresAt,
    });

    return redirect("connected");
  } catch (error) {
    console.error("google-oauth-callback failed", error);
    return redirect("error");
  }
});
