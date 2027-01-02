import { assertEquals, assertRejects } from "jsr:@std/assert@1";

import { isAllowedOrigin } from "./cors.ts";
import { decryptSecret, encryptSecret, randomState, sha256Hex } from "./crypto.ts";
import {
  decodeBase64Url,
  detailGmailMessage,
  extractGmailBody,
  formatGmailForPrompt,
  isGmailMessageId,
  sanitizeGmailQuery,
  summarizeGmailMessage,
} from "./gmail.ts";
import {
  CALENDAR_READONLY_SCOPE,
  DEFAULT_GOOGLE_SCOPES,
  GMAIL_READONLY_SCOPE,
  GOOGLE_REDIRECT_URI,
  allowedReturnTo,
  appRedirectUrl,
  googleConsentUrl,
  hasScope,
  mergeScopes,
} from "./google.ts";
import {
  MAX_CHAT_INPUT_LENGTH,
  normalizeLanguage,
  validateChatInput,
} from "./language.ts";
import {
  buildPhoneScriptPrompt,
  buildTaskPlanPrompt,
  detectTaskTopic,
  extractJsonObject,
  parsePhoneScript,
  parseTaskPlan,
  sanitizeHttpsUrl,
} from "./guide.ts";
import { buildSystemPrompt } from "./prompt.ts";
import { DEFAULT_XAI_MODEL, XAI_CHAT_COMPLETIONS_URL } from "./xai.ts";

Deno.test("CORS allows production and localhost origins", () => {
  assertEquals(isAllowedOrigin("https://helloelpis.com"), true);
  assertEquals(isAllowedOrigin("https://www.helloelpis.com"), true);
  assertEquals(isAllowedOrigin("http://localhost:43191"), true);
  assertEquals(isAllowedOrigin("http://127.0.0.1:8080"), true);
  assertEquals(isAllowedOrigin("https://evil.example"), false);
  assertEquals(isAllowedOrigin(null), false);
});

Deno.test("language helpers normalize and cap chat input", () => {
  assertEquals(normalizeLanguage("es-MX"), "es");
  assertEquals(normalizeLanguage("en"), "en");
  assertEquals(normalizeLanguage("pt-BR"), "pt");
  assertEquals(validateChatInput("  Olá  "), { ok: true, text: "Olá" });
  assertEquals(validateChatInput(""), { ok: false, error: "empty_message" });
  assertEquals(validateChatInput("x".repeat(MAX_CHAT_INPUT_LENGTH + 1)), {
    ok: false,
    error: "message_too_long",
  });
});

Deno.test("AES-GCM encrypts and decrypts Google tokens", async () => {
  const key = btoa("0123456789abcdef0123456789abcdef");
  const encrypted = await encryptSecret("refresh-token-value", key);
  assertEquals(encrypted === "refresh-token-value", false);
  assertEquals(await decryptSecret(encrypted, key), "refresh-token-value");
  await assertRejects(() => decryptSecret(encrypted, btoa("aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa")));
});

Deno.test("OAuth state hashing is stable and consent URL includes Calendar and Gmail", async () => {
  const state = randomState();
  assertEquals((await sha256Hex(state)).length, 64);
  assertEquals(await sha256Hex("abc"), await sha256Hex("abc"));
  const url = googleConsentUrl({ clientId: "client-id", state: "state-1" });
  const parsed = new URL(url);
  assertEquals(parsed.searchParams.get("redirect_uri"), GOOGLE_REDIRECT_URI);
  assertEquals(parsed.searchParams.get("access_type"), "offline");
  assertEquals(parsed.searchParams.get("prompt"), "consent");
  assertEquals(parsed.searchParams.get("include_granted_scopes"), "true");
  assertEquals(parsed.searchParams.get("scope")?.includes(CALENDAR_READONLY_SCOPE), true);
  assertEquals(parsed.searchParams.get("scope")?.includes(GMAIL_READONLY_SCOPE), true);
  assertEquals(DEFAULT_GOOGLE_SCOPES.includes(GMAIL_READONLY_SCOPE), true);
});

