import { handleCors, jsonResponse } from "../_shared/cors.ts";
import { randomState, sha256Hex } from "../_shared/crypto.ts";
import { allowedReturnTo, DEFAULT_GOOGLE_SCOPES, googleConsentUrl } from "../_shared/google.ts";
import { AuthError, adminClient, requireUser } from "../_shared/supabase.ts";

Deno.serve(async (req) => {
  const cors = handleCors(req);
  if (cors) return cors;
  if (req.method !== "POST") {
    return jsonResponse(req, { error: "method_not_allowed" }, 405);
  }

  try {
    const { user } = await requireUser(req);
    const clientId = Deno.env.get("GOOGLE_CLIENT_ID")?.trim();
    if (!clientId) {
      return jsonResponse(req, { error: "google_unavailable" }, 503);
    }

    const payload = await req.json().catch(() => ({})) as { returnTo?: unknown };
    const returnTo = allowedReturnTo(payload.returnTo);

    const state = randomState();
    const nonce = randomState();
    const admin = adminClient();
    const { error } = await admin.from("google_oauth_states").insert({
      state_hash: await sha256Hex(state),
      user_id: user.id,
      user_id_hash: await sha256Hex(user.id),
      nonce_hash: await sha256Hex(nonce),
      scopes: DEFAULT_GOOGLE_SCOPES,
      return_to: returnTo,
      expires_at: new Date(Date.now() + 10 * 60 * 1000).toISOString(),
    });
    if (error) throw error;

    return jsonResponse(req, {
      url: googleConsentUrl({ clientId, state, scopes: DEFAULT_GOOGLE_SCOPES }),
      nonce,
    });
  } catch (error) {
    if (error instanceof AuthError) {
      return jsonResponse(req, { error: "unauthorized" }, 401);
    }
    console.error("google-oauth-start failed", error);
    return jsonResponse(req, { error: "oauth_start_failed" }, 500);
  }
});
