import { envelope, serve } from "../_shared/http.ts";
import { userClient } from "../_shared/clients.ts";

// The hourly sweep runs in Postgres (pg_cron → mark_overdue). This endpoint is the demo
// "+21 days" button: it fast-forwards the clock for the caller's own complaints only.
serve("check-escalations", async (req, body) => {
  const client = userClient(req);
  if (!client) return envelope(null, "unauthorized", 401);

  const param = new URL(req.url).searchParams.get("now") ?? body.now;
  const now = param == null ? new Date() : new Date(String(param));
  if (Number.isNaN(now.getTime())) return envelope(null, "bad_now", 400);

  const { data, error } = await client.rpc("mark_my_overdue", { p_now: now.toISOString() });
  if (error) return envelope(null, "escalation_failed", 500);
  return envelope({ marked: data ?? 0, now: now.toISOString() });
});
