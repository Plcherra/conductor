import { handleCors, jsonResponse } from "../_shared/cors.ts";
import {
  CHAT_HISTORY_LIMIT,
  CHAT_RATE_LIMIT_PER_HOUR,
  normalizeLanguage,
  validateChatInput,
} from "../_shared/language.ts";
import { formatEventsForPrompt } from "../_shared/google.ts";
import { buildSystemPrompt } from "../_shared/prompt.ts";
import { AuthError, adminClient, requireUser } from "../_shared/supabase.ts";
import { loadCalendarEventsForUser } from "../_shared/tokens.ts";
import { completeChat, type ChatTurn } from "../_shared/xai.ts";

function newId(prefix: string): string {
  return `${prefix}-${crypto.randomUUID()}`;
}

Deno.serve(async (req) => {
  const cors = handleCors(req);
  if (cors) return cors;
  if (req.method !== "POST") {
    return jsonResponse(req, { error: "method_not_allowed" }, 405);
  }

  try {
    const { user, supabase } = await requireUser(req);
    const payload = await req.json().catch(() => ({})) as {
      message?: unknown;
      conversationId?: unknown;
      userMessageId?: unknown;
      title?: unknown;
    };
    const validated = validateChatInput(payload.message);
    if (!validated.ok) {
      return jsonResponse(req, { error: validated.error }, 400);
    }

    const hourAgo = new Date(Date.now() - 60 * 60 * 1000).toISOString();
    const { count, error: rateError } = await supabase
      .from("chat_rate_events")
      .select("id", { count: "exact", head: true })
      .eq("user_id", user.id)
      .gte("created_at", hourAgo);
    if (rateError) throw rateError;
    if ((count ?? 0) >= CHAT_RATE_LIMIT_PER_HOUR) {
      return jsonResponse(req, { error: "rate_limited" }, 429);
    }

    const { data: profile } = await supabase
      .from("profiles")
      .select("language, display_name, state_code, country_code")
      .eq("user_id", user.id)
      .maybeSingle();
    const language = normalizeLanguage(profile?.language);

    const conversationId =
      typeof payload.conversationId === "string" && payload.conversationId.trim()
        ? payload.conversationId.trim()
        : newId("c");
    const userMessageId =
      typeof payload.userMessageId === "string" && payload.userMessageId.trim()
        ? payload.userMessageId.trim()
        : newId("m");
    const title =
      typeof payload.title === "string" && payload.title.trim()
        ? payload.title.trim().slice(0, 180)
        : validated.text.slice(0, 180);

    const { data: existingConversation } = await supabase
      .from("conversations")
      .select("id, title")
      .eq("id", conversationId)
      .maybeSingle();

    if (!existingConversation) {
      const { error: conversationError } = await supabase.from("conversations").insert({
        id: conversationId,
        user_id: user.id,
        title,
        language,
        updated_at: new Date().toISOString(),
      });
      if (conversationError) throw conversationError;
    }

    const { data: historyRows, error: historyError } = await supabase
      .from("messages")
      .select("role, body, created_at")
      .eq("conversation_id", conversationId)
      .order("created_at", { ascending: false })
      .limit(CHAT_HISTORY_LIMIT);
    if (historyError) throw historyError;

    let calendarContext: string | null = null;
    try {
      const events = await loadCalendarEventsForUser(adminClient(), user.id);
      if (events) calendarContext = formatEventsForPrompt(events);
    } catch {
      calendarContext = null;
    }

    const history = [...(historyRows ?? [])].reverse();
    const messages: ChatTurn[] = [
      {
        role: "system",
        content: buildSystemPrompt({
          language,
          displayName: profile?.display_name,
          stateCode: profile?.state_code,
          countryCode: profile?.country_code,
          calendarContext,
        }),
      },
      ...history.map((row) => ({
        role: row.role === "assistant" ? "assistant" as const : "user" as const,
        content: String(row.body ?? ""),
      })),
      { role: "user", content: validated.text },
    ];

    const apiKey = Deno.env.get("XAI_API_KEY")?.trim();
    if (!apiKey) {
      return jsonResponse(req, { error: "chat_unavailable" }, 503);
    }

    const reply = await completeChat({ apiKey, messages });
    const assistantMessageId = newId("m");
    const now = new Date().toISOString();

    const { error: userInsertError } = await supabase.from("messages").insert({
      id: userMessageId,
      conversation_id: conversationId,
      user_id: user.id,
      role: "user",
      body: validated.text,
      payload: { language },
      created_at: now,
    });
    if (userInsertError) throw userInsertError;

    const { error: assistantInsertError } = await supabase.from("messages").insert({
      id: assistantMessageId,
      conversation_id: conversationId,
      user_id: user.id,
      role: "assistant",
      body: reply,
      payload: { language, source: "grok" },
      created_at: new Date().toISOString(),
    });
    if (assistantInsertError) throw assistantInsertError;

    await supabase
      .from("conversations")
      .update({
        language,
        updated_at: new Date().toISOString(),
        title: existingConversation?.title ?? title,
      })
      .eq("id", conversationId);

    await supabase.from("chat_rate_events").insert({ user_id: user.id });

    return jsonResponse(req, {
      language,
      intent: "general_help",
      reply,
      nextSteps: [],
      suggestions: [],
      source: "grok",
      conversationId,
      userMessageId,
      assistantMessageId,
    });
  } catch (error) {
    if (error instanceof AuthError) {
      return jsonResponse(req, { error: "unauthorized" }, 401);
    }
    console.error("chat failed", error);
    return jsonResponse(req, { error: "chat_failed" }, 500);
  }
});
