import { handleCors, jsonResponse } from "../_shared/cors.ts";
import { CALENDAR_READONLY_SCOPE, hasScope } from "../_shared/google.ts";
import { AuthError, adminClient, requireUser } from "../_shared/supabase.ts";
import {
  getValidAccessToken,
  loadGoogleConnection,
} from "../_shared/tokens.ts";
import { fetchUpcomingEvents } from "../_shared/google.ts";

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
    if (!connection || !hasScope(connection.scopes, CALENDAR_READONLY_SCOPE)) {
      return jsonResponse(req, {
        connected: false,
        email: null,
        events: [],
      });
    }

    try {
      const accessToken = await getValidAccessToken(admin, connection);
      const events = await fetchUpcomingEvents(accessToken);
      return jsonResponse(req, {
        connected: true,
        email: connection.google_email,
        events,
      });
    } catch (fetchError) {
      console.error("calendar-events fetch failed", fetchError);
      return jsonResponse(req, {
        connected: true,
        email: connection.google_email,
        events: [],
        error: "calendar_failed",
      });
    }
  } catch (error) {
    if (error instanceof AuthError) {
      return jsonResponse(req, { error: "unauthorized" }, 401);
    }
    console.error("calendar-events failed", error);
    return jsonResponse(req, { error: "calendar_failed" }, 500);
  }
});
