import { handleCors, jsonResponse } from "../_shared/cors.ts";
import {
  buildTaskPlanPrompt,
  extractJsonObject,
  parseTaskPlan,
} from "../_shared/guide.ts";
import {
  CHAT_RATE_LIMIT_PER_HOUR,
  normalizeLanguage,
  validateChatInput,
} from "../_shared/language.ts";
import { AuthError, requireUser } from "../_shared/supabase.ts";
import { completeChat } from "../_shared/xai.ts";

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
      goal?: unknown;
      conversationId?: unknown;
      planId?: unknown;
    };
    const validated = validateChatInput(payload.goal);
    if (!validated.ok) {
      return jsonResponse(req, { error: validated.error }, 400);
    }

    const { data: reserved, error: rateError } = await supabase.rpc(
      "reserve_chat_rate",
      { p_limit: CHAT_RATE_LIMIT_PER_HOUR },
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
    const planId = readId(payload.planId, "t");
    const conversationId =
      typeof payload.conversationId === "string" && payload.conversationId.trim()
        ? payload.conversationId.trim()
        : null;

    const apiKey = Deno.env.get("XAI_API_KEY")?.trim();
    if (!apiKey) {
      return jsonResponse(req, { error: "chat_unavailable" }, 503);
    }

    const raw = await completeChat({
      apiKey,
      json: true,
      messages: [
        {
          role: "system",
          content: buildTaskPlanPrompt({
            language,
            goal: validated.text,
            displayName: profile?.display_name,
            stateCode: profile?.state_code,
            countryCode: profile?.country_code,
          }),
        },
        { role: "user", content: validated.text },
      ],
    });
    const plan = parseTaskPlan(extractJsonObject(raw), validated.text);
    const now = new Date().toISOString();

    const { data: existing } = await supabase
      .from("task_plans")
      .select("id, checked_step_ids")
      .eq("id", planId)
      .maybeSingle();

    const row = {
      id: planId,
      user_id: user.id,
      conversation_id: conversationId,
      goal: validated.text,
      language,
      title: plan.title,
      summary: plan.summary,
      topic: plan.topic,
      checklist: plan.steps,
      documents: plan.documents,
      official_links: plan.officialLinks,
      deadlines: plan.deadlines,
      locations: plan.locations,
      checked_step_ids: existing?.checked_step_ids ?? [],
      updated_at: now,
    };

    const { error: upsertError } = await supabase.from("task_plans").upsert(row);
    if (upsertError) throw upsertError;

    return jsonResponse(req, {
      id: planId,
      conversationId,
      goal: validated.text,
      language,
      title: plan.title,
      summary: plan.summary,
      topic: plan.topic,
      steps: plan.steps,
      documents: plan.documents,
      officialLinks: plan.officialLinks,
      deadlines: plan.deadlines,
      locations: plan.locations,
      checkedStepIds: existing?.checked_step_ids ?? [],
      source: "grok",
    });
  } catch (error) {
    if (error instanceof AuthError) {
      return jsonResponse(req, { error: "unauthorized" }, 401);
    }
    console.error("task-plan failed", error);
    return jsonResponse(req, { error: "task_plan_failed" }, 500);
  }
});
