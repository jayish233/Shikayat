const BCP47 = { hi: "hi-IN", en: "en-IN", ta: "ta-IN", bn: "bn-IN", mr: "mr-IN", te: "te-IN" } as const;

export type Lang = keyof typeof BCP47;

export const isLang = (v: unknown): v is Lang => typeof v === "string" && Object.hasOwn(BCP47, v);

/** App code ("hi") → Sarvam code ("hi-IN"). */
export const toBcp47 = (lang: Lang): string => BCP47[lang];

/** Sarvam code ("ta-IN") → app code ("ta"), or null for languages the app doesn't support. */
export function fromBcp47(code: unknown): Lang | null {
  const short = typeof code === "string" ? code.split("-")[0].toLowerCase() : "";
  return isLang(short) ? short : null;
}
