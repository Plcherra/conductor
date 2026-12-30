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

const STORAGE_REMOVE_LIMIT = 1000;

async function listAll(
  admin: ReturnType<typeof adminClient>,
  prefix: string,
): Promise<Array<{ name: string; created_at?: string | null }>> {
  const items: Array<{ name: string; created_at?: string | null }> = [];
  let offset = 0;
  while (true) {
    const { data } = await admin.storage.from(LETTER_SCAN_BUCKET).list(prefix, {
      limit: STORAGE_REMOVE_LIMIT,
      offset,
    });
    if (!data?.length) break;
    items.push(...data);
    if (data.length < STORAGE_REMOVE_LIMIT) break;
    offset += data.length;
  }
  return items;
}

async function expiredPaths(): Promise<string[]> {
  const admin = adminClient();
  const paths = new Set<string>();

  const { data: tracked } = await admin.rpc("expired_letter_scan_paths", { p_limit: 500 });
  for (const row of (tracked ?? []) as Array<{ storage_path: string }>) {
    if (row.storage_path) paths.add(row.storage_path);
  }

  const cutoff = Date.now() - 7 * 24 * 60 * 60 * 1000;
  const folders = await listAll(admin, "");
  for (const folder of folders) {
    if (!folder.name) continue;
    const files = await listAll(admin, folder.name);
    for (const file of files) {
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
    let deleted = 0;
    for (let index = 0; index < paths.length; index += STORAGE_REMOVE_LIMIT) {
      const batch = paths.slice(index, index + STORAGE_REMOVE_LIMIT);
      const { error: removeError } = await admin.storage.from(LETTER_SCAN_BUCKET).remove(batch);
      if (removeError) throw removeError;
      await admin.from("letter_scans").delete().in("storage_path", batch);
      deleted += batch.length;
    }
    await admin.from("letter_scan_rate_events").delete().lt(
      "created_at",
      new Date(Date.now() - 2 * 24 * 60 * 60 * 1000).toISOString(),
    );
    return jsonResponse(req, { deleted });
  } catch (error) {
    console.error("cleanup-letter-scans failed", error);
    return jsonResponse(req, { error: "cleanup_failed" }, 500);
  }
});
