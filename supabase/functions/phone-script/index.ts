import { handleCors, jsonResponse } from "../_shared/cors.ts";
import {
  buildPhoneScriptPrompt,
  extractJsonObject,
  parsePhoneScript,
} from "../_shared/guide.ts";
import {
  CHAT_RATE_LIMIT_PER_HOUR,
  normalizeLanguage,
  validateChatInput,
} from "../_shared/language.ts";
import { AuthError, requireUser } from "../_shared/supabase.ts";
import { completeChat } from "../_shared/xai.ts";

Deno.serve(async (req) => {
  const cors = handleCors(req);
  if (cors) return cors;
  if (req.method !== "POST") {
    return jsonResponse(req, { error: "method_not_allowed" }, 405);
  }

  try {
    const { user, supabase } = await requireUser(req);
    const payload = await req.json().catch(() => ({})) as {
      description?: unknown;
    };
    const validated = validateChatInput(payload.description);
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
      .select("language, display_name, state_code")
      .eq("user_id", user.id)
      .maybeSingle();
    const language = normalizeLanguage(profile?.language);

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
          content: buildPhoneScriptPrompt({
            language,
            description: validated.text,
            displayName: profile?.display_name,
            stateCode: profile?.state_code,
          }),
        },
        { role: "user", content: validated.text },
      ],
    });
    const script = parsePhoneScript(extractJsonObject(raw));

    return jsonResponse(req, {
      language,
      title: script.title,
      englishScript: script.englishScript,
      translation: script.translation,
      keyPhrases: script.keyPhrases,
      likelyQuestions: script.likelyQuestions,
      practiceTurns: script.practiceTurns,
      source: "grok",
    });
  } catch (error) {
    if (error instanceof AuthError) {
      return jsonResponse(req, { error: "unauthorized" }, 401);
    }
    console.error("phone-script failed", error);
    return jsonResponse(req, { error: "phone_script_failed" }, 500);
  }
});
