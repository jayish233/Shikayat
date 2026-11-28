# CLAUDE.md — Shikayat

Instructions for AI coding assistants (Claude Code, Cursor) working on this repo. Read this first, then `PRD.md`, `ARCHITECTURE.md` and `DESIGN.md`.

## What we're building
**Shikayat** is a voice-first Flutter app that lets Indian citizens file civic and government complaints (water, garbage, roads, streetlights, ration card, Aadhaar, pension…) by **speaking in their own language**. The app transcribes, structures, routes, drafts a formal complaint, tracks status, and drafts appeals when complaints go overdue.

Built for the **Scaler × Wispr Flow "India Runs on Voice"** hackathon (Civic services track). Round 2 build deadline: **29 Nov 2026**.

## Golden rules
1. **Voice is the main interface.** Every core action must be completable by voice alone. Taps are a backup, never the only way.
2. **The user never has to type or read English.** All UI copy is localized; every screen speaks its prompt aloud.
3. **No API keys in the Flutter app.** Sarvam AI and LLM keys live only in Supabase Edge Function secrets.
4. **Never invent facts in a complaint.** The LLM extracts; missing info is asked for, not guessed.
5. **Emergencies are not grievances.** If urgency = `emergency`, stop the flow and tell the user to call 112.
6. **We do not auto-file to government portals.** We generate a portal-ready complaint + deep link, and simulate status in demo mode. Never claim otherwise in UI copy.
7. **Demo must never break.** Every network call has a fallback (on-device STT/TTS, cached routing JSON, friendly retry).

## Tech stack
- **App:** Flutter 3.x, Dart 3, Material 3 (themed shadcn-style — see `DESIGN.md`)
- **State:** Riverpod (`flutter_riverpod`, code-gen optional)
- **Routing:** `go_router`
- **Audio:** `record` (capture), `just_audio` (playback)
- **Fallbacks:** `speech_to_text`, `flutter_tts`
- **Media/location:** `image_picker`, `geolocator`
- **Models:** `freezed` + `json_serializable`
- **i18n:** `intl` + ARB files (`hi`, `en`, `ta`, `bn`, `mr`, `te`)
- **Backend:** Supabase (Auth, Postgres + RLS, Storage, Edge Functions in TypeScript/Deno, Realtime, pg_cron)
- **AI:** Sarvam AI (`saarika` STT, `bulbul` TTS), LLM (Claude or GPT) via Edge Function

## Repo structure
```
lib/
  main.dart
  core/            # theme (shadcn tokens), router, constants, l10n, widgets/ (Button, Card, Badge…)
  features/
    onboarding/    # language pick (spoken)
    record/        # mic screen, waveform, recorder controller
    complaint/     # follow-up Qs, summary + confirm, success
    my_complaints/ # list, detail, status timeline
    escalation/    # appeal flow
    demo/          # seeded data, +21 days clock
  services/        # supabase_service, stt_service, tts_service, llm_service, location_service
  models/          # freezed models (Complaint, AnalysisResult, ComplaintEvent, RoutingRule)
l10n/              # app_hi.arb, app_en.arb, …
assets/config/routing.json
supabase/
  migrations/      # schema, RLS, seed
  functions/       # transcribe, analyze-complaint, speak, draft-appeal, check-escalations
```

## Commands
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # freezed/json
flutter gen-l10n
flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...

