# Hariya Vidyalaya

> **Hariya** (हरियो) means *green* in Nepali. **Vidyalaya** (विद्यालय) means *school*.

A Flutter mobile app that empowers school students across Nepal to track their daily carbon footprint, compete with classmates, and build sustainable habits — all while earning XP, badges, and climbing climate levels.

---

## Overview

Hariya Vidyalaya was built for Nepal's schools as a gamified, offline-first carbon tracker. Students log their daily transport, meals, and waste. The app calculates CO₂ in real time, converts it into relatable Nepali metaphors, and rewards eco-friendly choices with XP and badges.

Teachers monitor class participation and verify eco-challenges. Principals view school-wide sustainability dashboards and export reports.

The app is fully bilingual — **English and Nepali** — switchable at runtime.

---

## Features

### Students
- **Daily Check-in** — log transport, meal type, and waste level each day
- **CO₂ Result** — real-time carbon calculation with Nepali metaphors (trees, phone charges, cooking meals)
- **XP and Gamification** — earn XP for every action, unlock badges, maintain streaks
- **Climate Levels** — New Warrior → Eco Explorer → Green Guardian → Climate Champion → Legend
- **Leaderboard** — class-level XP ranking with medal icons
- **Visual Forest** — class participation shown as growing trees
- **Educational Content** — watch climate videos and take AI-generated quizzes for extra XP
- **Weekly Analysis** — AI-powered weekly carbon breakdown and tips
- **Offline First** — full functionality without internet; syncs to Supabase when connected

### Teachers
- **Participation Dashboard** — real-time view of which students have checked in today
- **Carbon Trend Chart** — 7-day class CO₂ bar chart
- **Task Verification** — approve or reject student eco-challenge submissions
- **Content Upload** — upload climate videos; AI auto-generates quiz questions
- **Quiz Curation** — review, edit, and publish AI-generated quizzes

### Principals
- **School Dashboard** — total check-ins, school-wide CO₂, per-class breakdown
- **Class Comparison** — side-by-side participation and carbon data
- **Sustainability Ranking** — classes ranked by emission performance and participation
- **Report Export** — generate detailed text reports with configurable sections
- **Teacher Management** — assign teachers to classes, bulk upload via CSV

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart) |
| State Management | Riverpod |
| Navigation | go_router |
| Remote DB + Auth | Supabase (PostgreSQL + RLS + Realtime) |
| Local DB | Isar (offline-first) |
| AI Features | Google Gemini API |
| Charts | fl_chart |
| Video | youtube_player_iframe |
| Fonts | Google Fonts (Nunito + Noto Sans Devanagari) |
| Localisation | Flutter ARB + flutter_localizations |

---

## Architecture

Feature-based clean architecture. Each feature follows:

```
lib/features/<feature>/
  data/          # repository implementations + remote/local datasources
  domain/        # repository interfaces + use cases + entities
  presentation/  # Riverpod providers + screens + widgets
```

Shared infrastructure lives in `lib/core/` and `lib/shared/`.

**Offline-first rule:** every write goes to Isar first, then syncs to Supabase when online.

---

## Getting Started

