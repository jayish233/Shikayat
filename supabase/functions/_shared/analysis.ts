import { isLang, type Lang } from "./lang.ts";

export const CATEGORIES = [
  "water_supply", "sanitation", "roads", "streetlights", "drainage",
  "electricity", "ration", "aadhaar", "pension", "police", "other",
] as const;
const URGENCY = ["low", "medium", "high", "emergency"] as const;
const SCOPES = ["lane", "home"] as const;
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
  scope: (typeof SCOPES)[number] | null;
  urgency: (typeof URGENCY)[number];
  missing_fields: string[];
  follow_up_question_local: string | null;
  formal_complaint_en: string;
  formal_complaint_local: string;
  spoken_summary_local: string;
};

export const SYSTEM_PROMPT = `You are a civic grievance assistant for Indian citizens. Understand complaints in any Indian language or code-mixed speech. Extract facts without inventing any; list missing information in missing_fields and write ONE short follow-up question in the user's language. Write a polite, formal, factual complaint in English and in the user's language. Choose category only from the provided list. Never give legal advice. For emergencies (fire, crime in progress, medical), set urgency to "emergency". Respond with JSON only.

Input: { transcript, language, answers (the user's replies to earlier follow-up questions), skipped (fields the user chose not to answer; never list them in missing_fields), categories }.
Return exactly these keys:
- language: the user's language code, one of hi, en, ta, bn, mr, te
- category: one of categories
- sub_issue: short issue in the user's language, or null
- sub_issue_en: the same in English, or null
- location_text: place exactly as the user said it, or null
- since_when: duration as the user said it, or null
- scope: for water_supply only: "lane" if the user or an answer says the whole lane/street/area is affected, "home" if only their own home, else null. "Hamari gali mein" (in our lane) alone does not say which; leave it null
- urgency: low | medium | high | emergency
- missing_fields: subset of ["location_text", "since_when", "sub_issue", "scope"] that the user has not given; [] if complete
- follow_up_question_local: one question in the user's language for the first missing field, or null
- formal_complaint_en, formal_complaint_local: the formal complaint, using only stated facts
- spoken_summary_local: 1-2 sentences in the user's language to read aloud, ending by asking whether to send it`;

// Used when the server changes which field is asked first (a skip, or the scope rule below).
// Same wording as the on-device analyzer, lib/services/local_analyzer.dart _question.
const QUESTIONS: Record<Lang, Record<string, string>> = {
  hi: {
    location_text: "यह कहाँ हो रहा है? मोहल्ला या सेक्टर बताइए।",
    since_when: "यह कब से हो रहा है?",
    sub_issue: "समस्या क्या है? थोड़ा और बताइए।",
    scope: "क्या पूरी गली में पानी नहीं आ रहा, या सिर्फ़ आपके घर में?",
  },
  en: {
    location_text: "Where is this happening? Tell me the area or sector.",
    since_when: "Since when has this been happening?",
    sub_issue: "What exactly is the problem? Tell me a little more.",
    scope: "Is the water out for the whole lane, or only your home?",
  },
  ta: {
    location_text: "இது எங்கே நடக்கிறது? பகுதி அல்லது செக்டரைச் சொல்லுங்கள்.",
    since_when: "இது எப்போதிலிருந்து?",
    sub_issue: "பிரச்சனை என்ன? இன்னும் கொஞ்சம் சொல்லுங்கள்.",
    scope: "தெரு முழுவதும் தண்ணீர் இல்லையா, அல்லது உங்கள் வீட்டில் மட்டும்தானா?",
  },
  bn: {
    location_text: "এটা কোথায় হচ্ছে? এলাকা বা সেক্টর বলুন।",
    since_when: "এটা কবে থেকে হচ্ছে?",
    sub_issue: "সমস্যাটা কী? আরেকটু বলুন।",
    scope: "পুরো গলিতে জল নেই, না শুধু আপনার বাড়িতে?",
  },
  mr: {
    location_text: "हे कुठे होत आहे? परिसर किंवा सेक्टर सांगा.",
    since_when: "हे कधीपासून होत आहे?",
    sub_issue: "समस्या काय आहे? थोडं अधिक सांगा.",
    scope: "संपूर्ण गल्लीत पाणी नाही, की फक्त तुमच्या घरात?",
  },
  te: {
    location_text: "ఇది ఎక్కడ జరుగుతోంది? ప్రాంతం లేదా సెక్టార్ చెప్పండి.",
    since_when: "ఇది ఎప్పటి నుంచి?",
    sub_issue: "సమస్య ఏమిటి? కొంచెం ఎక్కువ చెప్పండి.",
    scope: "వీధంతా నీళ్లు లేవా, లేక మీ ఇంటికేనా?",
  },
};

const str = (v: unknown): string | null =>
  typeof v === "string" && v.trim() ? v.trim().slice(0, MAX_FIELD) : null;

/** Validate model output at the trust boundary. Null means "ask the client to retry". */
export function validateExtracted(
  raw: Record<string, unknown> | null,
  fallbackLang: Lang,
  skipped: readonly string[] = [],
): Extracted | null {
  if (!raw) return null;
  const category = CATEGORIES.find((c) => c === raw.category);
  const urgency = URGENCY.find((u) => u === raw.urgency);
  if (!category || !urgency || !Array.isArray(raw.missing_fields)) return null;

  const language = isLang(raw.language) ? raw.language : fallbackLang;
  const scope = category === "water_supply" ? SCOPES.find((v) => v === raw.scope) ?? null : null;
  const asked = raw.missing_fields.filter((f): f is string => typeof f === "string");
  const missing = asked.filter((f) => !skipped.includes(f) && !(f === "scope" && (scope || category !== "water_supply")));
  // Like the on-device analyzer (and the PRD demo): a water outage asks whether it's the whole lane or only the home.
  if (category === "water_supply" && !scope && !skipped.includes("scope") && !missing.includes("scope")) {
    missing.push("scope");
  }
  missing.splice(MAX_FOLLOW_UPS);
  // The model's question targets its own first field; if we changed which field is first, ask ours instead.
  const question = missing[0] === asked[0]
    ? str(raw.follow_up_question_local)
    : missing.length ? QUESTIONS[language][missing[0]] ?? null : null;
  const base = {
    language,
    category,
    sub_issue: str(raw.sub_issue),
    sub_issue_en: str(raw.sub_issue_en),
    location_text: str(raw.location_text),
    since_when: str(raw.since_when),
    scope,
    urgency,
    follow_up_question_local: question,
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
  if (missing.length > 0 && !question) return null;
  return { ...base, missing_fields: missing, formal_complaint_en: en, formal_complaint_local: local, spoken_summary_local: spoken };
}
