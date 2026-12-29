import cors from "cors";
import dotenv from "dotenv";
import express from "express";
import { detectIntent, detectLanguage, detectStateCode } from "./detect.js";
import { completeWithOpenAI } from "./openai.js";
import { buildMockReply, welcomePayload } from "./replies.js";

dotenv.config();

const app = express();
const port = Number(process.env.PORT || 8787);
const host = process.env.HOST || "127.0.0.1";
const corsOrigin = process.env.CORS_ORIGIN || "*";

app.use(
  cors({
    origin: corsOrigin === "*" ? true : corsOrigin.split(",").map((value) => value.trim()),
  }),
);
app.use(express.json({ limit: "64kb" }));

function openaiConfig() {
  const apiKey = process.env.OPENAI_API_KEY?.trim();
  if (!apiKey) return null;
  return {
    apiKey,
    baseUrl: process.env.OPENAI_BASE_URL || "https://api.openai.com/v1",
    model: process.env.OPENAI_MODEL || "gpt-4o-mini",
  };
}

app.get("/health", (_req, res) => {
  res.json({
    ok: true,
    service: "elpis",
    mode: openaiConfig() ? "openai" : "mock",
  });
});

app.get("/api/welcome", (req, res) => {
  const language = ["es", "pt", "en"].includes(req.query.language)
    ? req.query.language
    : "pt";
  res.json(welcomePayload(language));
});

app.post("/api/chat", async (req, res) => {
  const message = String(req.body?.message || "").trim();
  const history = Array.isArray(req.body?.history) ? req.body.history : [];
  const preferred = ["es", "pt", "en"].includes(req.body?.language) ? req.body.language : null;
  const profileState = typeof req.body?.profileState === "string" ? req.body.profileState.toUpperCase() : null;
  const dialect = typeof req.body?.dialect === "string" ? req.body.dialect : null;
  const countryCode = typeof req.body?.countryCode === "string" ? req.body.countryCode.toUpperCase() : null;

  if (!message) {
    res.status(400).json({ error: "message is required" });
    return;
  }
  if (message.length > 2000) {
    res.status(400).json({ error: "message is too long" });
    return;
  }

  const language = preferred || detectLanguage(message, "pt");
  let intent = detectIntent(message);
  let state = detectStateCode(message);
  const mentionsMassachusetts = /rmv|massachusetts|mass\.gov|myrmv/i.test(message);
  if (
    profileState &&
    profileState !== "MA" &&
    !mentionsMassachusetts &&
    (intent === "rmv_renewal" || intent === "rmv_appointment")
  ) {
    intent = "dmv_other";
    state = profileState;
  }
  if (intent === "dmv_other" && !state) state = profileState;
  const config = openaiConfig();

  try {
    if (config) {
      const result = await completeWithOpenAI({
        message,
        language: preferred || language,
        history,
        config,
        dialect,
        countryCode,
        profileState,
      });
      res.json({ ...result, intent: result.intent || intent, state: result.state || state });
      return;
    }

    res.json(buildMockReply({ message, language: preferred || language, intent, history, state }));
  } catch (error) {
    console.error("chat_failed", error.message);
    const fallback = buildMockReply({
      message,
      language: preferred || language,
      intent,
      history,
      state,
    });
    res.json({
      ...fallback,
      source: "mock-fallback",
      warning: "The AI provider was unavailable, so Elpis used the local assistant.",
    });
  }
});

app.listen(port, host, () => {
  console.log(`Elpis API listening on http://${host}:${port} (${openaiConfig() ? "openai" : "mock"} mode)`);
});
