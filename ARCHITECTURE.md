# ARCHITECTURE — Shikayat

## 1. Overview
```mermaid
flowchart LR
  U[User voice] --> APP[Flutter app]
  APP -- audio --> ST[(Storage: voice-notes)]
  APP -- invoke --> EF1[Edge fn: transcribe]
  EF1 --> SARVAM1[Sarvam STT saarika]
  APP -- transcript --> EF2[Edge fn: analyze-complaint]
  EF2 --> LLM[LLM: Claude / GPT]
  EF2 --> RR[(routing_rules)]
  APP -- text --> EF3[Edge fn: speak]
  EF3 --> SARVAM2[Sarvam TTS bulbul]
  APP <--> DB[(Postgres: complaints, events)]
  CRON[pg_cron: mark_overdue] --> DB
  APP -- demo +21d --> EF5[Edge fn: check-escalations] --> DB
  APP -- invoke --> EF4[Edge fn: draft-appeal] --> LLM
  DB -- realtime --> APP
```

**Principle:** the Flutter app is a thin, voice-driven client. All AI calls and secrets live in Supabase Edge Functions.

## 2. Flutter app layers
```
View (widgets)  →  Controller (Riverpod Notifier)  →  Service  →  Supabase / platform
```
| Layer | Responsibility |
|---|---|
| **View** | Renders state, plays prompts on mount, no business logic |
| **Controller** | Flow state machine per feature (e.g. `ComplaintFlowController`) |
| **Service** | `SttService`, `TtsService`, `LlmService`, `SupabaseService`, `LocationService` |
| **Models** | freezed: `AnalysisResult`, `Complaint`, `ComplaintEvent`, `RoutingRule` |

### Complaint flow state machine
```mermaid
stateDiagram-v2
  [*] --> idle
  idle --> recording: tap mic
  recording --> transcribing: silence / stop
  transcribing --> analyzing
  analyzing --> emergency: urgency = emergency
  analyzing --> followUp: missing_fields not empty
  followUp --> recording: answer question
  analyzing --> summary: complete
  summary --> saving: "haan"
  summary --> idle: "nahi" (re-record)
  saving --> success
  success --> [*]
  emergency --> [*]
```
Any state → `error` on failure → spoken retry → back to previous state.

### Key providers
- `localeProvider` — current language (persisted via `shared_preferences`)
- `complaintFlowProvider` — `Notifier<ComplaintFlowState>`
- `myComplaintsProvider` — `StreamProvider` over Supabase realtime
- `demoClockProvider` — offset in days for demo mode

## 3. Services & fallbacks
| Service | Primary | Fallback |
|---|---|---|
| STT | `transcribe` edge fn (Sarvam saarika) | `speech_to_text` on-device |
| TTS | `speak` edge fn (Sarvam bulbul) → `just_audio` | `flutter_tts` |
| Analysis | `analyze-complaint` edge fn | 1 retry → spoken "please repeat" |
| Routing | `routing_rules` table | `assets/config/routing.json` |
| TTS caching | Static prompts pre-generated per language in `assets/audio/<lang>/` | — |

## 4. Database schema
```sql
create table profiles (
  id uuid primary key references auth.users on delete cascade,
  preferred_language text not null default 'hi',
  created_at timestamptz default now()
);

create type complaint_status as enum ('draft','filed','in_progress','overdue','appealed','resolved','closed');
create type urgency_level as enum ('low','medium','high','emergency');

create table complaints (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  reference_id text unique not null,               -- SHK-YYMMDD-XXXX
  raw_transcript text not null,
  language text not null,
  category text not null,
  sub_issue text,
  location_text text,
  lat double precision,
  lng double precision,
  since_when text,
  urgency urgency_level not null default 'medium',
  department text not null,
  portal text not null check (portal in ('municipal','state','CPGRAMS')),
  portal_url text,
  formal_complaint_en text not null,
  formal_complaint_local text not null,
  photo_url text,
  status complaint_status not null default 'filed',
  created_at timestamptz default now(),
  due_at timestamptz default now() + interval '21 days'
);

create table complaint_events (
  id uuid primary key default gen_random_uuid(),
  complaint_id uuid not null references complaints on delete cascade,
  type text not null,              -- status_change | appeal | note
  status complaint_status,
  body text,
  created_at timestamptz default now()
);

create table routing_rules (
  category text primary key,
  department text not null,
  portal text not null,
  portal_url text not null,
  sla_days int not null default 21
);
```

