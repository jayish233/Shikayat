import { createClient, type SupabaseClient } from "https://esm.sh/@supabase/supabase-js@2";

const options = { auth: { persistSession: false, autoRefreshToken: false } };

/** Client acting as the caller, so RLS applies. Null when the request has no bearer token. */
export function userClient(req: Request): SupabaseClient | null {
  const url = Deno.env.get("SUPABASE_URL");
  const anon = Deno.env.get("SUPABASE_ANON_KEY");
  const auth = req.headers.get("Authorization");
  if (!url || !anon || !auth?.startsWith("Bearer ")) return null;
  return createClient(url, anon, { ...options, global: { headers: { Authorization: auth } } });
}

/** Bypasses RLS. Only for shared server-owned data (TTS cache). */
export function serviceClient(): SupabaseClient | null {
  const url = Deno.env.get("SUPABASE_URL");
  const key = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!url || !key) return null;
  return createClient(url, key, options);
}
