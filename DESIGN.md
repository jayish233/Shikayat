# DESIGN — Shikayat

A shadcn/ui-inspired design system adapted for Flutter and for low-literacy, voice-first users. It keeps shadcn's look (neutral zinc palette, thin borders, soft radius, quiet shadows, one strong accent) and scales up the sizes so it's easy to use on budget phones.

## 1. Principles
1. **Voice first, eyes second.** The mic is always the biggest thing on screen. Text supports what's spoken.
2. **One action per screen.** No forms or multi-column layouts.
3. **Calm and trustworthy.** Neutral surfaces, one saffron accent, no clutter. It should feel like a reliable public service.
4. **Big and forgiving.** 18sp minimum text, 56dp minimum tap targets, high contrast.
5. **Always show state.** Listening, thinking, speaking and done each look different.

## 2. Color tokens (shadcn "zinc" base + saffron primary)
| Token | Light | Dark | Use |
|---|---|---|---|
| `background` | `#FFFFFF` | `#09090B` | App background |
| `foreground` | `#09090B` | `#FAFAFA` | Main text |
| `card` | `#FFFFFF` | `#18181B` | Cards |
| `muted` | `#F4F4F5` | `#27272A` | Subtle fills, chips |
| `muted-foreground` | `#71717A` | `#A1A1AA` | Secondary text |
| `border` | `#E4E4E7` | `#27272A` | 1px borders |
| `primary` | `#C2410C` (saffron, passes 4.5:1 with white text) | `#F97316` | Mic, main CTA |
| `primary-foreground` | `#FFFFFF` | `#FFFFFF` | Text on primary |
| `secondary` | `#F4F4F5` | `#27272A` | Secondary buttons |
| `success` | `#16A34A` | `#22C55E` | Resolved, confirm ✓ |
| `warning` | `#D97706` | `#F59E0B` | Overdue |
| `destructive` | `#DC2626` | `#EF4444` | Emergency, cancel ✗ |
| `info` | `#2563EB` | `#3B82F6` | In progress |
| `ring` | `#C2410C` @ 40% | — | Focus ring |

## 3. Typography
- **Latin:** Inter. **Indic:** Noto Sans Devanagari / Tamil / Bengali / Telugu (load by locale).
- Line height is 1.5 for Indic scripts, because their marks sit above and below the line.

| Style | Size / Weight | Use |
|---|---|---|
| `display` | 32sp / 700 | Home prompt "Apni shikayat boliye" |
| `h1` | 26sp / 700 | Screen titles |
| `h2` | 22sp / 600 | Card titles |
| `body-lg` | 20sp / 400 | Summaries, questions |
| `body` | 18sp / 400 | Default text |
| `label` | 16sp / 600 | Badges, button labels (min) |
| `mono` | 16sp / 500 JetBrains Mono | Reference IDs |

## 4. Spacing, radius, elevation
- **Spacing scale (dp):** 4, 8, 12, 16, 20, 24, 32, 48. Screen padding is 20.
- **Radius:** `sm` 8, `md` 12 (cards, inputs), `lg` 16 (sheets), `full` (mic, badges).
- **Borders:** 1px `border` on all cards. shadcn defines surfaces with borders rather than shadows.
- **Shadow:** only `shadow-sm` (0 1 2 rgba(0,0,0,.05)) on cards, plus a saffron glow on the active mic.

## 5. Components (in `lib/core/widgets/`)
| Component | Variants | Spec |
|---|---|---|
| `ShButton` | default (primary), secondary, outline, ghost, destructive | Height 56, radius 12, label 18/600, leading icon 24 |
| `ShCard` | default, interactive | Border 1px, radius 12, padding 16–20 |
| `ShBadge` | filed, in_progress, overdue, appealed, resolved, emergency | Pill, 14/600, tinted bg (10%) + colored text |
| `MicButton` | idle, listening, thinking, speaking, disabled | 120dp circle; idle = primary; listening = pulsing ring + waveform; thinking = spinner ring; speaking = sound bars |
| `Waveform` | live, static | 5–7 rounded bars, primary color, animated by amplitude |
| `SpeakBar` | — | Top bar with a 🔊 replay button and the spoken prompt text |
| `ConfirmPair` | — | Two 72dp buttons side by side: ✓ success "Haan" / ✗ outline "Nahi" |
| `ShSheet` | bottom | Radius-16 top corners, drag handle, for details/copy |
| `ShToast` | default, error | Bottom, radius 12, spoken simultaneously |
| `StatusTimeline` | — | Vertical dots + lines, muted connectors, colored current step |
| `Separator` | — | 1px `border` |

