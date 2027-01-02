import { languageName, normalizeLanguage } from "./language.ts";

export const LETTER_SCAN_BUCKET = "letter-scans";
export const LETTER_SCAN_RATE_LIMIT_PER_HOUR = 12;
export const LETTER_SCAN_MAX_BYTES = 10 * 1024 * 1024;
export const LETTER_SCAN_RETENTION_DAYS = 7;
export const LETTER_SCAN_MIME_TYPES = [
  "image/jpeg",
  "image/png",
  "image/webp",
  "application/pdf",
] as const;

export type LetterScanMime = (typeof LETTER_SCAN_MIME_TYPES)[number];

export type LetterDeadline = {
  date: string | null;
  label: string;
  originalText: string | null;
};

export type LetterAmount = {
  amount: string;
  label: string;
};

export type LetterExplanation = {
  whatItIs: string;
  whoSentIt: string;
  whatItAsks: string;
  deadlines: LetterDeadline[];
  amounts: LetterAmount[];
  nextSteps: string[];
  caution: string;
};

const PATH_PATTERN =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.(jpg|jpeg|png|webp|pdf)$/i;

export function isLetterScanMime(value: string | null | undefined): value is LetterScanMime {
  return LETTER_SCAN_MIME_TYPES.includes((value ?? "") as LetterScanMime);
}

export function extensionForMime(mime: LetterScanMime): string {
  if (mime === "image/png") return "png";
  if (mime === "image/webp") return "webp";
  if (mime === "application/pdf") return "pdf";
  return "jpg";
}

export function mimeFromPath(path: string): LetterScanMime | null {
  const lower = path.toLowerCase();
  if (lower.endsWith(".png")) return "image/png";
  if (lower.endsWith(".webp")) return "image/webp";
  if (lower.endsWith(".pdf")) return "application/pdf";
  if (lower.endsWith(".jpg") || lower.endsWith(".jpeg")) return "image/jpeg";
  return null;
}

export function validateLetterScanPath(
  path: unknown,
  userId: string,
): { ok: true; path: string; mime: LetterScanMime } | { ok: false; error: string } {
  if (typeof path !== "string") return { ok: false, error: "invalid_path" };
  const trimmed = path.trim();
  if (!trimmed || trimmed.includes("..") || trimmed.includes("\\") || trimmed.startsWith("/")) {
    return { ok: false, error: "invalid_path" };
  }
  if (!PATH_PATTERN.test(trimmed)) return { ok: false, error: "invalid_path" };
  if (!trimmed.toLowerCase().startsWith(`${userId.toLowerCase()}/`)) {
    return { ok: false, error: "forbidden_path" };
  }
  const mime = mimeFromPath(trimmed);
  if (!mime) return { ok: false, error: "unsupported_type" };
  return { ok: true, path: trimmed, mime };
}

export function secretsMatch(left: string, right: string): boolean {
  const encoder = new TextEncoder();
  const a = encoder.encode(left);
  const b = encoder.encode(right);
  const length = Math.max(a.length, b.length);
  let diff = a.length ^ b.length;
  for (let i = 0; i < length; i++) {
    diff |= (a[i] ?? 0) ^ (b[i] ?? 0);
  }
  return diff === 0 && a.length > 0;
}

export function bytesToBase64(bytes: Uint8Array): string {
  let binary = "";
  const chunk = 0x8000;
  for (let i = 0; i < bytes.length; i += chunk) {
    binary += String.fromCharCode(...bytes.subarray(i, i + chunk));
  }
  return btoa(binary);
}

export function imageDataUrl(mime: LetterScanMime, bytes: Uint8Array): string {
  return `data:${mime};base64,${bytesToBase64(bytes)}`;
}

