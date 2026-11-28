# Shikayat

**Bolo apni shikayat. Hum sahi jagah pahunchayenge.**

Shikayat is a voice-first app for civic complaints in India. A person speaks a problem in their own language — water, garbage, roads, streetlights, ration card, Aadhaar, pension — and the app turns that speech into a formal complaint, names the department that should receive it, and keeps a record they can ask about later.

Built for the Scaler × Wispr Flow “India Runs on Voice” hackathon, civic services track.

## The core idea

Most people who need to complain never do. The office is unclear, the form is long and in English, and after filing there is no simple way to know what happened. Appealing is a second confusing process, so they stop.

Shikayat treats speech as the form. The person talks the way they would in a voice note. The app listens, asks only for what is still missing, and writes the formal version for them. It does not guess a lane, a date, or a fact they never said. It does not file the complaint on a government portal. It prepares a portal-ready complaint, a reference ID, and a link, and the person sends it themselves.

The same idea covers what happens after filing. They can ask “meri shikayat ka kya hua?” and hear the status. If nothing has moved for 21 days, the app drafts an appeal that cites the original reference ID, the date, and the department.

Three people shaped the design:

- **Ramesh, 42, Lucknow.** Hindi speaker on a basic Android phone. He reads little and does not know where a water outage should go.
- **Kamala, 67, Madurai.** Tamil only. She uses WhatsApp voice notes. A pension stuck for two months stays stuck because the portal is unusable for her.
- **Sunita, 34, Pune.** Marathi, with some Hindi. Garbage has not been collected for a week, and she does not know whom to call.

CPGRAMS received more than 15.2 lakh grievances in January–July 2026. That number only counts people who managed to file. Local issues sit on separate municipal and state portals most people have never opened.

## How a complaint moves through the app

Every screen speaks its prompt. Text is there for people who also look. Languages are Hindi, English, Tamil, Bengali, Marathi, and Telugu.

```text
Language → Home (mic) → Listening → Understanding
        → Follow-up (0–3 questions) → Summary
        → “Haan” → Saved (reference ID, copy, open portal)
        → My complaints
        → after 21 days → “Appeal?” → draft saved
Fire / crime in progress / medical → stop, call 112
```

1. **Choose a language.** Six large cards, each named in its own script. A tap speaks that name. They can also say “मुझे हिंदी चाहिए”. The choice is remembered, so the next launch skips this screen.
2. **Speak the problem.** One large mic button. Recording stops on its own after a short pause, or when they tap “I’m done”. A live line shows what was heard. “Again” throws that take away.
3. **Understand it.** The transcript becomes a structured complaint: category, place, how long it has been going on, urgency, department, and portal (municipal, state, or CPGRAMS). “Hamari gali mein teen din se paani nahi aa raha, Rohini sector 7” becomes a water complaint for Delhi Jal Board, three days, Rohini Sector 7. A place the person did not say is left blank and asked for.
4. **Ask what is missing.** Up to three short spoken questions. For that water example the app asks whether the whole lane is dry or only their home. “Pata nahi” skips that question. The answer is added to the complaint in their words.
5. **Read it back.** The app speaks a summary: which department, what is wrong, where, and since when. “Haan”, “theek hai”, or “yes” saves it. “Nahi” returns to the mic.
6. **Hand it over.** The success screen shows a reference ID shaped like `SHK-261127-0042`, the formal complaint in English and in their language, **Copy**, and **Open portal**. The copy says the complaint is saved here and they send it on the portal. Shikayat does not submit it.
7. **Check later.** My complaints lists each item with a status: filed, in progress, overdue, appealed, or resolved. A mic on that screen answers “what happened to my complaint?” from that list.
8. **Appeal.** A complaint is due 21 days after it is saved. The hidden demo (long-press the Shikayat wordmark, then **+21 days**) moves the clock forward so this can be shown without waiting. The appeal names the original reference ID, the filing date, and the department. “Haan” saves it. “Not now” leaves the complaint as it is.

**Emergencies are not complaints.** If the person describes a fire, a crime in progress, or a medical emergency, the flow stops. The screen says to call **112**, with buttons for 101 (fire), 108 (ambulance), and 1091 (women). Nothing is saved as a grievance.

Sample complaints (a water outage, a broken streetlight, a stuck ration card) are already on the phone so the list and the appeal demo work before anyone has filed.

## How the pieces fit

The phone app is a voice client. Secrets for Sarvam and the language model stay on the server. The phone only ever receives a Supabase URL and the public anon key, and it still opens if those are missing.

```text
Person speaks
    → on-device speech-to-text (speech_to_text)
    → analyze-complaint Edge Function, when Supabase is configured
         → language model extracts facts, routing_rules picks the department
    → if that call fails or no key is set: on-device extractor + assets/config/routing.json
    → person confirms
    → complaint saved on the phone and, when signed in, in Postgres
    → screen speaks back with on-device text-to-speech (flutter_tts)
```

| Piece | What it does |
|---|---|
| Flutter app | Screens, the complaint state machine, and voice. Riverpod holds state. go_router moves between screens. |
| On-device speech | Listens and speaks even with no network. This is what the mic uses today. |
| `analyze-complaint` | Turns a transcript into structured JSON. Retries once. If the result is not valid JSON, the app uses the on-device extractor. |
| Routing | 11 categories in `routing_rules`, with `assets/config/routing.json` as the copy on the phone. A place name such as Rohini can point water to Delhi Jal Board. |
| Postgres | `profiles`, `complaints`, `complaint_events`, `routing_rules`. Row-level security lets each anonymous user see only their own complaints. |
| Other Edge Functions | `transcribe` and `speak` call Sarvam (Saarika and Bulbul) when `SARVAM_API_KEY` is set. `draft-appeal` writes an appeal from the stored complaint. `check-escalations` marks rows past `due_at` as overdue. |

