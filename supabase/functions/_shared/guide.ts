import { languageName, normalizeLanguage } from "./language.ts";

export const TASK_TOPICS = [
  "general",
  "immigration",
  "health",
  "dmv",
  "benefits",
] as const;

export type TaskTopic = (typeof TASK_TOPICS)[number];

export type TaskStep = {
  id: string;
  title: string;
  detail: string;
  where: string;
  deadline: string;
};

export type OfficialLink = {
  label: string;
  url: string;
};

export type TaskPlanPayload = {
  title: string;
  summary: string;
  topic: TaskTopic;
  steps: TaskStep[];
  documents: string[];
  officialLinks: OfficialLink[];
  deadlines: string[];
  locations: string[];
};

export type PhonePhrase = {
  english: string;
  translation: string;
};

export type PhoneQuestion = {
  question: string;
  answerEnglish: string;
  answerTranslation: string;
};

export type PhoneTurn = {
  speaker: "them" | "you";
  english: string;
  translation: string;
};

export type PhoneScriptPayload = {
  title: string;
  englishScript: string;
  translation: string;
  keyPhrases: PhonePhrase[];
  likelyQuestions: PhoneQuestion[];
  practiceTurns: PhoneTurn[];
};

const IMMIGRATION_MARKERS =
  /\b(uscis|imigra|inmigra|immigra|green card|visto|visa|asilo|asylum|daca|tps|citizenship|cidadania|ciudadan[ií]a|receipt number|n[uú]mero do recibo)\b/i;

export function detectTaskTopic(goal: string, hinted?: string | null): TaskTopic {
  const hint = (hinted ?? "").trim().toLowerCase();
  if ((TASK_TOPICS as readonly string[]).includes(hint)) {
    return hint as TaskTopic;
  }
  const text = goal.toLowerCase();
  if (IMMIGRATION_MARKERS.test(text)) return "immigration";
  if (/\b(rmv|dmv|placa|plate|carteira|licen[cs]e|motorista)\b/i.test(text)) {
    return "dmv";
  }
  if (/\b(masshealth|medicaid|clinic|cl[ií]nica|mychart|hospital)\b/i.test(text)) {
    return "health";
  }
  if (/\b(ssa|social security|irs|benefit|benef[ií]cio)\b/i.test(text)) {
    return "benefits";
  }
  return "general";
}

export function isImmigrationTopic(topic: string, goal = ""): boolean {
  return topic === "immigration" || detectTaskTopic(goal) === "immigration";
}

export function extractJsonObject(raw: string): unknown {
  const trimmed = raw.trim();
  const fenced = trimmed.match(/```(?:json)?\s*([\s\S]*?)```/i);
  const candidate = (fenced?.[1] ?? trimmed).trim();
  const start = candidate.indexOf("{");
  const end = candidate.lastIndexOf("}");
  if (start < 0 || end <= start) {
    throw new Error("invalid_json");
  }
  return JSON.parse(candidate.slice(start, end + 1));
}

export function sanitizeHttpsUrl(value: unknown): string | null {
  if (typeof value !== "string") return null;
  try {
    const url = new URL(value.trim());
    if (url.protocol !== "https:") return null;
    if (!url.hostname.includes(".")) return null;
    return url.toString();
  } catch {
    return null;
  }
}

function asText(value: unknown, max = 400): string {
  if (typeof value !== "string") return "";
  return value.trim().slice(0, max);
}

function asStringList(value: unknown, maxItems = 12, maxLen = 240): string[] {
  if (!Array.isArray(value)) return [];
  return value
    .map((item) => asText(item, maxLen))
    .filter((item) => item.length > 0)
    .slice(0, maxItems);
}