## 6. Iconography
Lucide icons (`lucide_icons` package), 24dp, stroke 2. Category icons: `droplets` (water), `trash-2` (sanitation), `construction` (roads), `lamp` (streetlight), `waves` (drainage), `zap` (electricity), `wheat` (ration), `fingerprint` (Aadhaar), `wallet` (pension), `shield` (police), `circle-help` (other).

## 7. Screens
1. **Language pick (first launch).** A grid of 6 large cards, each with the language name in its own script. Each card speaks its name on tap.
2. **Home.** SpeakBar at the top, the display prompt, a centered 120dp MicButton, a hint underneath ("Jaise: gali mein paani nahi aa raha"), and an outline "My complaints" button with a count badge at the bottom.
3. **Listening.** The mic pulses, a live waveform runs, the transcript appears in muted text as it comes in, and there's a ghost "Stop" button.
4. **Thinking.** The mic shows a spinner ring with "Samajh raha hoon…" and skeleton lines.
5. **Follow-up question.** A card holds the question (body-lg) with 🔊 replay, and the mic is ready below it. A step dot shows "1 of 3".
6. **Summary.** A card with category icon + department, rows for 📍 location and ⏱ since when, and a collapsible formal complaint preview, with the ConfirmPair below.
7. **Success.** A green check, the reference ID in a mono chip with a copy button, a "Copy complaint" button, an "Open portal" outline button, and a "Done" button.
8. **My complaints.** A list of interactive cards showing category icon, sub-issue, ref ID and status badge. Overdue cards get a warning border. A mic FAB answers "kya hua?" questions.
9. **Complaint detail.** Header, StatusTimeline, the formal complaint in a sheet, and an "Appeal" CTA when overdue.
10. **Escalation prompt.** A warning card reading "21 din se pending", with the ConfirmPair.
11. **Emergency.** A full-bleed destructive card with "Call 112" (72dp destructive button) and a short spoken instruction.
12. **Demo** (hidden; long-press the logo). The seeded list and a "+21 days" button.

## 8. Voice states (visual language)
| State | Mic | Color | Sound |
|---|---|---|---|
| Idle | Solid circle, mic icon | primary | — |
| Listening | Pulsing ring + waveform | primary + glow | Soft start chime |
| Thinking | Rotating ring | muted | — |
| Speaking | Animated sound bars | info | TTS |
| Done | Check | success | Soft success chime |
| Error | Shake + alert icon | destructive | Spoken retry |

## 9. Motion
- 150–250ms ease-out for most transitions, 1.2s loop for the listening pulse.
- Respect the system "reduce motion" setting: replace the pulse and spinner with a static ring.

## 10. Accessibility
- Contrast is at least 4.5:1 for text and 3:1 for UI elements.
- Every tappable widget has a `Semantics` label in the user's language.
- No information is shown by color alone; badges always include text.
- Haptic feedback when recording starts and stops.

## 11. Flutter theme snippet
```dart
const saffron = Color(0xFFC2410C);
final lightTheme = ThemeData(
  useMaterial3: true,
  colorScheme: const ColorScheme.light(
    primary: saffron, onPrimary: Colors.white,
    surface: Colors.white, onSurface: Color(0xFF09090B),
    outline: Color(0xFFE4E4E7), error: Color(0xFFDC2626),
    secondaryContainer: Color(0xFFF4F4F5),
  ),
  scaffoldBackgroundColor: Colors.white,
  fontFamily: 'Inter',
  cardTheme: CardThemeData(
    elevation: 0, color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: Color(0xFFE4E4E7)),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(56),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
  )),
);
```
