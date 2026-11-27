import { isLang, type Lang } from "./lang.ts";

export const CATEGORIES = [
  "water_supply", "sanitation", "roads", "streetlights", "drainage",
  "electricity", "ration", "aadhaar", "pension", "police", "other",
] as const;
const URGENCY = ["low", "medium", "high", "emergency"] as const;
const MAX_FIELD = 4000;
const MAX_FOLLOW_UPS = 3;

export const EMERGENCY_TEXT = "EMERGENCY: this is not a grievance. Please call 112 now.";

export type Extracted = {
  language: Lang;
  category: (typeof CATEGORIES)[number];
  sub_issue: string | null;
  sub_issue_en: string | null;
  location_text: string | null;
  since_when: string | null;
  urgency: (typeof URGENCY)[number];
  missing_fields: string[];
  follow_up_question_local: string | null;
  formal_complaint_en: string;
  formal_complaint_local: string;
  spoken_summary_local: string;
};

export const SYSTEM_PROMPT = `You are a civic grievance assistant for Indian citizens. Understand complaints in any Indian language or code-mixed speech. Extract facts without inventing any; list missing information in missing_fields and write ONE short follow-up question in the user's language. Write a polite, formal, factual complaint in English and in the user's language. Choose category only from the provided list. Never give legal advice. For emergencies (fire, crime in progress, medical), set urgency to "emergency". Respond with JSON only.

Input: { transcript, language, answers (the user's replies to earlier follow-up questions), categories }.
Return exactly these keys:
- language: the user's language code, one of hi, en, ta, bn, mr, te
- category: one of categories
- sub_issue: short issue in the user's language, or null
- sub_issue_en: the same in English, or null
- location_text: place exactly as the user said it, or null
- since_when: duration as the user said it, or null
- urgency: low | medium | high | emergency
- missing_fields: subset of ["location_text", "since_when", "sub_issue"] that the user has not given; [] if complete
- follow_up_question_local: one question in the user's language for the first missing field, or null
- formal_complaint_en, formal_complaint_local: the formal complaint, using only stated facts
- spoken_summary_local: 1-2 sentences in the user's language to read aloud, ending by asking whether to send it`;

const str = (v: unknown): string | null =>
  typeof v === "string" && v.trim() ? v.trim().slice(0, MAX_FIELD) : null;

/** Validate model output at the trust boundary. Null means "ask the client to retry". */
export function validateExtracted(raw: Record<string, unknown> | null, fallbackLang: Lang): Extracted | null {
  if (!raw) return null;
  const category = CATEGORIES.find((c) => c === raw.category);
  const urgency = URGENCY.find((u) => u === raw.urgency);
  if (!category || !urgency || !Array.isArray(raw.missing_fields)) return null;

  const missing = raw.missing_fields.filter((f): f is string => typeof f === "string").slice(0, MAX_FOLLOW_UPS);
  const base = {
    language: isLang(raw.language) ? raw.language : fallbackLang,
    category,
    sub_issue: str(raw.sub_issue),
    sub_issue_en: str(raw.sub_issue_en),
    location_text: str(raw.location_text),
    since_when: str(raw.since_when),
    urgency,
    follow_up_question_local: str(raw.follow_up_question_local),
  };

  // Golden rule 5: an emergency is never drafted as a complaint. Fill required strings so clients still parse it.
  if (urgency === "emergency") {
    return {
      ...base,
      missing_fields: [],
      follow_up_question_local: null,
      formal_complaint_en: EMERGENCY_TEXT,
      formal_complaint_local: EMERGENCY_TEXT,
      spoken_summary_local: str(raw.spoken_summary_local) ?? EMERGENCY_TEXT,
    };
  }

  const en = str(raw.formal_complaint_en);
  const local = str(raw.formal_complaint_local);
  const spoken = str(raw.spoken_summary_local);
  if (!en || !local || !spoken) return null;
  if (missing.length > 0 && !base.follow_up_question_local) return null;
  return { ...base, missing_fields: missing, formal_complaint_en: en, formal_complaint_local: local, spoken_summary_local: spoken };
}
