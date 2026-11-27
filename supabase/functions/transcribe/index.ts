import { envelope, serve } from "../_shared/http.ts";
import { userClient } from "../_shared/clients.ts";
import { fromBcp47, isLang, toBcp47 } from "../_shared/lang.ts";

const MAX_BYTES = 2 * 1024 * 1024;
const MAX_TRANSCRIPT = 2000;

serve("transcribe", async (req, body) => {
  const key = Deno.env.get("SARVAM_API_KEY");
  if (!key) return envelope(null, "not_configured", 503);
  const client = userClient(req);
  if (!client) return envelope(null, "unauthorized", 401);

  const path = body.audio_path;
  if (typeof path !== "string" || !path || path.length > 500 || path.includes("..")) {
    return envelope(null, "audio_path_required", 400);
  }
  const hint = isLang(body.language_hint) ? body.language_hint : null;

  // Downloaded as the caller: storage RLS only allows "<own user id>/..." paths.
  const bucket = client.storage.from("voice-notes");
  const { data: audio, error } = await bucket.download(path);
  if (error || !audio) return envelope(null, "audio_missing", 404);

  try {
    if (audio.size > MAX_BYTES) return envelope(null, "audio_too_large", 413);

    const form = new FormData();
    form.append("file", audio, path.split("/").pop() ?? "complaint.m4a");
    form.append("model", "saaras:v4");
    form.append("mode", "transcribe");
    form.append("language_code", hint ? toBcp47(hint) : "unknown");

    const stt = await fetch("https://api.sarvam.ai/speech-to-text", {
      method: "POST",
      headers: { "api-subscription-key": key },
      body: form,
      signal: AbortSignal.timeout(20_000),
    });
    if (!stt.ok) return envelope(null, "stt_failed", 502);
    const payload = await stt.json();
    const transcript = String(payload.transcript ?? "").trim().slice(0, MAX_TRANSCRIPT);
    if (!transcript) return envelope(null, "empty_transcript", 422);

    return envelope({
      transcript,
      language: fromBcp47(payload.language_code) ?? hint ?? "hi",
      // Sarvam has no transcript confidence; language_probability is only set when auto-detecting.
      confidence: typeof payload.language_probability === "number" ? payload.language_probability : null,
    });
  } finally {
    // Privacy: raw audio never outlives the request, success or not. The app keeps its local copy for retries.
    await bucket.remove([path]).catch(() => {});
  }
});
