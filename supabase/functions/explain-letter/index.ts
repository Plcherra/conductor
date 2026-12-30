import { handleCors, jsonResponse } from "../_shared/cors.ts";
import { normalizeLanguage } from "../_shared/language.ts";
import {
  LETTER_SCAN_BUCKET,
  LETTER_SCAN_MAX_BYTES,
  LETTER_SCAN_RATE_LIMIT_PER_HOUR,
  buildLetterPrompt,
  imageDataUrl,
  parseLetterExplanation,
  validateLetterScanPath,
} from "../_shared/letter.ts";
import { AuthError, adminClient, requireUser } from "../_shared/supabase.ts";
import {
  completeChat,
  completeVision,
  completeWithFile,
  deleteXaiFile,
  uploadXaiFile,
} from "../_shared/xai.ts";

async function cleanupExpiredScans(): Promise<void> {
  const admin = adminClient();
  const { data, error } = await admin.rpc("expired_letter_scan_paths", { p_limit: 40 });
  if (error || !data?.length) return;
  const paths = (data as Array<{ storage_path: string }>).map((row) => row.storage_path);
  if (!paths.length) return;
  await admin.storage.from(LETTER_SCAN_BUCKET).remove(paths);
  await admin.from("letter_scans").delete().in("storage_path", paths);
}

async function extractPdfText(bytes: Uint8Array): Promise<string> {
  try {
    const { extractText, getDocumentProxy } = await import("npm:unpdf@1.4.0");
    const pdf = await getDocumentProxy(bytes);
    const result = await extractText(pdf, { mergePages: true });
    const text = Array.isArray(result.text) ? result.text.join("\n") : String(result.text ?? "");
    return text.replace(/\s+/g, " ").trim();
  } catch {
    return "";
  }
}

async function explainPdf(options: {
  apiKey: string;
  system: string;
  bytes: Uint8Array;
}): Promise<string> {
  const extracted = await extractPdfText(options.bytes);
  let fileId: string | null = null;
  try {
    fileId = await uploadXaiFile({
      apiKey: options.apiKey,
      bytes: options.bytes,
      filename: "letter.pdf",
      mimeType: "application/pdf",
    });
    const extra = extracted.length >= 80
      ? `\n\nExtracted text for accuracy:\n${extracted.slice(0, 20000)}`
      : "";
    return await completeWithFile({
      apiKey: options.apiKey,
      system: options.system,
      userText:
        `Explain this PDF letter. Read every page, including scanned pages. Return only the JSON object.${extra}`,
      fileId,
    });
  } catch (error) {
    if (extracted.length >= 80) {
      return await completeChat({
        apiKey: options.apiKey,
        messages: [
          { role: "system", content: options.system },
          {
            role: "user",
            content:
              `Explain this letter from the extracted PDF text. Return only the JSON object.\n\n${
                extracted.slice(0, 20000)
              }`,
          },
        ],
      });
    }
    throw error;
  } finally {
    if (fileId) await deleteXaiFile(options.apiKey, fileId);
  }
}

Deno.serve(async (req) => {
  const cors = handleCors(req);
  if (cors) return cors;
  if (req.method !== "POST") {
    return jsonResponse(req, { error: "method_not_allowed" }, 405);
  }

  try {
    const { user, supabase } = await requireUser(req);
    const payload = await req.json().catch(() => ({})) as { path?: unknown };
    const validated = validateLetterScanPath(payload.path, user.id);
    if (!validated.ok) {
      return jsonResponse(
        req,
        { error: validated.error },
        validated.error === "forbidden_path" ? 403 : 400,
      );
    }

    const { data: reserved, error: rateError } = await supabase.rpc(
      "reserve_letter_scan_rate",
      { p_limit: LETTER_SCAN_RATE_LIMIT_PER_HOUR },
    );
    if (rateError) throw rateError;
    if (reserved !== true) {
      return jsonResponse(req, { error: "rate_limited" }, 429);
    }

    const { data: file, error: downloadError } = await supabase.storage
      .from(LETTER_SCAN_BUCKET)
      .download(validated.path);
    if (downloadError || !file) {
      return jsonResponse(req, { error: "file_not_found" }, 404);
    }
    const bytes = new Uint8Array(await file.arrayBuffer());
    if (!bytes.length) return jsonResponse(req, { error: "empty_file" }, 400);
    if (bytes.length > LETTER_SCAN_MAX_BYTES) {
      return jsonResponse(req, { error: "file_too_large" }, 413);
    }

    await supabase.from("letter_scans").insert({
      user_id: user.id,
      storage_path: validated.path,
      mime_type: validated.mime,
    });

    const { data: profile } = await supabase
      .from("profiles")
      .select("language, display_name, state_code")
      .eq("user_id", user.id)
      .maybeSingle();
    const language = normalizeLanguage(profile?.language);
    const system = buildLetterPrompt({
      language,
      displayName: profile?.display_name,
      stateCode: profile?.state_code,
    });

    const apiKey = Deno.env.get("XAI_API_KEY")?.trim();
    if (!apiKey) {
      return jsonResponse(req, { error: "letter_unavailable" }, 503);
    }

    const raw = validated.mime === "application/pdf"
      ? await explainPdf({ apiKey, system, bytes })
      : await completeVision({
        apiKey,
        system,
        userText: "Explain this photographed or uploaded letter. Return only the JSON object.",
        imageDataUrl: imageDataUrl(validated.mime, bytes),
      });

    const explanation = parseLetterExplanation(raw);
    cleanupExpiredScans().catch(() => undefined);

    return jsonResponse(req, {
      language,
      path: validated.path,
      mimeType: validated.mime,
      explanation,
      caution: explanation.caution,
      source: "grok",
    });
  } catch (error) {
    if (error instanceof AuthError) {
      return jsonResponse(req, { error: "unauthorized" }, 401);
    }
    console.error("explain-letter failed", error);
    return jsonResponse(req, { error: "letter_failed" }, 500);
  }
});
