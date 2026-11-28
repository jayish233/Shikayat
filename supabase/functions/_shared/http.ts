export const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

export function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

export function envelope(data: unknown, error: string | null = null, status = 200): Response {
  return json({ data, error }, status);
}

export type Body = Record<string, unknown>;

/** Shared entry point: CORS preflight, JSON body parsing, and a catch-all that never leaks details. */
export function serve(name: string, handler: (req: Request, body: Body) => Promise<Response>) {
  Deno.serve(async (req) => {
    if (req.method === "OPTIONS") {
      // The web app's supabase-js may send extra x-* headers; allow whatever the preflight asks for.
      const asked = req.headers.get("Access-Control-Request-Headers");
      return new Response("ok", {
        headers: { ...corsHeaders, ...(asked ? { "Access-Control-Allow-Headers": asked } : {}) },
      });
    }
    let body: Body = {};
    if (req.method === "POST") {
      try {
        const parsed = await req.json();
        if (!parsed || typeof parsed !== "object" || Array.isArray(parsed)) {
          return envelope(null, "invalid_json", 400);
        }
        body = parsed as Body;
      } catch {
        return envelope(null, "invalid_json", 400);
      }
    }
    try {
      return await handler(req, body);
    } catch (e) {
      // Name only: messages can carry user text, and we never log transcripts or audio.
      console.error(`${name}: unhandled ${e instanceof Error ? e.name : "error"}`);
      return envelope(null, "internal", 500);
    }
  });
}

export async function sha256Hex(text: string): Promise<string> {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text));
  return Array.from(new Uint8Array(digest), (b) => b.toString(16).padStart(2, "0")).join("");
}
