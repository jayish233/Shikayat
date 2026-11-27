# PRD — Shikayat

**Tagline:** Bolo apni shikayat. Hum sahi jagah pahunchayenge.
**Track:** Civic services — Scaler × Wispr Flow "India Runs on Voice"
**Version:** MVP (hackathon build) · Nov 2026

---

## 1. Problem
When a streetlight breaks, water stops for days, a ration card is stuck, or an Aadhaar update is pending, most citizens never complain. They don't know which office handles it, the forms are long and English-heavy, and nothing tells them what happens after filing. Those who do file often give up when complaints go unanswered, because appealing is just as confusing.

Demand is real: CPGRAMS received 15.2 lakh+ grievances in Jan–Jul 2026 alone, and that counts only people who managed to file. Local issues sit on separate municipal/state portals most people have never heard of.

## 2. Target users
| Persona | Context | Pain |
|---|---|---|
| **Ramesh, 42, daily-wage worker, Lucknow** | Hindi speaker, basic Android, reads little | Doesn't know where to complain about water outage |
| **Kamala, 67, retired, Madurai** | Tamil only, uses WhatsApp voice notes | Pension stuck for 2 months, can't use portals |
| **Sunita, 34, homemaker, Pune** | Marathi + some Hindi | Garbage not collected for a week, no idea who to call |

## 3. Goals
- A first-time user files a correct, routed complaint **by voice in under 60 seconds**.
- Users hear status updates and get prompted to appeal when complaints are overdue.
- Demo flow works flawlessly in 2 minutes on stage.

### Non-goals (MVP)
- Auto-submitting to real government portals (no public API)
- Emergency services (redirect to 112)
- Legal advice, consumer/e-commerce disputes
- Web or desktop app

## 4. Scope

### P0 — must ship
1. **Spoken language pick** on first launch (hi, en, ta, bn, mr, te), auto-detected afterwards
2. **Record complaint** — one big mic button, live waveform, free speech in any Indian language or code-mixed
3. **Analyze** — transcribe → structured JSON (category, location, since when, urgency, department, portal)
4. **Spoken follow-ups** — up to 3 questions for missing fields, answered by voice
5. **Summary + voice confirm** — app reads summary aloud; "haan" / "nahi" or ✓ / ✗
6. **Save + reference ID** — formal complaint (English + local language), Copy button, "Open portal" deep link
7. **My complaints** — list with status badges; voice query "meri shikayat ka kya hua?"
8. **Escalation + appeal** — after 21 days pending, spoken prompt → LLM-drafted appeal
9. **Emergency guard** — fire / crime / medical → stop flow, show + speak "Call 112" with dial button
10. **Demo mode** — 3 seeded complaints, "+21 days" simulated clock

### P1 — if time allows
- Photo attachment + GPS location
- Realtime status updates
- Share complaint as WhatsApp text/voice note

### P2 — post-hackathon
- Real portal integrations / assisted filing via CSC operators
- Community upvotes on the same local issue
- Officer-side dashboard

## 5. User stories
- *As Ramesh*, I want to say my problem in Hindi and have it written formally, so officials take it seriously.
- *As Kamala*, I want the app to speak to me in Tamil, so I don't need to read.
- *As Sunita*, I want to know which department handles garbage, so my complaint isn't rejected.
- *As any user*, I want to ask "what happened to my complaint?" and hear the answer.
- *As any user*, I want the app to remind me and help me appeal if nothing happens.

## 6. Core flow
```
Home (mic) → Speak → "Samajh raha hoon…" → [Follow-up Qs ×0–3] → Summary (spoken)
   → "Bhej doon?" → haan → Success (ref ID, Copy, Open portal) → My complaints
   → (21 days) → "Appeal karein?" → haan → Appeal drafted → Saved
Emergency detected at any analysis step → Call 112 screen
```

## 7. Functional requirements
| ID | Requirement |
|---|---|
| FR-1 | Record up to 60s audio; auto-stop on 2.5s silence |
| FR-2 | Transcribe via Sarvam STT; fallback to on-device `speech_to_text` |
| FR-3 | LLM returns schema-valid JSON; invalid → 1 retry → "please repeat" |
| FR-4 | Max 3 follow-up questions; each spoken and answered by voice |
| FR-5 | Routing via `routing_rules` table; fallback to bundled JSON |
| FR-6 | Reference ID format `SHK-YYMMDD-XXXX` |
| FR-7 | Every screen auto-plays TTS prompt; replay button visible |
| FR-8 | Voice confirm recognizes haan/ha/yes/ok/theek hai/sari/hoy/ho + negatives |
| FR-9 | `due_at = created_at + 21 days`; pg_cron marks overdue |
| FR-10 | Appeal cites original ref ID, date, department |

## 8. Non-functional requirements
- **Latency:** speech end → summary spoken < 6s on 4G
- **Accessibility:** 18sp min text, 56dp tap targets, high contrast, screen-reader labels
- **Privacy:** anonymous auth; audio deleted after transcription; RLS on all tables
- **Reliability:** every API has a fallback; no crash on network loss
- **Device:** Android 8+, 2GB RAM phones

## 9. Success metrics
- Share of users who are **first-time complaint filers**
- **Time to file** (target < 60s)
- **Completion rate** (started recording → saved complaint)
- **Resolution rate** vs typed portals
- **Appeals filed** after delays
- **90-day repeat use**

## 10. Demo script (2 min)
1. Open app → it greets in Hindi.
2. Speak: "Hamari gali mein teen din se paani nahi aa raha, Rohini sector 7."
3. App asks one follow-up, then reads back a formal summary → "haan".
4. Show success: ref ID, formal English complaint, Jal Board, Open portal.
5. Demo screen → "+21 days" → app speaks: "Appeal karein?" → "haan" → appeal drafted.
6. Close: "Someone who has never filed a complaint just did it in a minute."

## 11. Risks & mitigations
| Risk | Mitigation |
|---|---|
| STT misreads dialect | Read-back confirm + easy re-record |
| LLM hallucinates details | Strict prompt, missing_fields, user confirmation |
| Live demo network fails | On-device fallbacks + pre-seeded demo data |
| Judges compare to "Samadhan Didi" (govt CPGRAMS bot) | We route across municipal/state/CPGRAMS and do follow-up + appeals |