### Prerequisites
- Flutter SDK `^3.12.2`
- A [Supabase](https://supabase.com) project with the schema applied
- A [Google Gemini](https://aistudio.google.com) API key (for AI quiz generation and analysis)

### 1. Clone the repo

```bash
git clone https://github.com/capedwhite/HariyaVidyalayaa.git
cd HariyaVidyalayaa
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Set up environment

Copy the example env file and fill in your keys:

```bash
cp lib/core/env.dart.example lib/core/env.dart
```

Edit `lib/core/env.dart`:

```dart
class Env {
  static const supabaseUrl     = 'https://YOUR_PROJECT.supabase.co';
  static const supabaseAnonKey = 'YOUR_ANON_KEY';
  static const geminiApiKey    = 'YOUR_GEMINI_KEY';
  static const supadataApiKey  = 'YOUR_SUPADATA_KEY';
}
```

### 4. Set up the database

Run the full schema in your Supabase SQL editor:

```
supabase/schema.sql   — all tables, indexes, RLS policies
supabase/seed.sql     — badge seed data
```

### 5. Run the app

```bash
flutter run
```

---

## Database Schema

14 tables covering the full feature set:

| Table | Purpose |
|---|---|
| `schools` | School registry |
| `classes` | Classrooms with 6-char join codes |
| `user_profiles` | Extends Supabase auth with role, XP, streak, level |
| `daily_logs` | One row per student per day — transport, meal, waste, CO₂ |
| `xp_events` | Immutable XP award log |
| `badges` | Master badge list (seeded) |
| `user_badges` | Badges earned by each student |
| `class_progress` | Aggregated daily class participation (Realtime-enabled) |
| `videos` | Teacher-uploaded climate videos |
| `content_completions` | Which students completed which videos |
| `quizzes` | Quiz questions (AI-generated + teacher-curated) |
| `quiz_attempts` | Student quiz answers and XP earned |
| `task_submissions` | Eco-challenge submissions for teacher verification |
| `eco_challenges` | Weekly personalised challenges per student |

Full schema with RLS policies: [`supabase/schema.sql`](supabase/schema.sql)

---

## Localisation

The app ships with full **English** and **Nepali** translations.

- ARB files: `lib/l10n/app_en.arb` and `lib/l10n/app_ne.arb`
- Generated output: `lib/generated/l10n/`
- Config: `l10n.yaml`

To regenerate after editing ARB files:

```bash
flutter gen-l10n
```

Language is toggled at runtime and persisted across sessions via SharedPreferences. Nepali uses **Noto Sans Devanagari** font automatically.

---

## XP and Gamification Rules

```
Daily check-in completed      +50 XP
3-day streak bonus            +20 XP
7-day streak bonus            +40 XP + badge
Vegan meal chosen             +10 XP
Walking or cycling            +10 XP
Low waste logged              +10 XP
Video completed               +30 XP
Quiz question correct         +5 XP per correct answer
All quiz questions correct    +20 XP bonus
Eco-challenge verified        +100 XP
```

**Climate Levels:**

| XP Range | Level |
|---|---|
| 0 – 99 | New Warrior |
| 100 – 299 | Eco Explorer |
| 300 – 699 | Green Guardian |
| 700 – 1499 | Climate Champion |
| 1500+ | Legend |

---

## Project Structure

```
lib/
  core/               # Theme, router, Supabase client, Isar client, l10n provider
  features/
    auth/             # Landing, login, onboarding, climate identity
    carbon_engine/    # Pure Dart CO₂ calculation (no Flutter widgets)
    gamification/     # XP, streaks, badges, level logic
    student_urban/    # Check-in, dashboard, profile, learn, quiz, video
    teacher/          # Dashboard, students list, content, quizzes, verification
    principal/        # Dashboard, teachers, reports, bulk upload
  generated/l10n/     # Auto-generated from ARB files — do not edit manually
  l10n/               # app_en.arb, app_ne.arb
  shared/             # Isar collections, shared widgets, connectivity service
assets/
  icons/              # SVG icons
  images/             # Illustrations
supabase/
  schema.sql          # Full database schema + RLS policies
  seed.sql            # Badge seed data
  functions/          # Supabase Edge Functions
```

---

## Demo Flow

1. Landing screen → Role selection → Login with class code + username + PIN
2. Onboarding (distance from school, home energy type)
3. "New Warrior" climate identity screen
4. Daily check-in: transport → meal → waste
5. CO₂ result with Nepali metaphors + XP toast + streak
6. Badge popup if badge earned
7. Teacher sees participation update in real time
8. Principal views school-wide dashboard

---

## Contributing

1. Fork the repo
2. Create your branch: `git checkout -b feature/your-feature`
3. Follow the architecture: no Supabase calls in widgets, Riverpod for all state, Isar-first writes
4. All user-facing strings must go in `lib/l10n/app_en.arb` and `lib/l10n/app_ne.arb`
5. Run `flutter analyze --no-pub` before pushing — must return "No issues found"
6. Open a pull request against `master`

---

## License

MIT License — see [LICENSE](LICENSE) for details.

---

*Built with care for Nepal's students and the planet.*
