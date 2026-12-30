export const GMAIL_LIST_LIMIT = 15;
export const GMAIL_PROMPT_LIMIT = 8;
export const GMAIL_BODY_LIMIT = 4000;
export const GMAIL_QUERY_LIMIT = 200;

export type GmailHeader = { name?: string; value?: string };

export type GmailPart = {
  mimeType?: string;
  filename?: string;
  headers?: GmailHeader[];
  body?: { data?: string; size?: number };
  parts?: GmailPart[];
};

export type GmailApiMessage = {
  id?: string;
  threadId?: string;
  snippet?: string;
  internalDate?: string;
  payload?: GmailPart;
};

export type GmailMessageSummary = {
  id: string;
  threadId: string;
  from: string;
  subject: string;
  snippet: string;
  date: string | null;
};

export type GmailMessageDetail = GmailMessageSummary & {
  body: string;
};

export function sanitizeGmailQuery(value: unknown): string {
  if (typeof value !== "string") return "";
  return value.replace(/[\u0000-\u001f]/g, " ").trim().slice(0, GMAIL_QUERY_LIMIT);
}

export function isGmailMessageId(value: unknown): value is string {
  return typeof value === "string" && /^[a-zA-Z0-9_-]{1,128}$/.test(value.trim());
}

export function decodeBase64Url(data: string): string {
  const padded = data.replace(/-/g, "+").replace(/_/g, "/");
  const pad = padded.length % 4 === 0 ? "" : "=".repeat(4 - (padded.length % 4));
  const binary = atob(padded + pad);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return new TextDecoder().decode(bytes);
}

export function headerValue(headers: GmailHeader[] | undefined, name: string): string {
  const match = (headers ?? []).find(
    (header) => (header.name ?? "").toLowerCase() === name.toLowerCase(),
  );
  return match?.value?.trim() ?? "";
}

function stripHtml(html: string): string {
  return html
    .replace(/<style[\s\S]*?<\/style>/gi, " ")
    .replace(/<script[\s\S]*?<\/script>/gi, " ")
    .replace(/<[^>]+>/g, " ")
    .replace(/&nbsp;/gi, " ")
    .replace(/&amp;/gi, "&")
    .replace(/&lt;/gi, "<")
    .replace(/&gt;/gi, ">")
    .replace(/&#39;/gi, "'")
    .replace(/&quot;/gi, '"')
    .replace(/\s+/g, " ")
    .trim();
}

function isAttachmentPart(part: GmailPart): boolean {
  if ((part.filename ?? "").trim()) return true;
  const disposition = headerValue(part.headers, "Content-Disposition").toLowerCase();
  return disposition.startsWith("attachment");
}

function collectParts(part: GmailPart | undefined, mime: string, out: string[]): void {
  if (!part || isAttachmentPart(part)) return;
  const type = (part.mimeType ?? "").toLowerCase();
  if (type === mime && part.body?.data) {
    out.push(decodeBase64Url(part.body.data));
  }
  for (const child of part.parts ?? []) collectParts(child, mime, out);
}

export function extractGmailBody(payload: GmailPart | undefined): string {
  const plain: string[] = [];
  collectParts(payload, "text/plain", plain);
  const text = plain.join("\n").trim() ||
    (() => {
      const html: string[] = [];
      collectParts(payload, "text/html", html);
      if (html.length) return stripHtml(html.join("\n"));
      if (payload?.body?.data && !isAttachmentPart(payload)) {
        const raw = decodeBase64Url(payload.body.data);
        return (payload.mimeType ?? "").toLowerCase().includes("html")
          ? stripHtml(raw)
          : raw;
      }
      return "";
    })();
  return text.slice(0, GMAIL_BODY_LIMIT);
}

export function summarizeGmailMessage(message: GmailApiMessage): GmailMessageSummary {
  const headers = message.payload?.headers;
  const dateHeader = headerValue(headers, "Date");
  const internal = message.internalDate
    ? new Date(Number(message.internalDate)).toISOString()
    : null;
  return {
    id: message.id ?? "",
    threadId: message.threadId ?? "",
    from: headerValue(headers, "From") || "(Unknown sender)",
    subject: headerValue(headers, "Subject") || "(No subject)",
    snippet: (message.snippet ?? "").trim(),
    date: dateHeader || internal,
  };
}

export function detailGmailMessage(message: GmailApiMessage): GmailMessageDetail {
  return {
    ...summarizeGmailMessage(message),
    body: extractGmailBody(message.payload) || (message.snippet ?? "").trim(),
  };
}

async function gmailGet(accessToken: string, path: string): Promise<Response> {
  return fetch(`https://gmail.googleapis.com/gmail/v1/users/me/${path}`, {
    headers: { Authorization: `Bearer ${accessToken}` },
  });
}

export async function fetchGmailMessage(
  accessToken: string,
  id: string,
  format: "metadata" | "full",
): Promise<GmailApiMessage> {
  const params = new URLSearchParams({ format });
  if (format === "metadata") {
    params.append("metadataHeaders", "From");
    params.append("metadataHeaders", "Subject");
    params.append("metadataHeaders", "Date");
  }
  const response = await gmailGet(
    accessToken,
    `messages/${encodeURIComponent(id)}?${params}`,
  );
  if (!response.ok) throw new Error("gmail_fetch_failed");
  return await response.json() as GmailApiMessage;
}

export async function listGmailMessages(
  accessToken: string,
  query = "",
  maxResults = GMAIL_LIST_LIMIT,
): Promise<GmailMessageSummary[]> {
  const params = new URLSearchParams({
    maxResults: String(Math.min(Math.max(maxResults, 1), GMAIL_LIST_LIMIT)),
  });
  const q = sanitizeGmailQuery(query);
  if (q) params.set("q", q);
  const response = await gmailGet(accessToken, `messages?${params}`);
  if (!response.ok) throw new Error("gmail_fetch_failed");
  const json = await response.json() as { messages?: Array<{ id?: string }> };
  const ids = (json.messages ?? [])
    .map((item) => item.id ?? "")
    .filter((id) => isGmailMessageId(id));
  const messages = await Promise.all(
    ids.map((id) => fetchGmailMessage(accessToken, id, "metadata")),
  );
  return messages.map(summarizeGmailMessage);
}

export function formatGmailForPrompt(messages: GmailMessageSummary[]): string {
  if (messages.length === 0) return "The user has no matching recent Gmail messages.";
  return messages
    .slice(0, GMAIL_PROMPT_LIMIT)
    .map((message) => {
      const when = message.date ?? "unknown date";
      const snippet = message.snippet ? ` — ${message.snippet}` : "";
      return `- ${when} | From: ${message.from} | ${message.subject}${snippet}`;
    })
    .join("\n");
}

export function formatGmailDetailForPrompt(message: GmailMessageDetail): string {
  return [
    `From: ${message.from}`,
    `Subject: ${message.subject}`,
    `Date: ${message.date ?? "unknown"}`,
    "Body:",
    message.body || message.snippet || "(empty)",
  ].join("\n");
}
