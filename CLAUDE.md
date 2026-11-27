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
