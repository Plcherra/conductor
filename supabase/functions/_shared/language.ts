export const MAX_CHAT_INPUT_LENGTH = 4000;
export const CHAT_RATE_LIMIT_PER_HOUR = 40;
export const CHAT_HISTORY_LIMIT = 20;

export function normalizeLanguage(value: string | null | undefined): "pt" | "es" | "en" {
  const code = (value ?? "").trim().toLowerCase();
  if (code === "es" || code.startsWith("es-")) return "es";
  if (code === "en" || code.startsWith("en-")) return "en";
  return "pt";
}

export function languageName(language: "pt" | "es" | "en"): string {
  if (language === "es") return "Spanish";
  if (language === "en") return "English";
  return "Portuguese";
}

export function validateChatInput(message: unknown): { ok: true; text: string } | { ok: false; error: string } {
  if (typeof message !== "string") {
    return { ok: false, error: "invalid_message" };
  }
  const text = message.trim();
  if (!text) return { ok: false, error: "empty_message" };
  if (text.length > MAX_CHAT_INPUT_LENGTH) {
    return { ok: false, error: "message_too_long" };
  }
  return { ok: true, text };
}
