export const XAI_API_BASE = "https://api.x.ai/v1";
export const XAI_CHAT_COMPLETIONS_URL = `${XAI_API_BASE}/chat/completions`;
export const XAI_RESPONSES_URL = `${XAI_API_BASE}/responses`;
export const XAI_FILES_URL = `${XAI_API_BASE}/files`;
export const DEFAULT_XAI_MODEL = "grok-4.7";

export type ChatTurn = { role: "system" | "user" | "assistant"; content: string };

export function xaiModel(): string {
  const configured = Deno.env.get("XAI_MODEL")?.trim();
  return configured || DEFAULT_XAI_MODEL;
}

export async function completeChat(options: {
  apiKey: string;
  messages: ChatTurn[];
  model?: string;
  json?: boolean;
}): Promise<string> {
  const response = await fetch(XAI_CHAT_COMPLETIONS_URL, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${options.apiKey}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      model: options.model ?? xaiModel(),
      messages: options.messages,
      temperature: 0.4,
      reasoning_effort: "low",
      ...(options.json ? { response_format: { type: "json_object" } } : {}),
    }),
  });
  const json = await response.json() as {
    choices?: Array<{ message?: { content?: string } }>;
    error?: { message?: string };
  };
  if (!response.ok) {
    throw new Error(json.error?.message ?? "xai_request_failed");
  }
  const text = json.choices?.[0]?.message?.content?.trim() ?? "";
  if (!text) throw new Error("empty_model_reply");
  return text;
}

export type VisionContent =
  | { type: "text"; text: string }
  | { type: "image_url"; image_url: { url: string; detail?: "low" | "high" | "auto" } };

export async function completeVision(options: {
  apiKey: string;
  system: string;
  userText: string;
  imageDataUrl: string;
  model?: string;
}): Promise<string> {
  const response = await fetch(XAI_CHAT_COMPLETIONS_URL, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${options.apiKey}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      model: options.model ?? xaiModel(),
      temperature: 0.2,
      reasoning_effort: "low",
      response_format: { type: "json_object" },
      messages: [
        { role: "system", content: options.system },
        {
          role: "user",
          content: [
            {
              type: "image_url",
              image_url: { url: options.imageDataUrl, detail: "high" },
            },
            { type: "text", text: options.userText },
          ] satisfies VisionContent[],
        },
      ],
    }),
  });
  const json = await response.json() as {
    choices?: Array<{ message?: { content?: string } }>;
    error?: { message?: string };
  };
  if (!response.ok) {
    throw new Error(json.error?.message ?? "xai_request_failed");
  }
  const text = json.choices?.[0]?.message?.content?.trim() ?? "";
  if (!text) throw new Error("empty_model_reply");
  return text;
}

export async function uploadXaiFile(options: {
  apiKey: string;
  bytes: Uint8Array;
  filename: string;
  mimeType: string;
  expiresAfterSeconds?: number;
}): Promise<string> {
  const form = new FormData();
  // xAI rejects uploads when expires_after appears after the file part.
  form.append("expires_after", String(options.expiresAfterSeconds ?? 3600));
  form.append("purpose", "assistants");
  form.append(
    "file",
    new Blob([new Uint8Array(options.bytes)], { type: options.mimeType }),
    options.filename,
  );
  const response = await fetch(XAI_FILES_URL, {
    method: "POST",
    headers: { Authorization: `Bearer ${options.apiKey}` },
    body: form,
  });
  const json = await response.json() as { id?: string; error?: { message?: string } };
  if (!response.ok || !json.id) {
    throw new Error(json.error?.message ?? "xai_file_upload_failed");
  }
  return json.id;
}

export async function deleteXaiFile(apiKey: string, fileId: string): Promise<void> {
  await fetch(`${XAI_FILES_URL}/${fileId}`, {
    method: "DELETE",
    headers: { Authorization: `Bearer ${apiKey}` },
  }).catch(() => undefined);
}

export async function completeWithFile(options: {
  apiKey: string;
  system: string;
  userText: string;
  fileId: string;
  model?: string;
}): Promise<string> {
  const response = await fetch(XAI_RESPONSES_URL, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${options.apiKey}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      model: options.model ?? xaiModel(),
      temperature: 0.2,
      input: [
        { role: "system", content: options.system },
        {
          role: "user",
          content: [
            { type: "input_text", text: options.userText },
            { type: "input_file", file_id: options.fileId },
          ],
        },
      ],
    }),
  });
  const json = await response.json() as Record<string, unknown>;
  if (!response.ok) {
    const error = json.error as { message?: string } | undefined;
    throw new Error(error?.message ?? "xai_request_failed");
  }
  const text = extractResponsesText(json);
  if (!text) throw new Error("empty_model_reply");
  return text;
}

export function extractResponsesText(payload: Record<string, unknown>): string {
  if (typeof payload.output_text === "string" && payload.output_text.trim()) {
    return payload.output_text.trim();
  }
  const output = payload.output;
  if (!Array.isArray(output)) return "";
  const chunks: string[] = [];
  for (const item of output) {
    if (!item || typeof item !== "object") continue;
    const content = (item as { content?: unknown }).content;
    if (!Array.isArray(content)) continue;
    for (const part of content) {
      if (!part || typeof part !== "object") continue;
      const text = (part as { text?: unknown }).text;
      if (typeof text === "string" && text.trim()) chunks.push(text.trim());
    }
  }
  return chunks.join("\n").trim();
}
