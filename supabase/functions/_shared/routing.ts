import type { SupabaseClient } from "https://esm.sh/@supabase/supabase-js@2";
import type { Lang } from "./lang.ts";

type Target = {
  department: string;
  department_local: Record<string, string>;
  portal: "municipal" | "state" | "CPGRAMS";
  portal_url: string;
  portal_name: string;
};
export type Hint = Target & { match: string[] };
export type Rule = Target & { category: string; sla_days: number; hints: Hint[] };

export type Routed = {
  department: string;
  department_en: string;
  portal: Target["portal"];
  portal_url: string;
  portal_name: string;
  sla_days: number;
};

/**
 * Lowercased words. Splitting on non-letters (instead of regex \b, which is ASCII-only)
 * gives correct word boundaries for Devanagari, Tamil, Bengali, Telugu too.
 */
export function tokenize(text: string): string[] {
  return text.toLowerCase().split(/[^\p{L}\p{M}\p{N}]+/u).filter(Boolean);
}

/** Whole-word / whole-phrase match: single words are an O(1) set lookup. */
function matches(keyword: string, words: Set<string>, joined: string): boolean {
  const kw = tokenize(keyword);
  if (kw.length === 0) return false;
  if (kw.length === 1) return words.has(kw[0]);
  return joined.includes(` ${kw.join(" ")} `);
}

/** Category → base rule (hash map), then the first location hint whose keyword appears in `text`. */
export function route(rules: Map<string, Rule>, category: string, text: string, lang: Lang): Routed {
  const rule = rules.get(category) ?? rules.get("other");
  if (!rule) throw new Error("routing_unavailable");
  const list = tokenize(text);
  const words = new Set(list);
  const joined = ` ${list.join(" ")} `;
  const hint = rule.hints?.find((h) => h.match.some((k) => matches(k, words, joined)));
  const t: Target = { ...rule, ...hint };
  return {
    department: t.department_local?.[lang] ?? t.department,
    department_en: t.department,
    portal: t.portal,
    portal_url: t.portal_url,
    portal_name: t.portal_name,
    sla_days: rule.sla_days,
  };
}

let cache: { at: number; rules: Map<string, Rule> } | null = null;
const TTL_MS = 5 * 60_000;

/** routing_rules is tiny and rarely changes: memoize per isolate, serve stale on DB errors. */
export async function loadRules(client: SupabaseClient): Promise<Map<string, Rule>> {
  if (cache && Date.now() - cache.at < TTL_MS) return cache.rules;
  const { data, error } = await client.from("routing_rules").select("*");
  if (error || !data?.length) {
    if (cache) return cache.rules;
    throw new Error("routing_unavailable");
  }
  cache = { at: Date.now(), rules: new Map((data as Rule[]).map((r) => [r.category, r])) };
  return cache.rules;
}
