import { envelope, serve, sha256Hex } from "../_shared/http.ts";
import { serviceClient } from "../_shared/clients.ts";
import { isLang, toBcp47 } from "../_shared/lang.ts";

const MODEL = "bulbul:v3";
const DEFAULT_SPEAKER = "priya";
const MAX_TEXT = 2500;
const URL_TTL_S = 3600;

serve("speak", async (req, body) => {
  // verify_jwt guards the gateway; this function itself only touches the shared cache.
  if (!req.headers.get("Authorization")) return envelope(null, "unauthorized", 401);
  const key = Deno.env.get("SARVAM_API_KEY");
  const storage = serviceClient()?.storage.from("tts-cache");
  if (!key || !storage) return envelope(null, "not_configured", 503);

  const text = typeof body.text === "string" ? body.text.trim() : "";
  if (!text || text.length > MAX_TEXT) return envelope(null, "bad_text", 400);
  const language = isLang(body.language) ? body.language : "hi";
  const speaker = typeof body.speaker === "string" && /^[a-z_]{2,40}$/.test(body.speaker)
    ? body.speaker
    : DEFAULT_SPEAKER;

  // Content-addressed cache: identical prompts (every screen's greeting) hit Sarvam once.
  const path = `${language}/${await sha256Hex(`${MODEL}|${speaker}|${language}|${text}`)}.wav`;
  const hit = await storage.createSignedUrl(path, URL_TTL_S);
  if (hit.data?.signedUrl) return envelope({ audio_url: hit.data.signedUrl, cached: true });

  const res = await fetch("https://api.sarvam.ai/text-to-speech", {
    method: "POST",
    headers: { "api-subscription-key": key, "Content-Type": "application/json" },
    body: JSON.stringify({ text, language_code: toBcp47(language), speaker, model: MODEL }),
    signal: AbortSignal.timeout(15_000),
  });
  if (!res.ok) return envelope(null, "tts_failed", 502);
  const audio = (await res.json())?.audios?.[0];
  if (typeof audio !== "string") return envelope(null, "tts_failed", 502);

  const bytes = Uint8Array.from(atob(audio), (c) => c.charCodeAt(0));
  const up = await storage.upload(path, bytes, { contentType: "audio/wav", upsert: true });
  if (up.error) return envelope(null, "cache_failed", 502);
  const signed = await storage.createSignedUrl(path, URL_TTL_S);
  if (!signed.data?.signedUrl) return envelope(null, "cache_failed", 502);
  return envelope({ audio_url: signed.data.signedUrl, cached: false });
});
