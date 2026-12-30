import { handleCors, jsonResponse } from "../_shared/cors.ts";
import {
  detailGmailMessage,
  fetchGmailMessage,
  isGmailMessageId,
  listGmailMessages,
  sanitizeGmailQuery,
} from "../_shared/gmail.ts";
import { GMAIL_READONLY_SCOPE, hasScope } from "../_shared/google.ts";
import { AuthError, adminClient, requireUser } from "../_shared/supabase.ts";
import {
  getValidAccessToken,
  loadGoogleConnection,
} from "../_shared/tokens.ts";

Deno.serve(async (req) => {
  const cors = handleCors(req);
  if (cors) return cors;
  if (req.method !== "GET" && req.method !== "POST") {
    return jsonResponse(req, { error: "method_not_allowed" }, 405);
  }

  try {
    const { user } = await requireUser(req);
    const admin = adminClient();
    const connection = await loadGoogleConnection(admin, user.id);
    const connected = Boolean(connection);
    const granted = Boolean(
      connection && hasScope(connection.scopes, GMAIL_READONLY_SCOPE),
    );

    if (!connection || !granted) {
      return jsonResponse(req, {
        connected,
        granted: false,
        email: connection?.google_email ?? null,
        messages: [],
      });
    }

    const payload = req.method === "POST"
      ? await req.json().catch(() => ({})) as { q?: unknown; id?: unknown }
      : {
        q: new URL(req.url).searchParams.get("q"),
        id: new URL(req.url).searchParams.get("id"),
      };
    const query = sanitizeGmailQuery(payload.q);
    const messageId = typeof payload.id === "string" ? payload.id.trim() : "";

    try {
      const accessToken = await getValidAccessToken(admin, connection);
      if (messageId) {
        if (!isGmailMessageId(messageId)) {
          return jsonResponse(req, { error: "invalid_message" }, 400);
        }
        const detail = detailGmailMessage(
          await fetchGmailMessage(accessToken, messageId, "full"),
        );
        return jsonResponse(req, {
          connected: true,
          granted: true,
          email: connection.google_email,
          message: detail,
        });
      }

      const messages = await listGmailMessages(accessToken, query);
      return jsonResponse(req, {
        connected: true,
        granted: true,
        email: connection.google_email,
        messages,
      });
    } catch (fetchError) {
      console.error("gmail-messages fetch failed", fetchError);
      return jsonResponse(req, {
        connected: true,
        granted: true,
        email: connection.google_email,
        messages: [],
        error: "gmail_failed",
      });
    }
  } catch (error) {
    if (error instanceof AuthError) {
      return jsonResponse(req, { error: "unauthorized" }, 401);
    }
    console.error("gmail-messages failed", error);
    return jsonResponse(req, { error: "gmail_failed" }, 500);
  }
});
