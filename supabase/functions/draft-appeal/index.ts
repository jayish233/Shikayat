import { envelope, serve } from "../_shared/http.ts";
import { userClient } from "../_shared/clients.ts";
import { isLang } from "../_shared/lang.ts";
import { chatJson } from "../_shared/llm.ts";
import { APPEAL_PROMPT, type AppealFacts, templateAppeal, validAppeal } from "../_shared/appeal.ts";

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const day = (iso: string) => new Date(iso).toISOString().slice(0, 10);

serve("draft-appeal", async (req, body) => {
  const id = body.complaint_id;
  if (typeof id !== "string" || !UUID.test(id)) return envelope(null, "complaint_id_required", 400);
  const client = userClient(req);
  if (!client) return envelope(null, "unauthorized", 401);

  // RLS: a user can only appeal their own complaint.
  const { data: c, error } = await client
    .from("complaints")
    .select("reference_id, created_at, due_at, department, category, sub_issue, language, formal_complaint_en, formal_complaint_local")
    .eq("id", id)
    .maybeSingle();
  if (error) return envelope(null, "lookup_failed", 500);
  if (!c) return envelope(null, "not_found", 404);

  const facts: AppealFacts = {
    reference_id: c.reference_id,
    department: c.department,
    issue: c.sub_issue ?? c.category,
    filed_on: day(c.created_at),
    due_on: day(c.due_at),
    original_complaint_en: c.formal_complaint_en,
    original_complaint_local: c.formal_complaint_local,
    language: isLang(c.language) ? c.language : "hi",
  };

  const drafted = validAppeal(await chatJson(APPEAL_PROMPT, facts), c.reference_id);
  return envelope({ ...(drafted ?? templateAppeal(facts)), source: drafted ? "llm" : "template" });
});
