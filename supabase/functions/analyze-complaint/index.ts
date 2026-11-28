import { envelope, serve } from "../_shared/http.ts";
import { userClient } from "../_shared/clients.ts";
import { isLang } from "../_shared/lang.ts";
import { chatJson } from "../_shared/llm.ts";
import { loadRules, route } from "../_shared/routing.ts";
import { CATEGORIES, SYSTEM_PROMPT, validateExtracted } from "../_shared/analysis.ts";

const MAX_TRANSCRIPT = 2000;
const MAX_ANSWER = 500;

serve("analyze-complaint", async (req, body) => {
  if (!Deno.env.get("LLM_API_KEY")) return envelope(null, "not_configured", 503); // app falls back to its on-device analyzer
  const client = userClient(req);
  if (!client) return envelope(null, "unauthorized", 401);

  const transcript = typeof body.transcript === "string" ? body.transcript.trim() : "";
  if (!transcript || transcript.length > MAX_TRANSCRIPT) return envelope(null, "bad_transcript", 400);
  const language = isLang(body.language) ? body.language : "hi";
  const answers = (Array.isArray(body.answers) ? body.answers : [])
    .filter((a): a is string => typeof a === "string")
    .slice(0, 3)
    .map((a) => a.slice(0, MAX_ANSWER));
  const skipped = (Array.isArray(body.skipped) ? body.skipped : [])
    .filter((f): f is string => typeof f === "string")
    .slice(0, 4);

  // Start the routing lookup while the LLM thinks; it's cached after the first call anyway.
  const rulesPromise = loadRules(client);
  const raw = await chatJson(SYSTEM_PROMPT, { transcript, language, answers, skipped, categories: CATEGORIES });
  const extracted = validateExtracted(raw, language, skipped);
  const rules = await rulesPromise.catch(() => null);
  if (!extracted) return envelope(null, "invalid_llm", 502); // client retries once, then asks the user to repeat
  if (!rules) return envelope(null, "routing_unavailable", 503);

  // FR-5: department/portal come from routing_rules, never from the model.
  const routed = route(rules, extracted.category, [extracted.location_text, transcript, ...answers].join(" "), extracted.language);
  return envelope({ ...extracted, ...routed });
});
