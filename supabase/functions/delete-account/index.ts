import { handleCors, jsonResponse } from "../_shared/cors.ts";
import { decryptSecret } from "../_shared/crypto.ts";
import { revokeGoogleToken } from "../_shared/google.ts";
import { AuthError, adminClient, requireUser } from "../_shared/supabase.ts";
import { loadGoogleConnection } from "../_shared/tokens.ts";

const USER_TABLES = [
  "messages",
  "conversations",
  "profiles",
  "service_sessions",
  "linked_accounts",
  "google_connections",
  "google_oauth_states",
  "google_oauth_pending",
  "chat_rate_events",
] as const;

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
        // Continue deleting even if Google revoke fails.
      }
    }

    for (const table of USER_TABLES) {
      const { error } = await admin.from(table).delete().eq("user_id", user.id);
      if (error) throw error;
    }

    const { error: deleteError } = await admin.auth.admin.deleteUser(user.id);
    if (deleteError) throw deleteError;

    return jsonResponse(req, { deleted: true });
  } catch (error) {
    if (error instanceof AuthError) {
      return jsonResponse(req, { error: "unauthorized" }, 401);
    }
    console.error("delete-account failed", error);
    return jsonResponse(req, { error: "delete_failed" }, 500);
  }
});
