type Json = Record<string, unknown>;

/** Strict JSON object from model text; tolerates a ```json fence. */
export function parseJsonObject(text: unknown): Json | null {
  if (typeof text !== "string") return null;
  const unfenced = text.trim().replace(/^```(?:json)?\s*/i, "").replace(/\s*```$/, "");
  try {
    const value = JSON.parse(unfenced);
    return value && typeof value === "object" && !Array.isArray(value) ? value as Json : null;
  } catch {
    return null;
  }
}

/**
 * One chat call to any OpenAI-compatible endpoint (OpenAI, or Claude via LLM_BASE_URL).
 * Returns null on any failure so callers pick their own fallback.
 */
export async function chatJson(system: string, user: unknown, timeoutMs = 15_000): Promise<Json | null> {
  const key = Deno.env.get("LLM_API_KEY");
  if (!key) return null;
  // Providers document the base URL with and without a trailing slash; "//chat/completions" 404s.
  const base = (Deno.env.get("LLM_BASE_URL") ?? "https://api.openai.com/v1").replace(/\/+$/, "");
  try {
    const res = await fetch(`${base}/chat/completions`, {
      method: "POST",
      headers: { Authorization: `Bearer ${key}`, "Content-Type": "application/json" },
      body: JSON.stringify({
        model: Deno.env.get("LLM_MODEL") ?? "gpt-4o-mini",
        response_format: { type: "json_object" },
        messages: [
          { role: "system", content: system },
          { role: "user", content: JSON.stringify(user) },
        ],
      }),
      signal: AbortSignal.timeout(timeoutMs),
    });
    if (!res.ok) return null;
    const payload = await res.json();
    return parseJsonObject(payload?.choices?.[0]?.message?.content);
  } catch {
    return null;
  }
}
