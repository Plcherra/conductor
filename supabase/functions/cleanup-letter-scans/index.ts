import { handleCors, jsonResponse } from "../_shared/cors.ts";
import { LETTER_SCAN_BUCKET } from "../_shared/letter.ts";
import { adminClient, secretKey } from "../_shared/supabase.ts";

function authorized(req: Request): boolean {
  const cronSecret = Deno.env.get("LETTER_SCAN_CRON_SECRET")?.trim();
  const headerSecret = req.headers.get("x-cron-secret")?.trim();
  if (cronSecret && headerSecret && headerSecret === cronSecret) return true;

  const authorization = req.headers.get("Authorization") ?? "";
  const token = authorization.replace(/^Bearer\s+/i, "").trim();
  const service = secretKey();
  return Boolean(service) && token === service;
}

async function expiredPaths(): Promise<string[]> {
  const admin = adminClient();
  const paths = new Set<string>();

  const { data: tracked } = await admin.rpc("expired_letter_scan_paths", { p_limit: 500 });
  for (const row of (tracked ?? []) as Array<{ storage_path: string }>) {
    if (row.storage_path) paths.add(row.storage_path);
  }

  const cutoff = Date.now() - 7 * 24 * 60 * 60 * 1000;
  const { data: folders } = await admin.storage.from(LETTER_SCAN_BUCKET).list("", {
    limit: 1000,
  });
  for (const folder of folders ?? []) {
    if (!folder.name) continue;
    const { data: files } = await admin.storage.from(LETTER_SCAN_BUCKET).list(folder.name, {
      limit: 1000,
    });
    for (const file of files ?? []) {
      const created = file.created_at ? Date.parse(file.created_at) : NaN;
      if (!file.name || Number.isNaN(created) || created > cutoff) continue;
      paths.add(`${folder.name}/${file.name}`);
    }
  }
  return [...paths];
}

Deno.serve(async (req) => {
  const cors = handleCors(req);
  if (cors) return cors;
  if (req.method !== "POST") {
    return jsonResponse(req, { error: "method_not_allowed" }, 405);
  }
  if (!authorized(req)) {
    return jsonResponse(req, { error: "unauthorized" }, 401);
  }

  try {
    const admin = adminClient();
    const paths = await expiredPaths();
    if (paths.length) {
      const { error: removeError } = await admin.storage.from(LETTER_SCAN_BUCKET).remove(paths);
      if (removeError) throw removeError;
      await admin.from("letter_scans").delete().in("storage_path", paths);
    }
    await admin.from("letter_scan_rate_events").delete().lt(
      "created_at",
      new Date(Date.now() - 2 * 24 * 60 * 60 * 1000).toISOString(),
    );
    return jsonResponse(req, { deleted: paths.length });
  } catch (error) {
    console.error("cleanup-letter-scans failed", error);
    return jsonResponse(req, { error: "cleanup_failed" }, 500);
  }
});
