import { createReadStream, existsSync, statSync } from "node:fs";
import { createServer } from "node:http";
import { extname, join, normalize, resolve, sep } from "node:path";
import { fileURLToPath } from "node:url";

const publicRoot = resolve(fileURLToPath(new URL("../public", import.meta.url)));
const buildRoot = resolve(fileURLToPath(new URL("../build/web", import.meta.url)));
const root = existsSync(join(publicRoot, "index.html")) ? publicRoot : buildRoot;
const port = Number(process.env.PORT || 43191);
const host = process.env.HOST || "0.0.0.0";

const types = {
  ".css": "text/css; charset=utf-8",
  ".html": "text/html; charset=utf-8",
  ".ico": "image/x-icon",
  ".js": "text/javascript; charset=utf-8",
  ".json": "application/json; charset=utf-8",
  ".png": "image/png",
  ".svg": "image/svg+xml",
  ".ttf": "font/ttf",
  ".txt": "text/plain; charset=utf-8",
  ".wasm": "application/wasm",
  ".webp": "image/webp",
  ".xml": "application/xml; charset=utf-8",
};

function safePath(urlPath) {
  const decoded = decodeURIComponent(urlPath.split("?")[0] || "/");
  const relative = decoded === "/" ? "index.html" : decoded.replace(/^\/+/, "");
  const resolved = resolve(root, normalize(relative));
  if (resolved !== root && !resolved.startsWith(root + sep)) return null;
  return resolved;
}

function existingFile(filePath) {
  if (!filePath) return null;
  if (existsSync(filePath) && statSync(filePath).isFile()) return filePath;
  const index = join(filePath, "index.html");
  if (existsSync(index) && statSync(index).isFile()) return index;
  return null;
}

function send(res, status, filePath, method) {
  const type = types[extname(filePath)] || "application/octet-stream";
  res.writeHead(status, {
    "content-type": type,
    "cache-control": filePath.endsWith("index.html")
      ? "no-cache"
      : "public, max-age=60",
  });
  if (method === "HEAD") {
    res.end();
    return;
  }
  createReadStream(filePath).pipe(res);
}

if (!existsSync(join(root, "index.html"))) {
  console.error("Build the web app first with npm run build.");
  process.exit(1);
}

createServer((req, res) => {
  const method = req.method || "GET";
  if (method !== "GET" && method !== "HEAD") {
    res.writeHead(405, { allow: "GET, HEAD" });
    res.end();
    return;
  }

  const urlPath = (req.url || "/").split("?")[0] || "/";
  const requested = safePath(req.url || "/");
  const direct = existingFile(requested);
  if (direct) {
    send(res, 200, direct, method);
    return;
  }

  if (urlPath === "/app" || urlPath.startsWith("/app/")) {
    const appIndex = join(root, "app", "index.html");
    if (existsSync(appIndex)) {
      send(res, 200, appIndex, method);
      return;
    }
  }

  res.writeHead(404, { "content-type": "text/plain; charset=utf-8" });
  res.end("Not found");
}).listen(port, host, () => {
  console.log(`Elpis web listening on http://${host}:${port}`);
});
