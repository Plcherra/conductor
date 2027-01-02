import { mkdtempSync, readFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { spawnSync } from "node:child_process";
import { fileURLToPath } from "node:url";
import test from "node:test";
import assert from "node:assert/strict";

const siteRoot = fileURLToPath(new URL(".", import.meta.url));

test("builds every marketing page in English, Portuguese, and Spanish", () => {
  const out = mkdtempSync(join(tmpdir(), "elpis-site-"));
  const result = spawnSync(process.execPath, ["build.mjs", "--out", out], {
    cwd: siteRoot,
    encoding: "utf8",
  });
  assert.equal(result.status, 0, result.stderr || result.stdout);

  const files = [
    "index.html",
    "privacy/index.html",
    "terms/index.html",
    "contact/index.html",
    "pt/index.html",
    "pt/privacy/index.html",
    "pt/terms/index.html",
    "pt/contact/index.html",
    "es/index.html",
    "es/privacy/index.html",
    "es/terms/index.html",
    "es/contact/index.html",
  ];
  for (const file of files) {
    const html = readFileSync(join(out, file), "utf8");
    assert.match(html, /<html lang="/);
    assert.match(html, /href="\/app\/"/);
  }

  const privacy = readFileSync(join(out, "privacy/index.html"), "utf8");
  assert.match(privacy, /support@helloelpis.com/);
  assert.match(privacy, /https:\/\/helloelpis.com/);
  assert.match(privacy, /Lightning/);
  const home = readFileSync(join(out, "index.html"), "utf8");
  assert.match(home, /Hello Elpis/);
  assert.match(home, /calm guide to life in the United States/);
  assert.doesNotMatch(home, /immigrant/i);
  assert.match(home, /rel="canonical" href="https:\/\/helloelpis.com\/"/);
  const ptHome = readFileSync(join(out, "pt/index.html"), "utf8");
  assert.match(ptHome, /Olá, Elpis/);
  assert.match(ptHome, /guia calmo para a vida nos Estados Unidos/);
  assert.doesNotMatch(ptHome, /imigrante/i);
  const esHome = readFileSync(join(out, "es/index.html"), "utf8");
  assert.match(esHome, /Hola, Elpis/);
  assert.match(esHome, /guía serena para la vida en Estados Unidos/);
  assert.doesNotMatch(esHome, /inmigrante/i);
  assert.match(privacy, /Limited Use/);
  assert.match(privacy, /Supabase Auth/);
  assert.match(privacy, /under 13/);
  assert.match(privacy, /Last updated/);

  assert.match(home, /never asks for a government password/i);
  assert.match(home, /hreflang="pt"/);
  const sitemap = readFileSync(join(out, "sitemap.xml"), "utf8");
  assert.match(sitemap, /https:\/\/helloelpis.com\/privacy/);
  const aasa = readFileSync(join(out, ".well-known/apple-app-site-association"), "utf8");
  assert.match(aasa, /com.helloelpis.app/);
  const assetlinks = readFileSync(join(out, ".well-known/assetlinks.json"), "utf8");
  assert.match(assetlinks, /com.helloelpis.app/);
  const callback = readFileSync(join(out, "auth/callback/index.html"), "utf8");
  assert.match(callback, /com.helloelpis.app:\/\/login-callback/);

  rmSync(out, { recursive: true, force: true });
});
