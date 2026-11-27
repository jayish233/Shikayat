import type { Lang } from "./lang.ts";

export type AppealFacts = {
  reference_id: string;
  department: string;
  issue: string;
  filed_on: string; // YYYY-MM-DD
  due_on: string;
  original_complaint_en: string;
  original_complaint_local: string;
  language: Lang;
};

export type Appeal = { appeal_en: string; appeal_local: string };

export const APPEAL_PROMPT = `You write formal appeals for Indian citizens whose government grievance got no response by its due date. Use ONLY the facts given; do not invent names, numbers, laws or events. Never give legal advice. The appeal must cite the reference_id, the filing date (filed_on), the due date (due_on) and the department, then politely request action. Write it in English (appeal_en) and in the user's language (appeal_local, language code given). Respond with JSON only: {"appeal_en": "...", "appeal_local": "..."}.`;

type Template = (f: AppealFacts) => string;

const LOCAL: Record<Lang, Template> = {
  en: (f) => english(f),
  hi: (f) =>
    `विषय: शिकायत ${f.reference_id} पर अपील\n\nमैंने ${f.filed_on} को ${f.department} में शिकायत ${f.reference_id} दर्ज की थी। इस पर ${f.due_on} तक कार्रवाई होनी थी, लेकिन अब तक कोई जवाब नहीं मिला। कृपया जल्द से जल्द कार्रवाई करें।\n\nमूल शिकायत:\n${f.original_complaint_local}`,
  mr: (f) =>
    `विषय: तक्रार ${f.reference_id} बाबत अपील\n\nमी ${f.filed_on} रोजी ${f.department} कडे तक्रार ${f.reference_id} नोंदवली होती. ${f.due_on} पर्यंत कारवाई अपेक्षित होती, पण अद्याप कोणतेही उत्तर मिळाले नाही. कृपया लवकरात लवकर कारवाई करावी.\n\nमूळ तक्रार:\n${f.original_complaint_local}`,
  ta: (f) =>
    `பொருள்: புகார் ${f.reference_id} குறித்த மேல்முறையீடு\n\n${f.filed_on} அன்று ${f.department} இடம் புகார் ${f.reference_id} பதிவு செய்தேன். ${f.due_on} க்குள் நடவடிக்கை எடுக்கப்பட வேண்டியிருந்தது, ஆனால் இதுவரை எந்தப் பதிலும் வரவில்லை. தயவுசெய்து விரைவில் நடவடிக்கை எடுக்கவும்.\n\nமூலப் புகார்:\n${f.original_complaint_local}`,
  bn: (f) =>
    `বিষয়: অভিযোগ ${f.reference_id} সম্পর্কে আপিল\n\nআমি ${f.filed_on} তারিখে ${f.department}-এ অভিযোগ ${f.reference_id} দায়ের করেছিলাম। ${f.due_on} তারিখের মধ্যে ব্যবস্থা নেওয়ার কথা ছিল, কিন্তু এখনও কোনো উত্তর পাইনি। অনুগ্রহ করে দ্রুত ব্যবস্থা নিন।\n\nমূল অভিযোগ:\n${f.original_complaint_local}`,
  te: (f) =>
    `విషయం: ఫిర్యాదు ${f.reference_id} పై అప్పీల్\n\nనేను ${f.filed_on} న ${f.department} కు ఫిర్యాదు ${f.reference_id} నమోదు చేశాను. ${f.due_on} లోగా చర్య తీసుకోవాల్సి ఉంది, కానీ ఇప్పటివరకు ఎలాంటి స్పందన రాలేదు. దయచేసి త్వరగా చర్య తీసుకోండి.\n\nఅసలు ఫిర్యాదు:\n${f.original_complaint_local}`,
};

function english(f: AppealFacts): string {
  return `Subject: Appeal regarding grievance ${f.reference_id}\n\nI filed grievance ${f.reference_id} (${f.issue}) with ${f.department} on ${f.filed_on}. Action was due by ${f.due_on}, but I have received no response. I request you to kindly take action at the earliest.\n\nOriginal complaint:\n${f.original_complaint_en}`;
}

/** Deterministic fallback when the LLM is down: same facts, every supported language. */
export function templateAppeal(f: AppealFacts): Appeal {
  return { appeal_en: english(f), appeal_local: LOCAL[f.language](f) };
}

/** FR-10: an LLM appeal is only accepted if both versions cite the original reference id. */
export function validAppeal(raw: Record<string, unknown> | null, referenceId: string): Appeal | null {
  const en = raw?.appeal_en, local = raw?.appeal_local;
  if (typeof en !== "string" || typeof local !== "string") return null;
  if (!en.includes(referenceId) || !local.includes(referenceId)) return null;
  if (en.length > 6000 || local.length > 6000) return null;
  return { appeal_en: en.trim(), appeal_local: local.trim() };
}