### Row Level Security
```sql
alter table complaints enable row level security;
create policy "own complaints" on complaints
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

alter table complaint_events enable row level security;
create policy "own events" on complaint_events
  for all using (exists (select 1 from complaints c where c.id = complaint_id and c.user_id = auth.uid()));

alter table routing_rules enable row level security;
create policy "read routing" on routing_rules for select using (true);
```

### Storage
- `voice-notes` (private) — deleted by `transcribe` after success
- `complaint-photos` (private, signed URLs)

## 5. Edge Functions (TypeScript/Deno)
All return `{ data, error }`. Secrets: `SARVAM_API_KEY`, `LLM_API_KEY`, `LLM_MODEL`.

| Function | Input | Output |
|---|---|---|
| `transcribe` | `{ audio_path, language_hint? }` | `{ transcript, language, confidence }` |
| `analyze-complaint` | `{ transcript, language, prior?: AnalysisResult, answers?: string[] }` | `AnalysisResult` |
| `speak` | `{ text, language, speaker? }` | `{ audio_url }` (cached by hash) |
| `draft-appeal` | `{ complaint_id }` | `{ appeal_en, appeal_local }` |
| `check-escalations` | `?now=` (demo) | calls `mark_my_overdue(now)`: marks the **caller's own** `filed/in_progress` past `due_at` → `overdue` + event. The hourly sweep is pg_cron → `mark_overdue()` in SQL, not this function |

### `AnalysisResult` schema
```json
{
  "language": "hi",
  "category": "water_supply",
  "sub_issue": "no water supply",
  "location_text": "Rohini Sector 7, Delhi",
  "since_when": "3 days",
  "urgency": "high",
  "missing_fields": [],
  "follow_up_question_local": null,
  "department": "Delhi Jal Board",
  "portal": "municipal",
  "formal_complaint_en": "…",
  "formal_complaint_local": "…",
  "spoken_summary_local": "…"
}
```

### LLM system prompt
> You are a civic grievance assistant for Indian citizens. Understand complaints in any Indian language or code-mixed speech. Extract facts without inventing any; list missing information in missing_fields and write ONE short follow-up question in the user's language. Write a polite, formal, factual complaint in English and in the user's language. Choose category only from the provided list. Never give legal advice. For emergencies (fire, crime in progress, medical), set urgency to "emergency". Respond with JSON only.

## 6. Escalation
```
pg_cron (hourly) → mark_overdue() (SQL, service-only) → status = overdue + event
App (on open / realtime) sees overdue → speaks "Appeal karein?" → draft-appeal → status = appealed
Demo mode: demoClockProvider adds N days client-side and calls check-escalations with ?now= override
```

## 7. Security & privacy
- Anonymous Supabase auth; no names required
- Keys only in Edge Function secrets; app uses anon key + RLS
- Audio deleted post-transcription; no audio/phone logged
- Input size limits: audio ≤ 60s / 2MB, transcript ≤ 2,000 chars

## 8. Environments
| Env | Supabase | Notes |
|---|---|---|
| local | `supabase start` | seed data, functions served locally |
| demo | hosted project | pre-generated TTS prompts, demo mode on |

## 9. Seed data
- `routing_rules`: 11 categories (water, sanitation, roads, streetlights, drainage, electricity, ration/PDS, Aadhaar, pension, police non-emergency, other)
- 3 demo complaints: water (filed), streetlight (in_progress), ration card (filed, 20 days old → overdue after "+1 day")