export function buildLetterPrompt(options: {
  language: string;
  displayName?: string | null;
  stateCode?: string | null;
}): string {
  const language = normalizeLanguage(options.language);
  const lines = [
    "You are Elpis, a calm guide to life in the United States for Portuguese, Spanish, and English speakers.",
    "Never call the user an immigrant, imigrante, inmigrante, migrante, or newcomer. Talk about the task, the office, or life in the US instead of labeling the person.",
    "Read the English letter, notice, bill, school form, court paper, MassHealth notice, or USCIS notice.",
    `Explain it in ${languageName(language)}.`,
    "Return only JSON with keys: whatItIs, whoSentIt, whatItAsks, deadlines, amounts, nextSteps, caution.",
    "deadlines is an array of {date, label, originalText}. Use ISO dates YYYY-MM-DD when the letter gives a clear date. date may be null.",
    "amounts is an array of {amount, label}. Keep the original currency formatting.",
    "nextSteps is an array of short checklist strings in the user's language.",
    "Do not invent deadlines, amounts, or sender names. If something is missing, say it is not on the letter.",
    "Never repeat a full Social Security number, full license number, password, or card number. Mask them.",
    "This is not legal advice. Tell the user to verify every deadline on the original letter.",
    "Keep the caution field as a short reminder to verify deadlines on the original and that this is not legal advice.",
  ];
  if (options.displayName?.trim()) {
    lines.push(`The user's name is ${options.displayName.trim()}.`);
  }
  if (options.stateCode) {
    lines.push(`The user lives in US state ${options.stateCode}.`);
  }
  return lines.join("\n");
}

export function parseLetterExplanation(raw: string): LetterExplanation {
  const jsonText = stripJsonFence(raw);
  let parsed: unknown;
  try {
    parsed = JSON.parse(jsonText);
  } catch {
    throw new Error("invalid_explanation");
  }
  if (!parsed || typeof parsed !== "object") {
    throw new Error("invalid_explanation");
  }
  const row = parsed as Record<string, unknown>;
  const explanation: LetterExplanation = {
    whatItIs: requiredText(row.whatItIs, "whatItIs"),
    whoSentIt: requiredText(row.whoSentIt, "whoSentIt"),
    whatItAsks: requiredText(row.whatItAsks, "whatItAsks"),
    deadlines: parseDeadlines(row.deadlines),
    amounts: parseAmounts(row.amounts),
    nextSteps: parseSteps(row.nextSteps),
    caution: optionalText(row.caution) ||
      "This is not legal advice. Verify every deadline on the original letter.",
  };
  return explanation;
}

function stripJsonFence(raw: string): string {
  const trimmed = raw.trim();
  const fenced = trimmed.match(/^```(?:json)?\s*([\s\S]*?)\s*```$/i);
  return (fenced?.[1] ?? trimmed).trim();
}

function requiredText(value: unknown, field: string): string {
  const text = optionalText(value);
  if (!text) throw new Error(`missing_${field}`);
  return text;
}

function optionalText(value: unknown): string {
  return typeof value === "string" ? value.trim() : "";
}

function parseDeadlines(value: unknown): LetterDeadline[] {
  if (!Array.isArray(value)) return [];
  return value.flatMap((item) => {
    if (!item || typeof item !== "object") return [];
    const row = item as Record<string, unknown>;
    const label = optionalText(row.label) || optionalText(row.originalText);
    if (!label) return [];
    const date = optionalText(row.date);
    return [{
      date: /^\d{4}-\d{2}-\d{2}$/.test(date) ? date : null,
      label,
      originalText: optionalText(row.originalText) || null,
    }];
  });
}

function parseAmounts(value: unknown): LetterAmount[] {
  if (!Array.isArray(value)) return [];
  return value.flatMap((item) => {
    if (!item || typeof item !== "object") return [];
    const row = item as Record<string, unknown>;
    const amount = optionalText(row.amount);
    const label = optionalText(row.label) || amount;
    if (!amount) return [];
    return [{ amount, label }];
  });
}

function parseSteps(value: unknown): string[] {
  if (!Array.isArray(value)) return [];
  return value
    .map((item) => optionalText(item))
    .filter((item) => item.length > 0)
    .slice(0, 12);
}