Without `SARVAM_API_KEY` or `LLM_API_KEY`, those functions answer that they are not configured. The app keeps going: on-device speech, the local extractor, bundled routing, and the sample complaints.

## Tech stack

| Layer | Choice |
|---|---|
| App | Flutter 3, Dart 3, Material 3 |
| UI | Zinc surfaces, saffron accent, Lucide icons, Inter and Noto fonts. 18sp text, 56dp targets |
| State and navigation | Riverpod, go_router |
| Languages | `intl` and ARB files: `hi`, `en`, `ta`, `bn`, `mr`, `te` |
| Voice on device | `speech_to_text`, `flutter_tts` |
| Voice in the cloud | Sarvam AI — Saarika for speech-to-text, Bulbul for text-to-speech, behind Edge Functions |
| Understanding the complaint | An OpenAI-compatible language model behind `analyze-complaint` (OpenAI or Gemini). On-device extractor when that call is unavailable |
| Backend | Supabase: anonymous auth, Postgres with row-level security, Storage, Edge Functions |
| Run everything | Docker Compose serves the web app on port 3000 and starts the local Supabase stack |

## Set it up

You need Git, Docker Desktop (or Docker Engine with Compose), and a browser. A phone build also needs the Flutter SDK.

### 1. Open the app with one command

From the repo root, with Docker running:

```bash
docker compose up
```

Then open **http://localhost:3000**. You should see the Shikayat language screen, then the home screen with the mic. No `.env` file and no API keys are required. The app runs in offline demo mode: on-device speech in the browser where the browser allows it, the local complaint extractor, bundled routing, and three sample complaints.

The first start takes a few minutes. It builds the web app and pulls the Supabase images. The same command starts Postgres, Auth, Storage, and the five Edge Functions from `supabase/`, and applies `supabase/migrations/` and `supabase/seed.sql` the first time. `docker compose down` stops the stack and keeps the data.

### 2. Turn on cloud analysis (optional)

Copy the example env file and fill in only the keys you have. Leave a line blank if you do not have that key.

```bash
cp .env.example .env
```

| Variable | What it unlocks |
|---|---|
| `LLM_API_KEY` | `analyze-complaint` and a model-written appeal. Any OpenAI-compatible key. Set `LLM_BASE_URL` and `LLM_MODEL` for Gemini or another host. Defaults are OpenAI and `gpt-4o-mini`. |
| `SARVAM_API_KEY` | Cloud speech-to-text and text-to-speech in the Edge Functions. |
| `SUPABASE_URL`, `SUPABASE_ANON_KEY` | Where the web app sends complaints. For this local stack, the URL is `http://127.0.0.1:54321` and the anon key is the **Publishable** key printed by the `supabase` service when the stack comes up. |

These two are public client values. Do not put a service-role key or any secret key in `.env`.

The web image bakes `SUPABASE_URL` and `SUPABASE_ANON_KEY` in at build time. After you edit them, rebuild:

```bash
docker compose up --build
```

`SARVAM_API_KEY` and `LLM_API_KEY` are read by the functions at start. Restart the stack after changing them.

### 3. Run it on a phone

The mic and the live demo are meant for a device. Install Flutter, then from the repo root:

```bash
flutter pub get
flutter gen-l10n
flutter run
```

That build has no Supabase keys, so it stays in offline demo mode. To talk to a backend, create `dart_defines.json` in the repo root (it is git-ignored):

```json
{
  "SUPABASE_URL": "http://127.0.0.1:54321",
  "SUPABASE_ANON_KEY": "sb_publishable_..."
}
```

Use the publishable key from `docker compose up`, or from the hosted project’s API settings. Then:

```bash
flutter run --dart-define-from-file=dart_defines.json
```

On the Android emulator the API is `http://10.0.2.2:54321`. On a physical phone use your computer’s LAN address, not `127.0.0.1`. A release APK for sideloading:

```bash
flutter build apk --release --dart-define-from-file=dart_defines.json
```

The file is `build/app/outputs/flutter-apk/app-release.apk`. This project signs that APK with the debug key, which is enough to install on a phone for a demo.

### 4. Hosted Supabase (optional)

The functions and migrations can also live on a hosted project:

```bash
supabase db push
supabase secrets set --env-file supabase/functions/.env
supabase functions deploy analyze-complaint transcribe speak draft-appeal check-escalations
```

Point `dart_defines.json` at that project’s URL and anon key. `supabase/functions/.env.example` lists the same secret names the functions expect. The CLI injects `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `SUPABASE_SERVICE_ROLE_KEY` itself. Do not set those three as secrets.

## Repo map

- `lib/features/` — language pick, recording, complaint flow, my complaints, appeal, demo
- `lib/services/` — speech, analysis, routing, and complaint storage
- `lib/models/` — `Complaint`, `AnalysisResult`, events, routing rules
- `assets/config/routing.json` — the 11 departments, used when the database is unreachable
- `supabase/migrations/` — schema, row-level security, routing seed
- `supabase/functions/` — `transcribe`, `analyze-complaint`, `speak`, `draft-appeal`, `check-escalations`
- `docker-compose.yml` — web app on port 3000 and the local Supabase stack
- `PRD.md`, `ARCHITECTURE.md`, `DESIGN.md` — product, system, and visual spec