Deno.test("calendar return URLs stay on the allow list", () => {
  assertEquals(allowedReturnTo("https://helloelpis.com/app/"), "https://helloelpis.com/app/");
  assertEquals(
    allowedReturnTo("com.helloelpis.app://login-callback/"),
    "com.helloelpis.app://login-callback/",
  );
  assertEquals(allowedReturnTo("https://evil.example/"), null);
  const mobile = appRedirectUrl("pending", "ticket-1", "com.helloelpis.app://login-callback/");
  assertEquals(mobile.startsWith("com.helloelpis.app://login-callback/"), true);
  assertEquals(mobile.includes("calendar=pending"), true);
  assertEquals(mobile.includes("ticket=ticket-1"), true);
});

Deno.test("scope helpers merge incremental Gmail consent", () => {
  const current = mergeScopes(["openid", "email"], [CALENDAR_READONLY_SCOPE]);
  assertEquals(hasScope(current, CALENDAR_READONLY_SCOPE), true);
  assertEquals(hasScope(current, GMAIL_READONLY_SCOPE), false);
  const later = mergeScopes(current, [GMAIL_READONLY_SCOPE]);
  assertEquals(hasScope(later, GMAIL_READONLY_SCOPE), true);
});

Deno.test("Gmail helpers decode bodies and reject unsafe ids", () => {
  const encoded = btoa("Hello RMV").replaceAll("+", "-").replaceAll("/", "_").replaceAll("=", "");
  assertEquals(decodeBase64Url(encoded), "Hello RMV");
  assertEquals(isGmailMessageId("abc_12-3"), true);
  assertEquals(isGmailMessageId("../etc"), false);
  assertEquals(sanitizeGmailQuery("  from:uscis.gov  "), "from:uscis.gov");
  const payload = {
    mimeType: "multipart/alternative",
    headers: [
      { name: "From", value: "RMV <rmv@example.com>" },
      { name: "Subject", value: "Appointment link" },
      { name: "Date", value: "Tue, 30 Dec 2026 12:00:00 -0500" },
    ],
    parts: [
      {
        mimeType: "text/plain",
        body: { data: encoded },
      },
    ],
  };
  assertEquals(extractGmailBody(payload), "Hello RMV");
  const summary = summarizeGmailMessage({
    id: "m1",
    threadId: "t1",
    snippet: "Hello RMV",
    payload,
  });
  assertEquals(summary.subject, "Appointment link");
  assertEquals(detailGmailMessage({ id: "m1", snippet: "Hello RMV", payload }).body, "Hello RMV");
  assertEquals(formatGmailForPrompt([summary]).includes("Appointment link"), true);
  const html = btoa("<p>Appointment on Tuesday</p>").replaceAll("+", "-").replaceAll("/", "_").replaceAll("=", "");
  const attachment = btoa("notes from a file").replaceAll("+", "-").replaceAll("/", "_").replaceAll("=", "");
  assertEquals(
    extractGmailBody({
      mimeType: "multipart/mixed",
      parts: [
        { mimeType: "text/html", body: { data: html } },
        {
          mimeType: "text/plain",
          filename: "notes.txt",
          headers: [{ name: "Content-Disposition", value: "attachment; filename=notes.txt" }],
          body: { data: attachment },
        },
      ],
    }),
    "Appointment on Tuesday",
  );
});

