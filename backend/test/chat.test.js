import assert from "node:assert/strict";
import test from "node:test";
import { detectIntent, detectLanguage, detectStateCode } from "../src/detect.js";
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

test("detects MyChart, MassHealth, and another state's DMV", () => {
  assert.equal(detectIntent("Preciso entrar no MyChart."), "mychart");
  assert.equal(detectIntent("I need to book a clinic appointment."), "clinic_appointment");
  assert.equal(detectIntent("Preciso de ajuda com o MassHealth."), "masshealth");
  assert.equal(detectIntent("Quero renovar a carteira na Califórnia."), "dmv_other");
  assert.equal(detectStateCode("Quero renovar a carteira na Califórnia."), "CA");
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

test("mock reply can stay in English", () => {
  const result = buildMockReply({
    message: "I need to book an RMV appointment.",
    language: "en",
    intent: "rmv_appointment",
  });
  assert.equal(result.language, "en");
  assert.match(result.reply, /appointment/i);
  assert.ok(result.nextSteps.length >= 3);
});
