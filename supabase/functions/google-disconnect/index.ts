import { handleCors, jsonResponse } from "../_shared/cors.ts";
import { decryptSecret } from "../_shared/crypto.ts";
import { revokeGoogleToken } from "../_shared/google.ts";
import { AuthError, adminClient, requireUser } from "../_shared/supabase.ts";
import { loadGoogleConnection } from "../_shared/tokens.ts";

Deno.serve(async (req) => {
  const cors = handleCors(req);
  if (cors) return cors;
  if (req.method !== "POST") {
    return jsonResponse(req, { error: "method_not_allowed" }, 405);
  }

  try {
    const { user } = await requireUser(req);
    const admin = adminClient();
    const connection = await loadGoogleConnection(admin, user.id);
    if (connection) {
      const key = Deno.env.get("GOOGLE_TOKEN_ENC_KEY") ?? "";
      try {
        const refresh = await decryptSecret(connection.refresh_token_encrypted, key);
        await revokeGoogleToken(refresh);
      } catch {
        // Still delete the local row if revoke fails.
      }
      const { error } = await admin
        .from("google_connections")
        .delete()
        .eq("user_id", user.id);
      if (error) throw error;
    }
    return jsonResponse(req, { disconnected: true });
  } catch (error) {
    if (error instanceof AuthError) {
      return jsonResponse(req, { error: "unauthorized" }, 401);
    }
    console.error("google-disconnect failed", error);
    return jsonResponse(req, { error: "disconnect_failed" }, 500);
  }
});