export function parseTaskPlan(raw: unknown, goal: string): TaskPlanPayload {
  const data = raw && typeof raw === "object" ? raw as Record<string, unknown> : {};
  const stepsRaw = Array.isArray(data.steps) ? data.steps : [];
  const steps: TaskStep[] = [];
  for (const [index, item] of stepsRaw.entries()) {
    if (!item || typeof item !== "object") continue;
    const row = item as Record<string, unknown>;
    const title = asText(row.title, 180);
    if (!title) continue;
    steps.push({
      id: asText(row.id, 40) || `s${index + 1}`,
      title,
      detail: asText(row.detail, 500),
      where: asText(row.where, 180),
      deadline: asText(row.deadline, 120),
    });
    if (steps.length >= 12) break;
  }
  if (steps.length === 0) {
    throw new Error("empty_checklist");
  }

  const links: OfficialLink[] = [];
  const linksRaw = Array.isArray(data.officialLinks)
    ? data.officialLinks
    : Array.isArray(data.official_links)
    ? data.official_links
    : [];
  for (const item of linksRaw) {
    if (!item || typeof item !== "object") continue;
    const row = item as Record<string, unknown>;
    const url = sanitizeHttpsUrl(row.url);
    const label = asText(row.label, 80) || (url ? new URL(url).hostname : "");
    if (!url || !label) continue;
    links.push({ label, url });
    if (links.length >= 8) break;
  }

  return {
    title: asText(data.title, 120) || goal.slice(0, 120),
    summary: asText(data.summary, 600),
    topic: detectTaskTopic(goal, asText(data.topic, 40)),
    steps,
    documents: asStringList(data.documents),
    officialLinks: links,
    deadlines: asStringList(data.deadlines, 8, 180),
    locations: asStringList(data.locations, 8, 180),
  };
}

export function parsePhoneScript(raw: unknown): PhoneScriptPayload {
  const data = raw && typeof raw === "object" ? raw as Record<string, unknown> : {};
  const englishScript = asText(data.englishScript ?? data.english_script, 1200);
  if (!englishScript) throw new Error("empty_script");

  const phrases: PhonePhrase[] = [];
  const phrasesRaw = Array.isArray(data.keyPhrases)
    ? data.keyPhrases
    : Array.isArray(data.key_phrases)
    ? data.key_phrases
    : [];
  for (const item of phrasesRaw) {
    if (!item || typeof item !== "object") continue;
    const row = item as Record<string, unknown>;
    const english = asText(row.english, 240);
    if (!english) continue;
    phrases.push({
      english,
      translation: asText(row.translation, 240),
    });
    if (phrases.length >= 10) break;
  }

  const questions: PhoneQuestion[] = [];
  const questionsRaw = Array.isArray(data.likelyQuestions)
    ? data.likelyQuestions
    : Array.isArray(data.likely_questions)
    ? data.likely_questions
    : [];
  for (const item of questionsRaw) {
    if (!item || typeof item !== "object") continue;
    const row = item as Record<string, unknown>;
    const question = asText(row.question, 240);
    if (!question) continue;
    questions.push({
      question,
      answerEnglish: asText(row.answerEnglish ?? row.answer_english, 300),
      answerTranslation: asText(
        row.answerTranslation ?? row.answer_translation,
        300,
      ),
    });
    if (questions.length >= 8) break;
  }

  const turns: PhoneTurn[] = [];
  const turnsRaw = Array.isArray(data.practiceTurns)
    ? data.practiceTurns
    : Array.isArray(data.practice_turns)
    ? data.practice_turns
    : [];
  for (const item of turnsRaw) {
    if (!item || typeof item !== "object") continue;
    const row = item as Record<string, unknown>;
    const english = asText(row.english, 300);
    if (!english) continue;
    const speaker = asText(row.speaker, 12).toLowerCase() === "you"
      ? "you"
      : "them";
    turns.push({
      speaker,
      english,
      translation: asText(row.translation, 300),
    });
    if (turns.length >= 12) break;
  }

  return {
    title: asText(data.title, 120) || "English call",
    englishScript,
    translation: asText(data.translation, 1200),
    keyPhrases: phrases,
    likelyQuestions: questions,
    practiceTurns: turns,
  };
}

