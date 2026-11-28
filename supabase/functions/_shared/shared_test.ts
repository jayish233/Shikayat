// deno test supabase/functions/_shared
import { assert, assertEquals } from "jsr:@std/assert@1";
import { fromBcp47, isLang, toBcp47 } from "./lang.ts";
import { parseJsonObject } from "./llm.ts";
import { route, type Rule, tokenize } from "./routing.ts";
import { EMERGENCY_TEXT, validateExtracted } from "./analysis.ts";
import { type AppealFacts, templateAppeal, validAppeal } from "./appeal.ts";

const routing = JSON.parse(
  await Deno.readTextFile(new URL("../../../assets/config/routing.json", import.meta.url)),
);
const rules = new Map<string, Rule>(routing.rules.map((r: Rule) => [r.category, r]));

Deno.test("lang: maps app codes both ways and rejects prototype keys", () => {
  assertEquals(toBcp47("ta"), "ta-IN");
  assertEquals(fromBcp47("bn-IN"), "bn");
  assertEquals(fromBcp47("gu-IN"), null);
  assertEquals(fromBcp47(null), null);
  assert(!isLang("toString"));
});

Deno.test("tokenize: splits Devanagari on real word boundaries", () => {
  assertEquals(tokenize("रोहिणी सेक्टर 7, दिल्ली!"), ["रोहिणी", "सेक्टर", "7", "दिल्ली"]);
});

Deno.test("route: location hint overrides the base rule (Latin and Devanagari)", () => {
  const latin = route(rules, "water_supply", "Rohini sector 7", "hi");
  assertEquals(latin.department_en, "Delhi Jal Board");
  assertEquals(latin.department, "दिल्ली जल बोर्ड");
  assertEquals(latin.portal_url, "https://djb.gov.in/");
  assertEquals(route(rules, "water_supply", "रोहिणी में पानी नहीं", "en").department, "Delhi Jal Board");
});

Deno.test("route: no substring false positives, multi-word phrases match whole", () => {
  assertEquals(route(rules, "water_supply", "Rohiniville road", "en").department_en, "Municipal water department");
  assertEquals(route(rules, "water_supply", "near New Delhi station", "en").department_en, "Delhi Jal Board");
});

Deno.test("route: unknown category falls back to other", () => {
  assertEquals(route(rules, "nonsense", "", "en").portal, "CPGRAMS");
});

Deno.test("parseJsonObject: accepts fenced JSON, rejects arrays and junk", () => {
  assertEquals(parseJsonObject('```json\n{"a":1}\n```'), { a: 1 });
  assertEquals(parseJsonObject("[1]"), null);
  assertEquals(parseJsonObject("nope"), null);
});

const good = {
  language: "hi", category: "water_supply", sub_issue: "पानी नहीं", sub_issue_en: "No water",
  location_text: "Rohini", since_when: "3 दिन", urgency: "high", missing_fields: [],
  follow_up_question_local: null, formal_complaint_en: "Subject: …", formal_complaint_local: "विषय: …",
  spoken_summary_local: "भेज दूँ?",
};

Deno.test("validateExtracted: accepts a complete result", () => {
  assertEquals(validateExtracted(good, "hi")?.category, "water_supply");
});

Deno.test("validateExtracted: rejects invented categories and missing follow-up", () => {
  assertEquals(validateExtracted({ ...good, category: "traffic" }, "hi"), null);
  assertEquals(validateExtracted({ ...good, missing_fields: ["location_text"] }, "hi"), null);
  assertEquals(validateExtracted({ ...good, formal_complaint_en: "" }, "hi"), null);
});

Deno.test("validateExtracted: caps follow-ups at 3 and falls back on bad language", () => {
  const r = validateExtracted({ ...good, language: "xx", missing_fields: ["a", "b", "c", "d"], follow_up_question_local: "कहाँ?" }, "ta");
  assertEquals(r?.missing_fields.length, 3);
  assertEquals(r?.language, "ta");
});

Deno.test("validateExtracted: emergency never yields a fileable complaint", () => {
  const r = validateExtracted({ ...good, urgency: "emergency", formal_complaint_en: "", missing_fields: ["x"] }, "hi");
  assertEquals(r?.formal_complaint_en, EMERGENCY_TEXT);
  assertEquals(r?.missing_fields, []);
});

const facts: AppealFacts = {
  reference_id: "SHK-261106-0017", department: "Food and Civil Supplies", issue: "Ration card is stuck",
  filed_on: "2026-11-06", due_on: "2026-11-27", original_complaint_en: "Subject: Ration card is stuck.",
  original_complaint_local: "विषय: राशन कार्ड अटका है।", language: "hi",
};

Deno.test("templateAppeal: cites ref id, dates, department in every language", () => {
  for (const language of ["hi", "en", "ta", "bn", "mr", "te"] as const) {
    const a = templateAppeal({ ...facts, language });
    for (const text of [a.appeal_en, a.appeal_local]) {
      for (const fact of [facts.reference_id, facts.filed_on, facts.due_on, facts.department]) {
        assert(text.includes(fact), `${language} missing ${fact}`);
      }
    }
  }
});

Deno.test("validAppeal: rejects an LLM appeal that drops the reference id", () => {
  assertEquals(validAppeal({ appeal_en: "Appeal", appeal_local: "अपील" }, facts.reference_id), null);
  assert(validAppeal({ appeal_en: `Re ${facts.reference_id}`, appeal_local: `${facts.reference_id}` }, facts.reference_id));
});

Deno.test("validateExtracted: water outage asks lane-or-home unless known or skipped", () => {
  const r = validateExtracted(good, "hi");
  assertEquals(r?.missing_fields, ["scope"]);
  assertEquals(r?.follow_up_question_local, "क्या पूरी गली में पानी नहीं आ रहा, या सिर्फ़ आपके घर में?");
  assertEquals(validateExtracted({ ...good, scope: "lane" }, "hi")?.missing_fields, []);
  assertEquals(validateExtracted(good, "hi", ["scope"])?.missing_fields, []);
  assertEquals(validateExtracted({ ...good, category: "roads", scope: "lane" }, "hi")?.scope, null);
});

Deno.test("validateExtracted: a skipped field is never asked again", () => {
  const raw = { ...good, scope: "home", missing_fields: ["location_text", "since_when"], follow_up_question_local: "कहाँ?" };
  const r = validateExtracted(raw, "hi", ["location_text"]);
  assertEquals(r?.missing_fields, ["since_when"]);
  assertEquals(r?.follow_up_question_local, "यह कब से हो रहा है?");
  assertEquals(validateExtracted(raw, "hi")?.follow_up_question_local, "कहाँ?"); // model's own question kept
});
