import { handleCors, jsonResponse } from "../_shared/cors.ts";
import {
  formatGmailDetailForPrompt,
  formatGmailForPrompt,
  isGmailMessageId,
} from "../_shared/gmail.ts";
import {
  CHAT_HISTORY_LIMIT,
  normalizeLanguage,
  validateChatInput,
} from "../_shared/language.ts";
import { formatEventsForPrompt } from "../_shared/google.ts";
import { formatTaskPlanForPrompt } from "../_shared/guide.ts";
import { buildSystemPrompt } from "../_shared/prompt.ts";
import { AuthError, adminClient, requireUser } from "../_shared/supabase.ts";
import {
  loadCalendarEventsForUser,
  loadGmailMessageForUser,
  loadGmailMessagesForUser,
} from "../_shared/tokens.ts";
import { completeChat, type ChatTurn } from "../_shared/xai.ts";

function newId(prefix: string): string {
  return `${prefix}-${crypto.randomUUID()}`;
}

function readId(value: unknown, prefix: string): string {
  return typeof value === "string" && value.trim() ? value.trim() : newId(prefix);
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
      assistantMessageId?: unknown;
      title?: unknown;
      gmailMessageId?: unknown;
      taskPlanId?: unknown;
    };
    const validated = validateChatInput(payload.message);
    if (!validated.ok) {
      return jsonResponse(req, { error: validated.error }, 400);
    }

    const conversationId = readId(payload.conversationId, "c");
    const userMessageId = readId(payload.userMessageId, "m");
    const assistantMessageId = readId(payload.assistantMessageId, "m");
    const gmailMessageId = isGmailMessageId(payload.gmailMessageId)
      ? payload.gmailMessageId.trim()
      : "";
    const taskPlanId =
      typeof payload.taskPlanId === "string" && payload.taskPlanId.trim()
        ? payload.taskPlanId.trim()
        : "";

    const { data: existingUserMessage } = await supabase
      .from("messages")
      .select("id")
      .eq("id", userMessageId)
      .maybeSingle();
    if (existingUserMessage) {
      return jsonResponse(req, { error: "duplicate_message" }, 409);
    }

    const { data: reserved, error: rateError } = await adminClient().rpc(
      "reserve_chat_rate",
      { p_user_id: user.id },
    );
    if (rateError) throw rateError;
    if (reserved !== true) {
      return jsonResponse(req, { error: "rate_limited" }, 429);
    }

    const { data: profile } = await supabase
      .from("profiles")
      .select("language, display_name, state_code, country_code")
      .eq("user_id", user.id)
      .maybeSingle();
    const language = normalizeLanguage(profile?.language);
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
      const { error: conversationError } = await supabase.from("conversations").upsert({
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

    let gmailContext: string | null = null;
    let gmailMessageContext: string | null = null;
    try {
      const admin = adminClient();
      const recent = await loadGmailMessagesForUser(admin, user.id);
      if (recent) gmailContext = formatGmailForPrompt(recent);
      if (gmailMessageId) {
        const detail = await loadGmailMessageForUser(admin, user.id, gmailMessageId);
        if (detail) gmailMessageContext = formatGmailDetailForPrompt(detail);
      }
    } catch {
      // Chat still works if Gmail is disconnected or the fetch fails.
    }

    let taskContext: string | null = null;
    try {
      let planQuery = supabase
        .from("task_plans")
        .select(
          "title, goal, summary, topic, checklist, documents, official_links, deadlines, locations, checked_step_ids",
        );
      planQuery = taskPlanId
        ? planQuery.eq("id", taskPlanId)
        : planQuery.eq("conversation_id", conversationId);
      const { data: plan } = await planQuery
        .order("updated_at", { ascending: false })
        .limit(1)
        .maybeSingle();
      if (plan) taskContext = formatTaskPlanForPrompt(plan);
    } catch {
      taskContext = null;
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
          gmailContext,
          gmailMessageContext,
          taskContext,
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
    const now = new Date().toISOString();

    const { error: userInsertError } = await supabase.from("messages").upsert({
      id: userMessageId,
      conversation_id: conversationId,
      user_id: user.id,
      role: "user",
      body: validated.text,
      payload: { language },
      created_at: now,
    }, { onConflict: "id", ignoreDuplicates: true });
    if (userInsertError) throw userInsertError;

    const { error: assistantInsertError } = await supabase.from("messages").upsert({
      id: assistantMessageId,
      conversation_id: conversationId,
      user_id: user.id,
      role: "assistant",
      body: reply,
      payload: { language, source: "grok" },
      created_at: new Date().toISOString(),
    }, { onConflict: "id", ignoreDuplicates: true });
    if (assistantInsertError) throw assistantInsertError;

    await supabase
      .from("conversations")
      .update({
        language,
        updated_at: new Date().toISOString(),
        title: existingConversation?.title ?? title,
      })
      .eq("id", conversationId);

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
