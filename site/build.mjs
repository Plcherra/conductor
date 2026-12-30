import {
  copyFileSync,
  mkdirSync,
  readFileSync,
  writeFileSync,
} from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

import { copy, languages, legalHtml, termsHtml } from "./content.mjs";

const siteRoot = resolve(fileURLToPath(new URL(".", import.meta.url)));
const repoRoot = resolve(siteRoot, "..");
const config = JSON.parse(readFileSync(join(siteRoot, "config.json"), "utf8"));

const outFlag = process.argv.indexOf("--out");
const outRoot = resolve(
  outFlag >= 0 && process.argv[outFlag + 1]
    ? process.argv[outFlag + 1]
    : join(repoRoot, "public"),
);

const pages = ["home", "privacy", "terms", "contact"];

function prefix(lang) {
  return lang === "en" ? "" : `/${lang}`;
}

function pagePath(lang, page) {
  const base = prefix(lang);
  if (page === "home") return `${base}/` || "/";
  return `${base}/${page}`;
}

function fileFor(lang, page) {
  const rel = pagePath(lang, page).replace(/^\//, "");
  if (!rel) return join(outRoot, "index.html");
  return join(outRoot, rel, "index.html");
}

function escapeHtml(value) {
  return String(value)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

function formatDate(iso, lang) {
  const date = new Date(`${iso}T00:00:00Z`);
  const locale = lang === "pt" ? "pt-BR" : lang === "es" ? "es-US" : "en-US";
  return new Intl.DateTimeFormat(locale, {
    year: "numeric",
    month: "long",
    day: "numeric",
    timeZone: "UTC",
  }).format(date);
}

function hreflang(page) {
  return languages
    .map((lang) => {
      const href = `${config.siteUrl}${pagePath(lang, page)}`;
      const code = lang === "pt" ? "pt" : lang === "es" ? "es" : "en";
      return `<link rel="alternate" hreflang="${code}" href="${href}">`;
    })
    .concat(
      `<link rel="alternate" hreflang="x-default" href="${config.siteUrl}${pagePath("en", page)}">`,
    )
    .join("\n    ");
}

function layout({ lang, page, title, description, body }) {
  const t = copy[lang];
  const canonical = `${config.siteUrl}${pagePath(lang, page)}`;
  const nav = [
    ["home", t.navHome],
    ["privacy", t.navPrivacy],
    ["terms", t.navTerms],
    ["contact", t.navContact],
  ]
    .map(([id, label]) => {
      const current = id === page ? ' aria-current="page"' : "";
      return `<a href="${pagePath(lang, id)}"${current}>${label}</a>`;
    })
    .join("");
  const langs = [
    ["pt", "PT"],
    ["es", "ES"],
    ["en", "EN"],
  ]
    .map(([code, label]) => {
      const current = code === lang ? ' aria-current="true"' : "";
      return `<a href="${pagePath(code, page)}" data-lang="${code}" hreflang="${code}"${current}>${label}</a>`;
    })
    .join("");

  return `<!DOCTYPE html>
<html lang="${t.htmlLang}">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${escapeHtml(title)}</title>
    <meta name="description" content="${escapeHtml(description)}">
    <link rel="canonical" href="${canonical}">
    ${hreflang(page)}
    <meta property="og:title" content="${escapeHtml(title)}">
    <meta property="og:description" content="${escapeHtml(description)}">
    <meta property="og:type" content="website">
    <meta property="og:url" content="${canonical}">
    <meta name="theme-color" content="#125E50">
    <link rel="icon" href="/favicon.svg" type="image/svg+xml">
    <link rel="icon" href="/favicon.png" type="image/png">
    <link rel="apple-touch-icon" href="/apple-touch-icon.png">
    <link rel="preload" href="/fonts/Inter-Regular.ttf" as="font" type="font/ttf" crossorigin>
    <link rel="preload" href="/fonts/Inter-SemiBold.ttf" as="font" type="font/ttf" crossorigin>
    <link rel="stylesheet" href="/site.css">
    <style>
      @font-face { font-family: Inter; src: url("/fonts/Inter-Regular.ttf") format("truetype"); font-weight: 400; font-display: swap; }
      @font-face { font-family: Inter; src: url("/fonts/Inter-Medium.ttf") format("truetype"); font-weight: 500; font-display: swap; }
      @font-face { font-family: Inter; src: url("/fonts/Inter-SemiBold.ttf") format("truetype"); font-weight: 600; font-display: swap; }
      @font-face { font-family: Inter; src: url("/fonts/Inter-Bold.ttf") format("truetype"); font-weight: 700; font-display: swap; }
    </style>
    <script src="/site.js" defer></script>
  </head>
  <body>
    <a class="skip" href="#content">${t.skip}</a>
    <header class="site-header">
      <div class="wrap header-inner">
        <a class="brand" href="${pagePath(lang, "home")}">
          <img src="/lockup.svg" width="92" height="36" alt="${t.brand}">
        </a>
        <nav class="nav" aria-label="${t.navHome}">
          ${nav}
        </nav>
        <div class="lang" role="navigation" aria-label="${t.langLabel}">
          ${langs}
        </div>
        <a class="btn" href="${config.appPath}">${t.openApp}</a>
      </div>
    </header>
    <main id="content">
      ${body}
    </main>
    <footer class="site-footer">
      <div class="wrap footer-inner">
        <p>${t.footerNote}</p>
        <p>
          <a href="${pagePath(lang, "privacy")}">${t.navPrivacy}</a>
          ·
          <a href="${pagePath(lang, "terms")}">${t.navTerms}</a>
          ·
          <a href="mailto:${escapeHtml(config.supportEmail)}">${escapeHtml(config.supportEmail)}</a>
        </p>
      </div>
    </footer>
  </body>
</html>
`;
}

function homeBody(lang) {
  const t = copy[lang];
  const what = t.whatItems
    .map(
      (item) =>
        `<article class="card"><h3>${item.title}</h3><p>${item.body}</p></article>`,
    )
    .join("");
  const steps = t.steps
    .map((item) => `<li><h3>${item.title}</h3><p>${item.body}</p></li>`)
    .join("");
  const never = t.neverItems.map((item) => `<li>${item}</li>`).join("");
  const faqs = t.faqs
    .map(
      (item) =>
        `<details><summary>${item.q}</summary><p>${item.a}</p></details>`,
    )
    .join("");

  return `
    <section class="wrap hero">
      <div>
        <p class="kicker">${t.kicker}</p>
        <h1>${t.heroTitle}</h1>
        <p class="lead">${t.heroLead}</p>
        <div class="hero-actions">
          <a class="btn" href="${config.appPath}">${t.openApp}</a>
          <a class="btn btn-secondary" href="${pagePath(lang, "privacy")}">${t.navPrivacy}</a>
        </div>
      </div>
      <aside class="hero-card">
        <img class="hero-mark" src="/mark.svg" width="96" height="96" alt="">
        <p>${t.heroNote}</p>
      </aside>
    </section>
    <section class="wrap section">
      <h2>${t.whatTitle}</h2>
      <div class="grid-3">${what}</div>
    </section>
    <section class="wrap section">
      <h2>${t.howTitle}</h2>
      <ol class="steps">${steps}</ol>
    </section>
    <section class="wrap section">
      <h2>${t.neverTitle}</h2>
      <article class="card never"><ul>${never}</ul></article>
    </section>
    <section class="wrap section">
      <h2>${t.whoTitle}</h2>
      <p>${t.whoBody}</p>
    </section>
    <section class="wrap section faq">
      <h2>${t.faqTitle}</h2>
      ${faqs}
    </section>
    <section class="wrap cta-band">
      <h2>${t.ctaTitle}</h2>
      <p>${t.ctaBody}</p>
      <p><a class="btn" href="${config.appPath}">${t.openApp}</a></p>
    </section>
  `;
}

function legalBody(lang, kind) {
  const t = copy[lang];
  const title = kind === "privacy" ? t.privacyTitle : t.termsTitle;
  const intro = kind === "privacy" ? t.privacyIntro : t.termsIntro;
  const html = kind === "privacy" ? legalHtml(lang, config) : termsHtml(lang, config);
  return `
    <article class="wrap legal">
      <h1>${title}</h1>
      <p class="meta">${t.lastUpdated}: <time datetime="${config.lastUpdated}">${formatDate(config.lastUpdated, lang)}</time></p>
      <p>${intro}</p>
      ${html}
    </article>
  `;
}

function contactBody(lang) {
  const t = copy[lang];
  const topics = t.contactTopics.map((item) => `<li>${item}</li>`).join("");
  return `
    <article class="wrap legal">
      <h1>${t.contactTitle}</h1>
      <p class="lead">${t.contactLead}</p>
      <div class="contact-box">
        <article class="card">
          <h2>${t.contactEmailLabel}</h2>
          <p><a href="mailto:${escapeHtml(config.supportEmail)}">${escapeHtml(config.supportEmail)}</a></p>
          <p>${escapeHtml(config.legalEntity)} · ${escapeHtml(config.jurisdiction)}</p>
        </article>
        <article class="card">
          <h2>${t.contactTopicsTitle}</h2>
          <ul>${topics}</ul>
          <p>${t.contactNoPassword}</p>
        </article>
      </div>
    </article>
  `;
}

function writePage(lang, page) {
  const t = copy[lang];
  let title = t.homeTitle;
  let description = t.homeDescription;
  let body = homeBody(lang);
  if (page === "privacy") {
    title = `${t.privacyTitle} · Elpis`;
    description = t.privacyIntro;
    body = legalBody(lang, "privacy");
  } else if (page === "terms") {
    title = `${t.termsTitle} · Elpis`;
    description = t.termsIntro;
    body = legalBody(lang, "terms");
  } else if (page === "contact") {
    title = `${t.contactTitle} · Elpis`;
    description = t.contactLead;
    body = contactBody(lang);
  }
  const file = fileFor(lang, page);
  mkdirSync(dirname(file), { recursive: true });
  writeFileSync(file, layout({ lang, page, title, description, body }));
}

function writeMetaFiles() {
  const urls = [];
  for (const lang of languages) {
    for (const page of pages) {
      urls.push(`${config.siteUrl}${pagePath(lang, page)}`);
    }
  }
  writeFileSync(
    join(outRoot, "robots.txt"),
    `User-agent: *\nAllow: /\nSitemap: ${config.siteUrl}/sitemap.xml\n`,
  );
  writeFileSync(
    join(outRoot, "sitemap.xml"),
    `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${urls
      .map((url) => `  <url><loc>${url}</loc></url>`)
      .join("\n")}\n</urlset>\n`,
  );
}

mkdirSync(outRoot, { recursive: true });
for (const name of [
  "site.css",
  "site.js",
  "mark.svg",
  "lockup.svg",
  "favicon.svg",
  "favicon.png",
  "apple-touch-icon.png",
]) {
  copyFileSync(join(siteRoot, "assets", name), join(outRoot, name));
}
mkdirSync(join(outRoot, ".well-known"), { recursive: true });
copyFileSync(
  join(siteRoot, "well-known", "apple-app-site-association"),
  join(outRoot, ".well-known", "apple-app-site-association"),
);
copyFileSync(
  join(siteRoot, "well-known", "assetlinks.json"),
  join(outRoot, ".well-known", "assetlinks.json"),
);
mkdirSync(join(outRoot, "auth", "callback"), { recursive: true });
copyFileSync(
  join(siteRoot, "auth", "callback", "index.html"),
  join(outRoot, "auth", "callback", "index.html"),
);
mkdirSync(join(outRoot, "fonts"), { recursive: true });
for (const name of [
  "Inter-Regular.ttf",
  "Inter-Medium.ttf",
  "Inter-SemiBold.ttf",
  "Inter-Bold.ttf",
]) {
  copyFileSync(join(repoRoot, "assets/fonts", name), join(outRoot, "fonts", name));
}

for (const lang of languages) {
  for (const page of pages) writePage(lang, page);
}
writeMetaFiles();

console.log(`Built the Elpis marketing site into ${outRoot}`);
