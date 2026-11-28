# BUGS — Shikayat

This file documents known bugs, issues, and API key exposure findings from the code review.

## ✅ API Key Exposure — NONE FOUND

The app follows the golden rule from `CLAUDE.md` and `ARCHITECTURE.md`:

> **No API keys in the Flutter app.** Sarvam AI and LLM keys live only in Supabase Edge Function secrets.

- `lib/services/supabase_service.dart` uses `String.fromEnvironment('SUPABASE_URL')` and `String.fromEnvironment('SUPABASE_ANON_KEY')` — these are Supabase connection credentials, not AI keys.
- All Edge Functions (`supabase/functions/`) read their secrets via `Deno.env.get("SARVAM_API_KEY")`, `Deno.env.get("LLM_API_KEY")` — secrets are externalized and **not** in source code.
- The Flutter app never logs or prints audio, phone numbers, or secrets.

## ✅ Fixed bugs (27 Nov 2026)

Regression tests: `test/bugs_test.dart`.

| # | Bug | Root cause | Fix |
|---|-----|-----------|-----|
| 1 | STT/TTS silently fall back to Hindi | Locale read from prefs was never validated | `SettingsController.build` accepts only `AppLocalizations.supportedLocales`; anything else re-opens the language picker |
| 2 | Category substring false positives | `String.contains` matched inside words. Worse than reported: `aage`/`आगे` ("ahead") contained `aag`/`आग` ("fire") and **triggered the 112 emergency screen**; `jaldi` matched `jal` (water) | New `lib/services/text_match.dart` (`Words`): Unicode word split (RegExp `\b` is ASCII-only), `stem*` / `*suffix` for inflected Indic forms. Used for emergency, category, scope and water-negation checks |
| 3 | Remote write errors swallowed | Also: `newLocalId()` wasn't a UUID, so **every** remote insert failed; and a naive retry would duplicate events | `newLocalId()` is UUID v4. `ResilientComplaintRepository` keeps a FIFO retry queue (ordered, drops only permanent SQLSTATE 22/23/42 errors). Remote writes made idempotent: save = one `upsert(ignoreDuplicates)` + DB trigger logs the filed event; appeal = atomic `record_appeal` RPC (migration `20261129000000_idempotent_sync.sql`) |
| 4 | `_since` parsing | No left word boundary: `fifteen days` → **"3 days"**, `anek din` → **"1 day"** (invented facts). `महीने` (common long-ī spelling) never matched. Marathi got Hindi units | Lookbehind boundary, `मह[िी]न`, `दिवस`/`आठवड`, per-language unit table (hi, mr) |
| 5 | `isSkipPhrase` false positives | `contains` (e.g. `জানি নামটা` "I know the name" ⊃ `জানি না`) | Uses `Words`; `parseConfirm` too (`नहीं होगा` no longer counts `हो` as yes) |
| 6 | `languageFromSpeech` false positives | `contains` matches language names as substrings (e.g. "बंगाली" may match `bn` trigger) | Use `Words` class for whole-word matching, consistent with Bug 5 fix |
| 7 | `copyWith` subset | Intentional | Documented: only status/appeal change after filing |

### Still open
- Ta/bn/te local complaints get English duration units from the offline analyzer.
- The sync queue and complaints live in memory only; both are lost on app restart.
- If the server re-assigns a colliding reference id, the device still shows the client-generated one.

## 🔒 Security Checklist — All Clear

- [x] No API keys in Flutter app source
- [x] Edge Function secrets externalized (SARVAM_API_KEY, LLM_API_KEY)
- [x] Supabase anon key used only with RLS policies
- [x] Audio deleted after transcription in Edge Functions
- [x] No raw audio or phone numbers logged
- [x] RLS policies on all database tables
- [x] Input size limits enforced (audio ≤ 2MB, transcript ≤ 2000 chars)

## ✅ Testing

`flutter test`: 22 passed (golden rules + bug regressions). `deno test --no-check --allow-read supabase/functions/_shared`: 12 passed.