Deno.test("system prompt stays in the user language and forbids secrets", () => {
  const prompt = buildSystemPrompt({
    language: "es",
    displayName: "Ana",
    stateCode: "MA",
    calendarContext: "- 2026-12-31: RMV",
  });
  assertEquals(prompt.includes("Always answer in Spanish."), true);
  assertEquals(prompt.includes("Never ask for passwords"), true);
  assertEquals(prompt.includes("not legal advice"), true);
  assertEquals(prompt.includes("accredited representative"), true);
  assertEquals(prompt.includes("Never call the user an immigrant"), true);
  assertEquals(prompt.toLowerCase().includes("immigrants"), false);
  assertEquals(prompt.includes("Ana"), true);
  assertEquals(prompt.includes("RMV"), true);
  const withMail = buildSystemPrompt({
    language: "pt",
    gmailContext: "- RMV appointment",
    gmailMessageContext: "Subject: USCIS notice",
  });
  assertEquals(withMail.includes("Always answer in Portuguese."), true);
  assertEquals(withMail.includes("RMV appointment"), true);
  assertEquals(withMail.includes("USCIS notice"), true);
});

Deno.test("task plan parser keeps official https links and drops others", () => {
  const plan = parseTaskPlan({
    title: "Renew a plate",
    summary: "Finish on myRMV.",
    topic: "dmv",
    steps: [{ id: "s1", title: "Open myRMV", detail: "Sign in yourself." }],
    documents: ["Insurance card"],
    officialLinks: [
      { label: "myRMV", url: "https://www.mass.gov/myrmv" },
      { label: "Bad", url: "javascript:alert(1)" },
      { label: "Http", url: "http://example.com" },
    ],
    deadlines: ["Check the renewal notice"],
    locations: ["Online"],
  }, "renew plate");
  assertEquals(plan.steps.length, 1);
  assertEquals(plan.officialLinks.length, 1);
  assertEquals(plan.officialLinks[0]?.url, "https://www.mass.gov/myrmv");
  assertEquals(sanitizeHttpsUrl("https://www.uscis.gov"), "https://www.uscis.gov/");
  assertEquals(detectTaskTopic("Quero ver o status no USCIS."), "immigration");
});

Deno.test("task and phone prompts never label the user as an immigrant", () => {
  const plan = buildTaskPlanPrompt({
    language: "pt",
    goal: "Quero ver o status no USCIS.",
    displayName: "Ana",
    stateCode: "MA",
  });
  const phone = buildPhoneScriptPrompt({
    language: "es",
    description: "Call MassHealth",
    displayName: "Ana",
    stateCode: "MA",
  });
  for (const prompt of [plan, phone]) {
    assertEquals(prompt.includes("Never call the user an immigrant"), true);
    assertEquals(prompt.toLowerCase().includes("immigrants"), false);
  }
  assertEquals(plan.includes("immigration lawyer"), true);
});

Deno.test("phone script parser requires an English opening", () => {
  const script = parsePhoneScript({
    title: "MassHealth",
    englishScript: "Hello, I need help with MassHealth.",
    translation: "Olá, preciso de ajuda com o MassHealth.",
    keyPhrases: [{ english: "I need an interpreter.", translation: "Preciso de um intérprete." }],
    likelyQuestions: [{
      question: "What is your name?",
      answerEnglish: "My name is [your name].",
      answerTranslation: "Meu nome é [seu nome].",
    }],
    practiceTurns: [{ speaker: "them", english: "How can I help you?" }],
  });
  assertEquals(script.englishScript.includes("MassHealth"), true);
  assertEquals(script.keyPhrases.length, 1);
  const extracted = extractJsonObject("```json\n{\"ok\":true}\n```") as { ok: boolean };
  assertEquals(extracted.ok, true);
});

Deno.test("xAI defaults use the documented chat completions endpoint", () => {
  assertEquals(XAI_CHAT_COMPLETIONS_URL, "https://api.x.ai/v1/chat/completions");
  assertEquals(DEFAULT_XAI_MODEL, "grok-4.7");
});

Deno.test("OAuth binding hashes user id and nonce independently of state", async () => {
  const userId = "11111111-1111-1111-1111-111111111111";
  const nonce = "nonce-1";
  assertEquals(await sha256Hex(userId), await sha256Hex(userId));
  assertEquals((await sha256Hex(nonce)).length, 64);
  assertEquals(await sha256Hex(userId) === await sha256Hex(nonce), false);
});