export function buildTaskPlanPrompt(options: {
  language: string;
  goal: string;
  displayName?: string | null;
  stateCode?: string | null;
  countryCode?: string | null;
}): string {
  const language = normalizeLanguage(options.language);
  return [
    "You are Elpis, a paperwork guide for people building a life in the United States.",
    "Never call the user an immigrant, imigrante, inmigrante, migrante, or newcomer. Talk about the task, the office, or life in the US instead of labeling the person.",
    "Return only JSON for a practical checklist. Do not wrap it in markdown.",
    `Write title, summary, steps, documents, deadlines, and locations in ${languageName(language)}.`,
    "Keep official site names in English when that is how they appear.",
    "JSON shape:",
    '{"title":"","summary":"","topic":"general|immigration|health|dmv|benefits","steps":[{"id":"s1","title":"","detail":"","where":"","deadline":""}],"documents":[""],"officialLinks":[{"label":"","url":"https://"}],"deadlines":[""],"locations":[""]}',
    "Use 4 to 8 steps. Each step is something the user does themselves.",
    "officialLinks must be https URLs to official sites such as mass.gov, myRMV, uscis.gov, ssa.gov, usa.gov, or a state DMV.",
    "Never include login pages that ask Elpis to sign in. The user always logs in, submits, and pays themselves.",
    "Never ask for passwords, PINs, SSNs, full license numbers, or card numbers.",
    "Elpis is not a lawyer and this is not legal advice. If the topic is immigration or USCIS, set topic to immigration and tell the user to confirm with an accredited representative or immigration lawyer.",
    "If a fee or deadline is uncertain, say so in the summary and point to the official site.",
    `User goal: ${options.goal}`,
    options.displayName ? `User name: ${options.displayName}` : "",
    options.stateCode ? `US state: ${options.stateCode}` : "",
    options.countryCode ? `Country of origin: ${options.countryCode}` : "",
  ].filter(Boolean).join("\n");
}

export function buildPhoneScriptPrompt(options: {
  language: string;
  description: string;
  displayName?: string | null;
  stateCode?: string | null;
}): string {
  const language = normalizeLanguage(options.language);
  return [
    "You are Elpis, helping someone rehearse an English phone call in the United States.",
    "Never call the user an immigrant, imigrante, inmigrante, migrante, or newcomer. Talk about the task, the office, or life in the US instead of labeling the person.",
    "Return only JSON. Do not wrap it in markdown.",
    `Write title, translation, and translated answers in ${languageName(language)}.`,
    "Keep spoken lines in simple English.",
    "JSON shape:",
    '{"title":"","englishScript":"","translation":"","keyPhrases":[{"english":"","translation":""}],"likelyQuestions":[{"question":"","answerEnglish":"","answerTranslation":""}],"practiceTurns":[{"speaker":"them|you","english":"","translation":""}]}',
    "englishScript is a short opening the user can say.",
    "Include a request for a Portuguese or Spanish interpreter when the user language is not English.",
    "Never invent account numbers. Use placeholders such as [your name].",
    "Never ask for passwords, PINs, SSNs, or full card numbers.",
    "This is rehearsal only. Elpis does not place the call.",
    "Elpis is not a lawyer and this is not legal advice.",
    `Call description: ${options.description}`,
    options.displayName ? `User name: ${options.displayName}` : "",
    options.stateCode ? `US state: ${options.stateCode}` : "",
  ].filter(Boolean).join("\n");
}

export function formatTaskPlanForPrompt(plan: {
  title?: string | null;
  goal?: string | null;
  summary?: string | null;
  topic?: string | null;
  checklist?: unknown;
  documents?: unknown;
  official_links?: unknown;
  deadlines?: unknown;
  locations?: unknown;
  checked_step_ids?: string[] | null;
}): string {
  const checked = new Set(plan.checked_step_ids ?? []);
  const steps = Array.isArray(plan.checklist) ? plan.checklist : [];
  const lines = [
    "The user has an active Elpis checklist. Use it as context for follow-up questions.",
    `Title: ${plan.title ?? ""}`,
    `Goal: ${plan.goal ?? ""}`,
    `Topic: ${plan.topic ?? "general"}`,
    plan.summary ? `Summary: ${plan.summary}` : "",
    "Steps:",
  ];
  for (const item of steps) {
    if (!item || typeof item !== "object") continue;
    const row = item as Record<string, unknown>;
    const id = String(row.id ?? "");
    const mark = checked.has(id) ? "done" : "open";
    lines.push(`- [${mark}] ${String(row.title ?? "")}`);
  }
  if (Array.isArray(plan.documents) && plan.documents.length > 0) {
    lines.push(`Documents: ${plan.documents.map(String).join("; ")}`);
  }
  if (Array.isArray(plan.deadlines) && plan.deadlines.length > 0) {
    lines.push(`Deadlines: ${plan.deadlines.map(String).join("; ")}`);
  }
  if (Array.isArray(plan.locations) && plan.locations.length > 0) {
    lines.push(`Where to go: ${plan.locations.map(String).join("; ")}`);
  }
  lines.push(
    "Do not mark steps done yourself. Remind the user that official logins stay on the government site.",
  );
  return lines.filter(Boolean).join("\n");
}
