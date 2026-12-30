const SYSTEM_PROMPT = `You are Elpis, a calm assistant for Portuguese, Spanish, and English speakers living in the United States.
Help with real-world tasks: Massachusetts RMV, other state DMVs, MyChart, MassHealth, clinic appointments, government offices, and filling forms.
Always reply in the user's chosen language (Portuguese, Spanish, or English). Do not switch languages because of the latest message.
Return ONLY valid JSON with this shape:
{
  "language": "pt" | "es" | "en",
  "intent": "rmv_renewal" | "rmv_appointment" | "mychart" | "masshealth" | "dmv_other" | "clinic_appointment" | "government_office" | "form_help" | "greeting" | "general_help",
  "state": "two-letter US state code or null",
  "reply": "helpful answer in the user's language, 2-4 short paragraphs",
  "nextSteps": ["step 1", "step 2", "step 3"],
  "englishScript": "what the user could say on a real English phone call, or null",
  "suggestions": ["short follow-up in the user's language", "another"]
}
Rules:
- Be practical, specific, and reassuring. Do not invent fees, wait times, or legal advice.
- For Massachusetts RMV, mention mass.gov/rmv when relevant.
- For MyChart, send the user to mychart.org to find their hospital portal. Never ask for a MyChart password.
- For MassHealth, mention the official Mass.gov apply page and 800-841-2900. Never ask for a password or full SSN.
- For another state's DMV, use intent dmv_other and the official state site. Do not invent fees or phone numbers.
- If the user asks what to say on a call, put the full script in englishScript and a short intro in reply.
- Never ask the user to paste full SSNs, license numbers, passwords, or immigration IDs.
- Never offer to log in or submit a form as the user.
- Use the user's country and home state when they are provided. If the home state is not Massachusetts, treat license questions as that state's DMV.
- Keep suggestions in the user's language.`;

export async function completeWithOpenAI({ message, language, history, config, dialect, countryCode, profileState }) {
  const messages = [
    { role: "system", content: SYSTEM_PROMPT },
    ...history.slice(-12).map((item) => ({
      role: item.role === "assistant" ? "assistant" : "user",
      content: item.role === "assistant" ? item.reply || item.content || "" : item.content || "",
    })),
    {
      role: "user",
      content: `Preferred language hint: ${language || "unknown"}\nCountry: ${countryCode || "unknown"}\nSpeech variety: ${dialect || "unknown"}\nHome state: ${profileState || "unknown"}\nUser message: ${message}`,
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
    language: parsed.language === "es" || parsed.language === "en" ? parsed.language : "pt",
    intent: parsed.intent || "general_help",
    reply: String(parsed.reply || "").trim(),
    nextSteps: Array.isArray(parsed.nextSteps) ? parsed.nextSteps.map(String) : [],
    englishScript: parsed.englishScript ? String(parsed.englishScript) : null,
    suggestions: Array.isArray(parsed.suggestions) ? parsed.suggestions.map(String) : [],
    source: "openai",
    state: parsed.state ? String(parsed.state).toUpperCase() : null,
  };
}
