import { handleCors, jsonResponse } from "../_shared/cors.ts";
import { sha256Hex } from "../_shared/crypto.ts";
import { AuthError, adminClient, requireUser } from "../_shared/supabase.ts";

Deno.serve(async (req) => {
  const cors = handleCors(req);
  if (cors) return cors;
  if (req.method !== "POST") {
    return jsonResponse(req, { error: "method_not_allowed" }, 405);
  }

  try {
    const { user } = await requireUser(req);
    const payload = await req.json().catch(() => ({})) as {
      ticket?: unknown;
      nonce?: unknown;
    };
    const ticket = typeof payload.ticket === "string" ? payload.ticket.trim() : "";
    const nonce = typeof payload.nonce === "string" ? payload.nonce.trim() : "";
    if (!ticket || !nonce) {
      return jsonResponse(req, { error: "oauth_complete_failed" }, 400);
    }

    const admin = adminClient();
    const ticketHash = await sha256Hex(ticket);
    const { data: pending, error } = await admin
      .from("google_oauth_pending")
      .select(
        "ticket_hash, user_id, nonce_hash, google_email, google_sub, scopes, refresh_token_encrypted, access_token_encrypted, access_token_expires_at, expires_at",
      )
      .eq("ticket_hash", ticketHash)
      .maybeSingle();
    if (error) throw error;
    if (!pending || Date.parse(pending.expires_at) <= Date.now()) {
      return jsonResponse(req, { error: "oauth_complete_failed" }, 400);
    }

    const nonceMatches = pending.nonce_hash === await sha256Hex(nonce);
    const userMatches = pending.user_id === user.id;
    await admin.from("google_oauth_pending").delete().eq("ticket_hash", ticketHash);
    if (!nonceMatches || !userMatches) {
      return jsonResponse(req, { error: "oauth_complete_failed" }, 403);
    }

    const { error: saveError } = await admin.from("google_connections").upsert({
      user_id: user.id,
      google_email: pending.google_email,
      google_sub: pending.google_sub,
      scopes: pending.scopes,
      refresh_token_encrypted: pending.refresh_token_encrypted,
      access_token_encrypted: pending.access_token_encrypted,
      access_token_expires_at: pending.access_token_expires_at,
      updated_at: new Date().toISOString(),
    });
    if (saveError) throw saveError;

    return jsonResponse(req, { connected: true });
  } catch (error) {
    if (error instanceof AuthError) {
      return jsonResponse(req, { error: "unauthorized" }, 401);
    }
    console.error("google-oauth-complete failed", error);
    return jsonResponse(req, { error: "oauth_complete_failed" }, 500);
  }
});
