import assert from "node:assert/strict";
import test from "node:test";
import { detectIntent, detectLanguage } from "../src/detect.js";
import { buildMockReply } from "../src/replies.js";

test("detects Portuguese RMV renewal", () => {
  const message = "Quero renovar minha carteira de motorista no RMV.";
  assert.equal(detectLanguage(message), "pt");
  assert.equal(detectIntent(message), "rmv_renewal");
});

test("detects Spanish clinic appointment", () => {
  const message = "Necesito hacer una cita en la clínica.";
  assert.equal(detectLanguage(message), "es");
  assert.equal(detectIntent(message), "clinic_appointment");
});

test("mock reply includes next steps and an English script", () => {
  const result = buildMockReply({
    message: "Preciso marcar horário no RMV.",
    language: "pt",
    intent: "rmv_appointment",
  });
  assert.equal(result.language, "pt");
  assert.ok(result.reply.includes("RMV"));
  assert.ok(result.nextSteps.length >= 3);
  assert.match(result.englishScript, /schedule an appointment/i);
});
