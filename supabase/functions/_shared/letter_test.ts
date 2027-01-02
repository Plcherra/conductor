import { assertEquals, assertThrows } from "jsr:@std/assert@1";

import {
  buildLetterPrompt,
  imageDataUrl,
  parseLetterExplanation,
  secretsMatch,
  validateLetterScanPath,
} from "./letter.ts";
import { extractResponsesText } from "./xai.ts";

const userId = "11111111-1111-1111-1111-111111111111";

Deno.test("letter scan paths stay inside the caller's folder", () => {
  const path = `${userId}/22222222-2222-2222-2222-222222222222.jpg`;
  assertEquals(validateLetterScanPath(path, userId), {
    ok: true,
    path,
    mime: "image/jpeg",
  });
  assertEquals(
    validateLetterScanPath(
      `33333333-3333-3333-3333-333333333333/22222222-2222-2222-2222-222222222222.jpg`,
      userId,
    ),
    { ok: false, error: "forbidden_path" },
  );
  assertEquals(validateLetterScanPath("../secret.pdf", userId), {
    ok: false,
    error: "invalid_path",
  });
  assertEquals(validateLetterScanPath(`${userId}/note.exe`, userId), {
    ok: false,
    error: "invalid_path",
  });
});

Deno.test("letter explanations parse structured Grok JSON", () => {
  const parsed = parseLetterExplanation(`\`\`\`json
{
  "whatItIs": "A MassHealth renewal notice",
  "whoSentIt": "MassHealth",
  "whatItAsks": "Send proof of income",
  "deadlines": [{"date": "2026-01-15", "label": "Return the form", "originalText": "January 15, 2026"}],
  "amounts": [{"amount": "$0", "label": "No fee listed"}],
  "nextSteps": ["Gather income papers", "Call MassHealth if you need an interpreter"],
  "caution": "Check the date on the original."
}
\`\`\``);
  assertEquals(parsed.whatItIs, "A MassHealth renewal notice");
  assertEquals(parsed.deadlines[0]?.date, "2026-01-15");
  assertEquals(parsed.nextSteps.length, 2);
  assertThrows(() => parseLetterExplanation("not json"));
});

Deno.test("letter prompt stays in the user language and asks for JSON", () => {
  const prompt = buildLetterPrompt({ language: "pt", displayName: "Ana", stateCode: "MA" });
  assertEquals(prompt.includes("Portuguese"), true);
  assertEquals(prompt.includes("whatItIs"), true);
  assertEquals(prompt.includes("Ana"), true);
  assertEquals(prompt.includes("not legal advice"), true);
  assertEquals(prompt.includes("Never call the user an immigrant"), true);
  assertEquals(prompt.toLowerCase().includes("immigrants"), false);
});

Deno.test("cleanup secrets match only when both values are present and equal", () => {
  assertEquals(secretsMatch("abc123", "abc123"), true);
  assertEquals(secretsMatch("abc123", "abc124"), false);
  assertEquals(secretsMatch("abc123", "abc1234"), false);
  assertEquals(secretsMatch("", ""), false);
  assertEquals(secretsMatch("abc123", ""), false);
});

Deno.test("image data URLs never become public storage links", () => {
  const url = imageDataUrl("image/jpeg", new Uint8Array([1, 2, 3]));
  assertEquals(url.startsWith("data:image/jpeg;base64,"), true);
  assertEquals(url.includes("http"), false);
});

Deno.test("Responses API text is collected from output parts", () => {
  assertEquals(
    extractResponsesText({
      output: [{ content: [{ type: "output_text", text: "{\"whatItIs\":\"Notice\"}" }] }],
    }),
    "{\"whatItIs\":\"Notice\"}",
  );
});
