# LEFT — Shikayat

What's still needed to go live, as of 27 Nov 2026 (deadline: **29 Nov 2026**).

## 1. Keys

You set 4 of these yourself. Supabase sets the other 3 automatically.

### Edge Function secrets
Copy `supabase/functions/.env.example` to `supabase/functions/.env`. That file is git-ignored.

| Key | Required? | Used by | Notes |
|---|---|---|---|
| `SARVAM_API_KEY` | **Yes** | `transcribe`, `speak` | Get it from dashboard.sarvam.ai |
| `LLM_API_KEY` | **Yes** | `analyze-complaint`, `draft-appeal` | OpenAI key (platform.openai.com/api-keys) **or** Gemini key (aistudio.google.com/apikey). Without it, analysis fails and the app falls back to the on-device analyzer |
| `LLM_BASE_URL` | Optional | same | Defaults to `https://api.openai.com/v1`. Gemini: `https://generativelanguage.googleapis.com/v1beta/openai`. To use Claude, port `_shared/llm.ts` to the Anthropic SDK instead of swapping this URL |
| `LLM_MODEL` | Optional | same | Defaults to `gpt-4o-mini` |
| `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY` | Automatic | functions | Supabase sets these. **Don't set them yourself**: the CLI rejects secrets that start with `SUPABASE_` |

### Flutter app
These aren't read from a `.env` file. Pass them at build time with `--dart-define`.

| Key | Where to find it |
|---|---|
| `SUPABASE_URL` | Dashboard → Project Settings → API |
| `SUPABASE_ANON_KEY` | Same page, the anon/publishable key. **Never the service-role key** |

Without these two keys the app still runs, but only in offline demo mode.

## 2. Deploy ✅ done 27 Nov 2026

Project **Shikayat** (`mtagkfexqxyphrvlrbez`): all 3 migrations pushed (seed skipped on purpose), 4 secrets set, 5 functions deployed, anonymous sign-ins on.

Smoke test passed against the hosted project: anonymous sign-in, `routing_rules` read through RLS, `analyze-complaint` on the PRD demo sentence in 2.8s (Gemini JSON mode works; routed to Delhi Jal Board), `check-escalations`.

**Redeployed 28 Nov 2026** (all 5 functions): CORS echoes the browser's requested headers; `analyze-complaint` answers `not_configured` without an LLM key, always asks the PRD demo follow-up for a water outage ("whole lane or only your home?"), and never re-asks a question the user skipped (the app now sends `skipped`). Verified on hosted: demo sentence → 1 follow-up → "poori gali" → no more questions, complaint says "entire lane"; skipping goes straight to the summary.

To redeploy after changes:
```bash
supabase db push --remote --yes
supabase secrets set --env-file supabase/functions/.env --remote --yes
supabase functions deploy analyze-complaint transcribe speak draft-appeal check-escalations --use-api --yes
flutter run --dart-define-from-file=dart_defines.json   # app keys live in dart_defines.json (git-ignored)
```

Not yet tested on the hosted project: the app's save/appeal path (upsert + filed-event trigger + `record_appeal`), `transcribe`, `speak`, `draft-appeal`.

### Local stack for judges ✅ done 27 Nov 2026
`docker compose up` (see README → Run with Docker) boots the stack in `supabase/` via the pinned Supabase CLI: Postgres 17, Auth, Storage, the 5 functions, migrations + seed on first start. Tested from a clean copy of the repo with no secrets present.
- Port fix (28 Nov): SideScreen moved to port 54500 (`SideScreen_port`), so 54321 is free. Compose also hides `supabase/.temp` from the CLI container; otherwise `supabase link` pins local images to hosted versions that aren't published (e.g. PostgREST v17.1).

### Judge port check ✅ done 28 Nov 2026
`docker compose up` also builds and serves the Flutter **web** app on **http://localhost:3000** (`docker/web.Dockerfile`, nginx). Tested from a clean copy with no `.env` and no keys: the language screen and the home screen load with zero console errors. Optional keys go in the root `.env` (see `.env.example`).

## 3. Backend features the app doesn't use yet

The app only calls **`analyze-complaint`**. Everything else still runs on the device:

| Feature | Today | To finish |
|---|---|---|
| Speech-to-text | On-device `speech_to_text` | Add the `record` package, upload audio to `voice-notes/<uid>/…`, then call `transcribe` |
| Text-to-speech | On-device `flutter_tts` | Add `just_audio`, call `speak`, play the returned `audio_url` |
| Appeal draft | Local template (`lib/services/appeal_draft.dart`) | Call `draft-appeal` and keep the local template as the fallback |
| Demo "+21 days" | Client-side only | Also call `check-escalations?now=…` |
| My complaints | Read from device memory only | Read from Supabase. Optionally add live updates (realtime is already on in the database) |

`record` and `just_audio` aren't in `pubspec.yaml` yet.

## 4. Other gaps against the PRD

- [ ] **Complaints are lost on restart.** Complaints and the pending-sync queue live only in memory. This is the most important gap. Fix it with `shared_preferences`, or by reading complaints from the server.
- [ ] **Pre-generated TTS prompts** in `assets/audio/<lang>/` (described in ARCHITECTURE) don't exist yet. Without them, spoken prompts may be slow to start on stage (FR-7).
- [ ] **P1 items not started:** photo attachment, GPS location, WhatsApp share.
- [ ] **Bugs still open** (see `BUGS.md`):
  - Tamil, Bengali and Telugu complaints get English duration units ("3 days") from the offline analyzer.
  - If the server re-assigns a duplicate reference ID, the device still shows the app's own ID.
  - Sarvam's docs aim the quick speech-to-text call at clips under about 30 seconds, but FR-1 allows 60-second recordings.

## 5. Suggested order

1. Deploy and smoke-test what already works: `analyze-complaint` and saving complaints.
2. Keep complaints after an app restart.
3. Use `draft-appeal` and `check-escalations`. Both are in the demo script.
4. Server speech-to-text and text-to-speech, only if time allows. The on-device versions already work for the demo.