supabase start                     # local stack
supabase db reset                  # apply migrations + seed
supabase functions serve           # local edge functions
supabase secrets set SARVAM_API_KEY=... LLM_API_KEY=...
supabase functions deploy <name>
```

## Task: judge startup checklist (28 Nov 2026)

Judges clone the public repo and run `docker compose up`. They then open the published port in a browser. If that page is not the Shikayat main screen, the build stops. Fix the open items below. Do not commit `dart_defines.json`, `supabase/functions/.env`, or any service-role key.

Checked against https://github.com/jayish233/Shikayat. Items 2–5 fixed locally on 28 Nov 2026; push to GitHub so the public repo matches:

| # | Rule | Status |
|---|---|---|
| 1 | GitHub project is public | Pass. `visibility: PUBLIC`. |
| 2 | Root `docker-compose.yml`, one command starts the app | Pass (28 Nov). `docker compose up` builds and serves the Flutter web app (`web` service, `docker/web.Dockerfile`, nginx) and also starts the local Supabase stack (`supabase` service). |
| 3 | A published port shows the app, not a default server page | Pass (28 Nov). `web` publishes `3000:3000`; `http://localhost:3000` shows the language screen, then home. Unknown paths also return the app (SPA fallback), never an nginx page. |
| 4 | Main screen with no secret keys | Pass (28 Nov). Tested from a clean clone with no `.env` and no keys: language and home screens load in Chrome with zero console errors, in offline demo mode (on-device speech, local extractor, sample complaints). Functions answer `not_configured` without Sarvam/LLM keys. |
| 5 | `.env.example`, and the app starts with no `.env` | Pass (28 Nov). Root `.env.example` lists `SARVAM_API_KEY`, `LLM_API_KEY`, `SUPABASE_URL`, `SUPABASE_ANON_KEY` (plus optional `LLM_BASE_URL`, `LLM_MODEL`). Compose and the UI start without a `.env`. |
| 6 | About 300 lines of hackathon code, not a starter template | Pass. `lib/` is about 3,900 lines of Dart across 45 files, plus the Edge Functions and migrations. |

**Do this:**

1. Serve the real app from Docker on port 3000 (`ports: - "3000:3000"`). `http://localhost:3000` must be the Shikayat language / home screen, not the Flutter demo counter, not Supabase Studio, and not an nginx welcome page.
2. That screen must come up when `SARVAM_API_KEY` and `LLM_API_KEY` are unset. Keep the on-device speech fallback and the local complaint extractor. Do not block startup on those keys.
3. Add a root `.env.example` with placeholder names only (`SARVAM_API_KEY=`, `LLM_API_KEY=`, `SUPABASE_URL=`, `SUPABASE_ANON_KEY=`). The stack and the UI must still start if the judge never copies it to `.env`.
4. Keep `docker compose up` as the only command a judge needs. Phone `flutter run` can stay documented for the live demo, but it cannot be required for the port check.
5. Update the README "Run with Docker" section so the first instruction is `docker compose up` and then open `http://localhost:3000`.

**Status: done 28 Nov 2026** (verified from a clean clone; see README "Run with Docker").

**Done when:** from a clean clone, with no `.env` and no API keys, `docker compose up` prints that the app is on port 3000, and that URL shows the Shikayat main screen.

## Coding conventions
- Feature-first folders; each feature has `view/`, `controller/` (Riverpod Notifier), `widgets/`.
- Use shared design-system widgets from `lib/core/widgets/` — don't hand-style buttons/cards per screen.
- All user-facing strings go through `AppLocalizations`. No hard-coded copy in widgets.
- Validate all LLM output with freezed `fromJson` inside try/catch; on failure, retry once, then fall back to a "please say that again" prompt.
- Keep widgets under ~150 lines; extract sub-widgets.
- Async errors surface as a spoken + visual toast, never a raw exception.
- Edge Functions: validate input, return `{ data, error }`, never log audio or phone numbers.

## Definition of done (per feature)
- Works end-to-end by voice only
- Speaks its prompt on screen open; replay button present
- Localized in at least `hi` and `en`
- Handles offline / API failure gracefully
- Meets accessibility rules in `DESIGN.md` (18sp text, 56dp targets, Semantics labels)

## Don'ts
- Don't add login walls — anonymous auth only for the MVP.
- Don't add features outside `PRD.md` scope before the demo flow is solid.
- Don't use small text links, tiny icons, or long forms.
- Don't store raw audio longer than needed (delete after transcription unless the user attaches it).
