# Shikayat

**Bolo apni shikayat. Hum sahi jagah pahunchayenge.**

Shikayat is a voice-first app for civic complaints in India. A person speaks a problem in their own language — water, garbage, roads, streetlights, ration card, Aadhaar, pension — and the app turns that into a formal complaint, names the department that should receive it, and keeps a record they can ask about later.

Built for the Scaler × Wispr Flow “India Runs on Voice” hackathon, civic services track.

## The problem

A broken streetlight, a lane without water, a stuck ration card, or a pending Aadhaar update rarely becomes a complaint. The office that handles it is unclear, the forms are long and written in English, and after filing there is often no simple way to know what happened. Appealing is a second confusing process, so many people stop.

CPGRAMS received more than 15.2 lakh grievances in January–July 2026, and that number only counts people who managed to file. Local issues sit on separate municipal and state portals that most people have never opened.

The people this is for:

- **Ramesh, 42, Lucknow.** Hindi speaker on a basic Android phone. He reads little and does not know where a water outage should go.
- **Kamala, 67, Madurai.** Tamil only. She uses WhatsApp voice notes. A pension stuck for two months is stuck because the portal is unusable for her.
- **Sunita, 34, Pune.** Marathi, with some Hindi. Garbage has not been collected for a week, and she does not know whom to call.

## How Shikayat helps

The whole path can be done by voice. Text on screen supports what the app already says aloud, in Hindi, English, Tamil, Bengali, Marathi, or Telugu.

1. **Speak the problem.** One large mic button. Free speech, including mixed languages such as Hindi with English place names.
2. **Structure it.** Speech becomes a transcript, then a complaint with category, place, how long it has been going on, and urgency. Missing facts are asked in a short follow-up, up to three questions. The app does not guess a lane, a date, or a department the person never mentioned.
3. **Route it.** A routing table maps the category, and a place such as Rohini, to a department and a portal: municipal, state, or CPGRAMS.
4. **Confirm it.** The app reads a summary aloud. “Haan” files it in the app. “Nahi” starts again.
5. **Hand it over.** The person gets a reference ID (`SHK-YYMMDD-XXXX`), a formal complaint in English and in their language, a copy button, and an **Open portal** link. They send it on the government portal themselves. Shikayat keeps the copy and the reminder.
6. **Follow up.** “Meri shikayat ka kya hua?” is answered out loud from the list on the phone. After 21 days with no outcome, the app offers an appeal that cites the original reference ID, date, and department.

Fire, a crime in progress, or a medical emergency stops this flow. The app tells the person to call **112**, with buttons for 101, 108, and 1091.

A hidden demo (long-press the Shikayat wordmark) loads three sample complaints and a **+21 days** clock so the overdue appeal can be shown without waiting.

## Tech stack

| Layer | Choice |
|---|---|
| App | Flutter 3, Dart 3, Material 3 |
| UI | Zinc surfaces, saffron accent, Lucide icons, Inter and Noto fonts. 18sp text, 56dp targets |
| State and navigation | Riverpod, go_router |
| Languages | `intl` and ARB files: `hi`, `en`, `ta`, `bn`, `mr`, `te` |
| Voice on device | `speech_to_text` for capture, `flutter_tts` for playback |
| Voice in the cloud | Sarvam AI — Saarika for speech-to-text, Bulbul for text-to-speech |
| Understanding the complaint | An LLM (Claude or GPT) behind a Supabase Edge Function, with an on-device extractor when the network or the key is missing |
| Backend | Supabase: anonymous auth, Postgres with row-level security, Storage, Realtime, `pg_cron` |
| Edge Functions | `transcribe`, `analyze-complaint`, `speak`, `draft-appeal`, `check-escalations` |

API keys stay in Edge Function secrets. The phone only holds the Supabase URL and anon key, passed at run time:

```bash
flutter pub get
flutter gen-l10n
flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

With no keys, the app still runs the demo on the phone: on-device speech, the local extractor, bundled routing in `assets/config/routing.json`, and the three sample complaints.

## Run with Docker

```bash
docker compose up
```

Then open **http://localhost:3000**. That is the Shikayat app (language screen, then home). Run the command from the repo root with Docker running. No `.env` and no API keys are needed: without them the app runs in offline demo mode with on-device speech, the local complaint extractor, bundled routing, and three sample complaints. The first start takes a few minutes, because it builds the web app and pulls the Supabase images.

The same command also starts the local Supabase stack from `supabase/` (Postgres, Auth, Storage, the five Edge Functions). It applies `supabase/migrations/` and `supabase/seed.sql` on first start. `docker compose down` stops everything and keeps the data.

**Optional keys.** Copy `.env.example` to `.env` (git-ignored):
- `SARVAM_API_KEY` and `LLM_API_KEY` turn on cloud speech and LLM analysis in the functions.
- `SUPABASE_URL` and `SUPABASE_ANON_KEY` point the web app at a backend. For the local stack that is `http://127.0.0.1:54321` and the **Publishable** key the `supabase` service prints. Run `docker compose up --build` after changing them.
- Never put a service-role or secret key in `.env`.

**Phone (live demo).** Speech and the mic work best on a device:

```bash
flutter run --dart-define-from-file=dart_defines.json
```

`dart_defines.json` (git-ignored) holds `SUPABASE_URL` and `SUPABASE_ANON_KEY`. On the Android emulator use `http://10.0.2.2:54321`; on a physical phone use your computer's LAN IP. Without it, the app still runs in offline demo mode.

## Repo map

- `lib/features/` — language pick, recording, complaint flow, my complaints, appeal, demo
- `lib/services/` — speech, analysis, routing, and complaint storage
- `lib/models/` — `Complaint`, `AnalysisResult`, events, routing rules
- `supabase/migrations/` — schema, row-level security, routing seed
- `supabase/functions/` — the five Edge Functions
- `PRD.md`, `ARCHITECTURE.md`, `DESIGN.md` — product, system, and visual spec
