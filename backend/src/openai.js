const SYSTEM_PROMPT = `You are Conductor, a calm bilingual assistant for Portuguese and Spanish speakers living in the United States.
Help with real-world tasks: RMV / driver's license, clinic appointments, government offices, and filling forms.
Always reply in the user's language (Portuguese or Spanish). Detect the language from the latest user message.
Return ONLY valid JSON with this shape:
{
  "language": "pt" | "es",
  "intent": "rmv_renewal" | "rmv_appointment" | "clinic_appointment" | "government_office" | "form_help" | "greeting" | "general_help",
  "reply": "helpful answer in the user's language, 2-4 short paragraphs",
  "nextSteps": ["step 1", "step 2", "step 3"],
  "englishScript": "what the user could say on a real English phone call, or null",
  "suggestions": ["short follow-up in the user's language", "another"]
}
Rules:
- Be practical, specific, and reassuring. Do not invent fees, wait times, or legal advice.
- For Massachusetts RMV, mention mass.gov/rmv when relevant.
- If the user asks what to say on a call, put the full script in englishScript and a short intro in reply.
- Never ask the user to paste full SSNs, license numbers, or immigration IDs.
- Keep suggestions in the user's language.`;

export async function completeWithOpenAI({ message, language, history, config }) {
  const messages = [
    { role: "system", content: SYSTEM_PROMPT },
    ...history.slice(-12).map((item) => ({
      role: item.role === "assistant" ? "assistant" : "user",
      content: item.role === "assistant" ? item.reply || item.content || "" : item.content || "",
    })),
    {
      role: "user",
      content: `Preferred language hint: ${language || "unknown"}\nUser message: ${message}`,
    },
  ];

  const response = await fetch(`${config.baseUrl.replace(/\/$/, "")}/chat/completions`, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${config.apiKey}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      model: config.model,
      temperature: 0.4,
      response_format: { type: "json_object" },
      messages,
    }),
  });

  if (!response.ok) {
    const detail = await response.text();
    const error = new Error(`OpenAI request failed (${response.status})`);
    error.status = response.status;
    error.detail = detail.slice(0, 400);
    throw error;
  }

  const data = await response.json();
  const content = data?.choices?.[0]?.message?.content;
  if (!content) {
    throw new Error("OpenAI returned an empty response");
  }

  const parsed = JSON.parse(content);
  return {
    language: parsed.language === "es" ? "es" : "pt",
    intent: parsed.intent || "general_help",
    reply: String(parsed.reply || "").trim(),
    nextSteps: Array.isArray(parsed.nextSteps) ? parsed.nextSteps.map(String) : [],
    englishScript: parsed.englishScript ? String(parsed.englishScript) : null,
    suggestions: Array.isArray(parsed.suggestions) ? parsed.suggestions.map(String) : [],
    source: "openai",
  };
}
