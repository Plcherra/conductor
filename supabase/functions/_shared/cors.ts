const ALLOWED_ORIGINS = new Set([
  "https://helloelpis.com",
  "https://www.helloelpis.com",
]);

export function isAllowedOrigin(origin: string | null): boolean {
  if (!origin) return false;
  if (ALLOWED_ORIGINS.has(origin)) return true;
  try {
    const url = new URL(origin);
    return (
      (url.hostname === "localhost" || url.hostname === "127.0.0.1") &&
      (url.protocol === "http:" || url.protocol === "https:")
    );
  } catch {
    return false;
  }
}

export function corsHeaders(req: Request): HeadersInit {
  const origin = req.headers.get("Origin");
  const headers: Record<string, string> = {
    "Access-Control-Allow-Headers":
      "authorization, x-client-info, apikey, content-type, x-retry-count, traceparent, tracestate, baggage",
    "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
    Vary: "Origin",
  };
  if (origin && isAllowedOrigin(origin)) {
    headers["Access-Control-Allow-Origin"] = origin;
  }
  return headers;
}

export function corsResponse(req: Request, body: BodyInit | null, init: ResponseInit = {}): Response {
  const headers = new Headers(init.headers);
  const cors = corsHeaders(req);
  for (const [key, value] of Object.entries(cors)) {
    headers.set(key, value);
  }
  return new Response(body, { ...init, headers });
}

export function jsonResponse(
  req: Request,
  body: unknown,
  status = 200,
): Response {
  return corsResponse(req, JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

export function handleCors(req: Request): Response | null {
  if (req.method === "OPTIONS") {
    return corsResponse(req, "ok", { status: 200 });
  }
  return null;
}
