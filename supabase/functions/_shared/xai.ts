export const XAI_CHAT_COMPLETIONS_URL = "https://api.x.ai/v1/chat/completions";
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
