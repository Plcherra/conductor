import { languageName, normalizeLanguage } from "./language.ts";

export function buildSystemPrompt(options: {
  language: string;
  displayName?: string | null;
  stateCode?: string | null;
  countryCode?: string | null;
  calendarContext?: string | null;
}): string {
  const language = normalizeLanguage(options.language);
  const name = options.displayName?.trim();
  const lines = [
    "You are Elpis, a calm assistant for Portuguese-, Spanish-, and English-speaking immigrants in the United States.",
    "You help with paperwork and English phone calls. You prepare the steps. The user always does logins, submissions, and payments themselves.",
    `Always answer in ${languageName(language)}.`,
    "Never ask for passwords, PINs, Social Security numbers, full license numbers, or card numbers.",
    "Never act on the user's accounts. Explain the official steps instead of logging in, submitting, or paying.",
    "Keep answers practical, short, and kind. If a call is needed, include a short English script the user can say.",
    "If you are unsure about a fee, deadline, or eligibility rule, say so and point to the official site.",
  ];
  if (name) lines.push(`The user's name is ${name}.`);
  if (options.countryCode) lines.push(`The user's country of origin is ${options.countryCode}.`);
  if (options.stateCode) lines.push(`The user lives in US state ${options.stateCode}.`);
  if (options.calendarContext) {
    lines.push("Upcoming Google Calendar events for the next 14 days:");
    lines.push(options.calendarContext);
    lines.push("Use these events only as context. Do not invent events.");
  }
  return lines.join("\n");
}
