# Hariya Vidyalaya — Claude Code Instructions

## Project Overview
- Flutter mobile app for tracking student carbon footprints in Nepal
- Users: Students (urban + rural), Teachers, Principals
- Solo developer handling all parts of the project

## Tech Stack
- Flutter + Dart
- Supabase (remote database + auth + realtime + edge functions)
- Isar (local offline database on device)
- Riverpod (state management)
- go_router (navigation)
- flutter_svg, connectivity_plus, flutter_localizations

## Architecture
- Feature-based clean architecture
- Every feature has: data/ domain/ presentation/ folders
- data/ = repository implementations + datasources
- domain/ = repository interfaces + use cases + entities
- presentation/ = providers + screens + widgets
- Shared code lives in lib/shared/
- Core infrastructure lives in lib/core/

## Figma
- Figma project is called "Hariyavidhyalaya"
- Always use Figma MCP to reference designs before building any screen
- Ask for the Figma frame link if not provided
- Never guess UI layout — always check Figma first

## Theme Rules (CRITICAL)
- Theme is already written at lib/core/theme/app_theme.dart — NEVER regenerate or overwrite it
- ALWAYS read app_theme.dart before writing any widget code
- NEVER hardcode colors, font sizes, spacing, or border radius anywhere
- Always use AppTheme constants for all styling
- If a value is missing from AppTheme, ask before adding it

## Supabase Tables (already defined in schema)
schools, classes, user_profiles, daily_logs, xp_events, badges, user_badges, class_progress, videos, content_completions, quizzes, quiz_attempts, task_submissions, eco_challenges

## Isar Collections (in lib/shared/isar_collections/)
isar_user_profile, isar_daily_log, isar_xp_event, isar_pending_action, isar_class_progress, isar_content_completion, isar_quiz_attempt, isar_badge

## Key Files — Do Not Overwrite
- lib/core/theme/app_theme.dart (theme — owned, do not touch)
- lib/core/router/app_router.dart (all routes live here)
- lib/core/supabase/supabase_client.dart (single Supabase instance)
- lib/core/isar/isar_client.dart (single Isar instance)
- pubspec.yaml (ask before adding packages)

## Feature Ownership Map
- auth/ → landing, login, onboarding, role-based routing
- carbon_engine/ → pure Dart math only, no Flutter widgets
- gamification/ → XP, streaks, badges, levels
- student_urban/ → transport/meal/waste check-in + dashboard
- student_rural/ → rural check-in flow
- student_profile/ → profile screen + AI carbon analysis
- educational_content/ → videos, quizzes, eco-challenges
- teacher/ → teacher dashboard + task verification + content upload
- principal/ → school-wide dashboard + reports

## Coding Rules
- Never use BuildContext across async gaps without checking mounted
- All Supabase calls go inside repository implementations, never directly in widgets
- All screens read state from Riverpod providers, never call Supabase directly
- Offline-first: always save to Isar first, then sync to Supabase
- Use connectivity_service.dart to check internet before any Supabase write
- All user-facing strings go in app_en.arb and app_ne.arb — never hardcode text in widgets

## Demo Critical Path (must always work)
1. Landing screen loads
2. Student logs in with class code + username + PIN
3. Onboarding saves profile
4. "New Warrior" climate identity assigned
5. Daily check-in: transport → meal → waste
6. CO2 result shown with Nepali metaphors
7. XP toast + streak + badge check
8. Teacher sees participation dashboard update
9. Principal sees school-wide dashboard

## When Starting Any New Screen
1. Read app_theme.dart
2. Check Figma MCP for the design (ask for frame link if not given)
3. Check if a repository and provider already exist for this feature
4. Build widget using AppTheme constants only
5. Wire to Riverpod provider — never call Supabase from the widget

## Current Status
- Folder skeleton: ready
- Theme: written
- Figma MCP: connected (project = Hariyavidhyalaya)
- Supabase: not yet configured
- Isar: not yet configured

## Database Schema

```sql
-- =============================================================================
-- HARIYA VIDYALAYA — SUPABASE SQL SCHEMA + RLS POLICIES
-- Dev 1 owns this file. Run this entire script in the Supabase SQL editor.
-- Order matters: tables with foreign keys must come after the tables they reference.
-- =============================================================================

-- Enable the pgcrypto extension (used for gen_random_uuid())
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- =============================================================================
-- 1. SCHOOLS
-- =============================================================================
CREATE TABLE IF NOT EXISTS schools (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name          TEXT NOT NULL,
    address       TEXT,
    district      TEXT,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- 2. CLASSES
-- class_code is the 6-character code students use to log in.
-- =============================================================================
CREATE TABLE IF NOT EXISTS classes (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id     UUID NOT NULL REFERENCES schools(id) ON DELETE CASCADE,
    teacher_id    UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    name          TEXT NOT NULL,
    class_code    TEXT NOT NULL UNIQUE,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- 3. USER_PROFILES
-- Extends Supabase auth.users with app-specific data.
-- =============================================================================
CREATE TABLE IF NOT EXISTS user_profiles (
    id                    UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    school_id             UUID REFERENCES schools(id) ON DELETE SET NULL,
    class_id              UUID REFERENCES classes(id) ON DELETE SET NULL,
    role                  TEXT NOT NULL CHECK (role IN ('student', 'teacher', 'principal')),
    username              TEXT NOT NULL,
    display_name          TEXT,
    is_rural              BOOLEAN NOT NULL DEFAULT FALSE,
    home_distance_km      NUMERIC(6, 2),
    energy_type           TEXT,                -- 'grid','solar','biogas','kerosene','mixed'
    water_source          TEXT,                -- 'tap','well','river','rainwater'
    cooking_fuel          TEXT,                -- 'wood','gas','electric','biogas'
    has_agricultural_land BOOLEAN,
    has_forest_access     BOOLEAN,
    total_xp              INTEGER NOT NULL DEFAULT 0,
    current_streak        INTEGER NOT NULL DEFAULT 0,
    longest_streak        INTEGER NOT NULL DEFAULT 0,
    climate_level         TEXT NOT NULL DEFAULT 'New Warrior'
                              CHECK (climate_level IN (
                                  'New Warrior','Eco Explorer','Green Guardian',
                                  'Climate Champion','Legend'
                              )),
    onboarding_complete   BOOLEAN NOT NULL DEFAULT FALSE,
    created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at            TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN NEW.updated_at = NOW(); RETURN NEW; END;
$$;

CREATE TRIGGER trg_user_profiles_updated_at
    BEFORE UPDATE ON user_profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =============================================================================
-- 4. DAILY_LOGS
-- One row per student check-in. Dev 2 (urban) and Dev 3 (rural) both INSERT here.
-- =============================================================================
CREATE TABLE IF NOT EXISTS daily_logs (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id                 UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    class_id                UUID NOT NULL REFERENCES classes(id) ON DELETE CASCADE,
    log_date                DATE NOT NULL DEFAULT CURRENT_DATE,
    flow_type               TEXT NOT NULL CHECK (flow_type IN ('urban', 'rural')),
    transport_type          TEXT,   -- 'walking','cycling','microbus','bus','private_vehicle'
    commute_distance_km     NUMERIC(6, 2),
    meal_type               TEXT,   -- 'meat','vegetarian','vegan'
    waste_level             TEXT,   -- 'low','medium','high'
    agricultural_waste_type TEXT,
    cooking_fuel_today      TEXT,
    market_distance_km      NUMERIC(6, 2),
    total_co2_kg            NUMERIC(8, 4),
    transport_co2_kg        NUMERIC(8, 4),
    food_co2_kg             NUMERIC(8, 4),
    waste_co2_kg            NUMERIC(8, 4),
    synced_at               TIMESTAMPTZ,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, log_date)
);

-- =============================================================================
-- 5. XP_EVENTS
-- Immutable log of every XP award.
-- source: 'daily_log','video_complete','quiz_correct','task_verified','streak_bonus'
-- =============================================================================
CREATE TABLE IF NOT EXISTS xp_events (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id      UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    source       TEXT NOT NULL,
    xp_awarded   INTEGER NOT NULL CHECK (xp_awarded > 0),
    reference_id UUID,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- 6. BADGES  (master list — seeded once, see seed section below)
-- =============================================================================
CREATE TABLE IF NOT EXISTS badges (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code           TEXT NOT NULL UNIQUE,
    name_en        TEXT NOT NULL,
    name_ne        TEXT NOT NULL,
    description_en TEXT,
    description_ne TEXT,
    icon_asset     TEXT,
    category       TEXT NOT NULL CHECK (category IN ('streak','log','eco','learning','class')),
    created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- 7. USER_BADGES
-- =============================================================================
CREATE TABLE IF NOT EXISTS user_badges (
    id        UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id   UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    badge_id  UUID NOT NULL REFERENCES badges(id) ON DELETE CASCADE,
    earned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, badge_id)
);

-- =============================================================================
-- 8. CLASS_PROGRESS  (aggregated by Edge Function)
-- Dev 2's realtime subscription listens to this table.
-- =============================================================================
CREATE TABLE IF NOT EXISTS class_progress (
    id                        UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    class_id                  UUID NOT NULL REFERENCES classes(id) ON DELETE CASCADE,
    progress_date             DATE NOT NULL DEFAULT CURRENT_DATE,
    total_students            INTEGER NOT NULL DEFAULT 0,
    checked_in_count          INTEGER NOT NULL DEFAULT 0,
    total_co2_kg              NUMERIC(10, 4) NOT NULL DEFAULT 0,
    avg_co2_per_student_kg    NUMERIC(8, 4),
    co2_saved_vs_baseline_kg  NUMERIC(10, 4),
    milestone_level           INTEGER NOT NULL DEFAULT 0, -- 0=none,1=25%,2=50%,3=75%,4=100%
    created_at                TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at                TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (class_id, progress_date)
);

CREATE TRIGGER trg_class_progress_updated_at
    BEFORE UPDATE ON class_progress
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =============================================================================
-- 9. VIDEOS
-- =============================================================================
CREATE TABLE IF NOT EXISTS videos (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id        UUID REFERENCES schools(id) ON DELETE CASCADE,
    uploaded_by      UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    title_en         TEXT NOT NULL,
    title_ne         TEXT,
    description_en   TEXT,
    description_ne   TEXT,
    video_url        TEXT NOT NULL,
    thumbnail_url    TEXT,
    duration_seconds INTEGER,
    xp_reward        INTEGER NOT NULL DEFAULT 10,
    is_published     BOOLEAN NOT NULL DEFAULT FALSE,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- 10. CONTENT_COMPLETIONS
-- =============================================================================
CREATE TABLE IF NOT EXISTS content_completions (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id      UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    video_id     UUID NOT NULL REFERENCES videos(id) ON DELETE CASCADE,
    completed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, video_id)
);

-- =============================================================================
-- 11. QUIZZES  (each row = one question)
-- =============================================================================
CREATE TABLE IF NOT EXISTS quizzes (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    video_id       UUID REFERENCES videos(id) ON DELETE SET NULL,
    school_id      UUID REFERENCES schools(id) ON DELETE CASCADE,
    created_by     UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    question_en    TEXT NOT NULL,
    question_ne    TEXT,
    option_a_en    TEXT NOT NULL,
    option_b_en    TEXT NOT NULL,
    option_c_en    TEXT NOT NULL,
    option_d_en    TEXT NOT NULL,
    option_a_ne    TEXT,
    option_b_ne    TEXT,
    option_c_ne    TEXT,
    option_d_ne    TEXT,
    correct_option TEXT NOT NULL CHECK (correct_option IN ('a','b','c','d')),
    xp_reward      INTEGER NOT NULL DEFAULT 5,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- 12. QUIZ_ATTEMPTS  (one attempt per student per question)
-- =============================================================================
CREATE TABLE IF NOT EXISTS quiz_attempts (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    quiz_id         UUID NOT NULL REFERENCES quizzes(id) ON DELETE CASCADE,
    selected_option TEXT NOT NULL CHECK (selected_option IN ('a','b','c','d')),
    is_correct      BOOLEAN NOT NULL,
    xp_awarded      INTEGER NOT NULL DEFAULT 0,
    attempted_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, quiz_id)
);

-- =============================================================================
-- 13. TASK_SUBMISSIONS  (Dev 3 submits, Dev 4 verifies)
-- =============================================================================
CREATE TABLE IF NOT EXISTS task_submissions (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id          UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    class_id         UUID NOT NULL REFERENCES classes(id) ON DELETE CASCADE,
    challenge_id     UUID,
    task_description TEXT NOT NULL,
    status           TEXT NOT NULL DEFAULT 'pending'
                         CHECK (status IN ('pending','approved','rejected')),
    verified_by      UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    verified_at      TIMESTAMPTZ,
    xp_awarded       INTEGER,
    submitted_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- 14. ECO_CHALLENGES  (generated per student by Edge Function)
-- =============================================================================
CREATE TABLE IF NOT EXISTS eco_challenges (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    challenge_type  TEXT NOT NULL,     -- 'transport','food','waste'
    title_en        TEXT NOT NULL,
    title_ne        TEXT,
    description_en  TEXT,
    description_ne  TEXT,
    target_value    NUMERIC(8, 2),
    target_unit     TEXT,
    week_start_date DATE NOT NULL,
    week_end_date   DATE NOT NULL,
    is_completed    BOOLEAN NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- INDEXES
-- =============================================================================
CREATE INDEX IF NOT EXISTS idx_daily_logs_user_date       ON daily_logs (user_id, log_date DESC);
CREATE INDEX IF NOT EXISTS idx_daily_logs_class_date      ON daily_logs (class_id, log_date DESC);
CREATE INDEX IF NOT EXISTS idx_xp_events_user             ON xp_events (user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_user_badges_user           ON user_badges (user_id);
CREATE INDEX IF NOT EXISTS idx_class_progress_class_date  ON class_progress (class_id, progress_date DESC);
CREATE INDEX IF NOT EXISTS idx_content_completions_user   ON content_completions (user_id);
CREATE INDEX IF NOT EXISTS idx_quiz_attempts_user         ON quiz_attempts (user_id);
CREATE INDEX IF NOT EXISTS idx_task_submissions_class     ON task_submissions (class_id, status);
CREATE INDEX IF NOT EXISTS idx_eco_challenges_user_week   ON eco_challenges (user_id, week_start_date);

-- =============================================================================
-- RLS — enable on all tables
-- =============================================================================
ALTER TABLE schools              ENABLE ROW LEVEL SECURITY;
ALTER TABLE classes              ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_profiles        ENABLE ROW LEVEL SECURITY;
ALTER TABLE daily_logs           ENABLE ROW LEVEL SECURITY;
ALTER TABLE xp_events            ENABLE ROW LEVEL SECURITY;
ALTER TABLE badges               ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_badges          ENABLE ROW LEVEL SECURITY;
ALTER TABLE class_progress       ENABLE ROW LEVEL SECURITY;
ALTER TABLE videos               ENABLE ROW LEVEL SECURITY;
ALTER TABLE content_completions  ENABLE ROW LEVEL SECURITY;
ALTER TABLE quizzes              ENABLE ROW LEVEL SECURITY;
ALTER TABLE quiz_attempts        ENABLE ROW LEVEL SECURITY;
ALTER TABLE task_submissions     ENABLE ROW LEVEL SECURITY;
ALTER TABLE eco_challenges       ENABLE ROW LEVEL SECURITY;

-- =============================================================================
-- RLS HELPER FUNCTIONS
-- =============================================================================
CREATE OR REPLACE FUNCTION get_my_role()
RETURNS TEXT LANGUAGE sql STABLE SECURITY DEFINER AS $$
    SELECT role FROM user_profiles WHERE id = auth.uid();
$$;

CREATE OR REPLACE FUNCTION get_my_class_id()
RETURNS UUID LANGUAGE sql STABLE SECURITY DEFINER AS $$
    SELECT class_id FROM user_profiles WHERE id = auth.uid();
$$;

CREATE OR REPLACE FUNCTION get_my_school_id()
RETURNS UUID LANGUAGE sql STABLE SECURITY DEFINER AS $$
    SELECT school_id FROM user_profiles WHERE id = auth.uid();
$$;

-- =============================================================================
-- RLS POLICIES (abbreviated — see full schema SQL file for complete set)
-- =============================================================================
-- schools:          read own school; principals update
-- classes:          students see own; teachers/principals see school classes
-- user_profiles:    own row; teachers see class; principals see school
-- daily_logs:       own row; teachers see class; principals see school
-- xp_events:        own row; teachers see class
-- badges:           public read for all authenticated users
-- user_badges:      own row; teachers see class
-- class_progress:   own class; teachers own class; principals see school
-- videos:           read published in school; teachers upload/update own
-- content_completions: own row
-- quizzes:          read in school; teachers create/update own
-- quiz_attempts:    own row
-- task_submissions: own row; teachers see + update class submissions
-- eco_challenges:   own row; can mark complete

-- =============================================================================
-- REALTIME
-- =============================================================================
ALTER PUBLICATION supabase_realtime ADD TABLE class_progress;
ALTER PUBLICATION supabase_realtime ADD TABLE daily_logs;
ALTER PUBLICATION supabase_realtime ADD TABLE task_submissions;

-- =============================================================================
-- BADGE SEED DATA
-- =============================================================================
INSERT INTO badges (code, name_en, name_ne, description_en, category) VALUES
    ('first_log',       'First Step',         'पहिलो कदम',          'Submitted your first daily log',              'log'),
    ('streak_3',        '3-Day Streak',       '३ दिनको लगाव',        'Checked in 3 days in a row',                  'streak'),
    ('streak_7',        'Week Warrior',       'हप्ता योद्धा',         'Checked in 7 days in a row',                  'streak'),
    ('streak_14',       'Fortnight Champion', 'पाक्षिक च्याम्पियन',   'Checked in 14 days in a row',                 'streak'),
    ('streak_30',       'Monthly Legend',     'मासिक दिग्गज',         'Checked in 30 days in a row',                 'streak'),
    ('vegan_3',         'Plant Powered',      'वनस्पति शक्ति',        'Chose a vegan meal 3 times',                  'eco'),
    ('walk_5',          'Walk the Talk',      'हिंड्ने बाटो',         'Walked to school 5 times',                    'eco'),
    ('cycle_5',         'Pedal Power',        'साइकल शक्ति',          'Cycled to school 5 times',                    'eco'),
    ('low_waste_5',     'Waste Watcher',      'फोहोर नियन्त्रक',      'Logged low waste 5 times',                    'eco'),
    ('video_1',         'First Watch',        'पहिलो हेराइ',          'Completed your first climate video',          'learning'),
    ('quiz_5',          'Quiz Champ',         'क्विज च्याम्पियन',     'Answered 5 quiz questions correctly',         'learning'),
    ('class_50pct',     'Halfway There',      'आधा बाटो',             'Class reached 50% participation',             'class'),
    ('class_100pct',    'Full Class!',        'पूरा कक्षा!',          'Every student in the class checked in',       'class'),
    ('eco_challenge_1', 'Challenge Accepted', 'चुनौती स्वीकार',       'Completed your first eco-challenge',          'eco'),
    ('level_explorer',  'Eco Explorer',       'इको अन्वेषक',          'Reached Eco Explorer level',                  'log'),
    ('level_guardian',  'Green Guardian',     'हरियो संरक्षक',        'Reached Green Guardian level',                'log'),
    ('level_champion',  'Climate Champion',   'जलवायु च्याम्पियन',    'Reached Climate Champion level',              'log'),
    ('level_legend',    'Legend',             'दिग्गज',               'Reached the highest climate level: Legend',   'log')
ON CONFLICT (code) DO NOTHING;
```

## Feature Specifications

### UI Rules — Critical
- Match Figma designs pixel-perfectly using Figma MCP
- All colors, fonts, spacing must come from Figma — do not invent styles
- Use flutter_svg for every icon and illustration
- No hardcoded colors anywhere — define everything in app_theme.dart
- All text strings in English for now — we will have option to translate it later on
- Animations: keep simple, use Flutter built-ins only (AnimatedContainer, FadeTransition)
- Every screen must work on both small screens (360px width) and normal screens (390px+)

### XP + Gamification Rules
Implement in lib/features/gamification/gamification_service.dart:

```
Daily checkin completed = +50 XP
Streak 3 days = +20 bonus XP
Streak 7 days = +40 bonus XP + badge
Vegan meal chosen = +10 bonus XP
Walking/cycling = +10 bonus XP
Low waste = +10 bonus XP
Video completed = +30 XP
Quiz passed = +40 XP

Climate Levels by total XP:
  0–99      = New Warrior
  100–299   = Eco Explorer
  300–699   = Green Guardian
  700–1499  = Climate Champion
  1500+     = Legend
```

---

### F-S-01: Landing Page
- Full screen with app illustration (SVG from assets/illustrations/)
- App name "Hariya Vidyalaya" displayed prominently
- Tagline: "Track your carbon. Grow your future." in English
- Single button at bottom: "Get Started"
- "Get Started" navigates to /login
- No back button, no other navigation
- This is the first screen on cold start for unauthenticated users

---

### F-S-02: Login Screen
- Three input fields in this exact order:
  1. Class Code (text, uppercase forced, no spaces)
  2. Username (text, lowercase forced)
  3. PIN (numeric only, obscured dots, exactly 6 digits max)
- One "Login" button below fields
- Login button is DISABLED until all three fields have content
- On tap Login: show full screen loading spinner
- On success: navigate based on role (student/teacher/principal)
- On failure: show inline error message below PIN field "Invalid credentials. Try again."
- Error message disappears when user starts typing again
- No "forgot password" link
- No "sign up" link
- Keyboard auto-focuses class code field on screen open

---

### F-S-03: Climate Identity on First Login
- Immediately after onboarding saves: set climate_level = 'New Warrior' in users table
- Show a one-time full screen celebration card:
  - "Welcome, [username]!"
  - Climate level badge graphic for "New Warrior" (SVG)
  - Text: "Your journey begins today"
  - Single button "Let's Go" → navigates to student dashboard
- This screen only appears once — on first login after onboarding
- Never appears again on subsequent logins
- Track this with a boolean `onboarding_complete` column in users table

---

### F-S-04: Onboarding Profile
- Only shown if onboarding_complete = false in users table
- 3 pages inside a PageView (swipe or Next button):
  - Page 1: "Which class are you in?" — dropdown list fetched from classes table filtered by school
  - Page 2: "How far is your home from school?" — numeric input field, suffix "km", decimal allowed
  - Page 3: "What type of energy does your home use?" — 3 tap cards: Solar / Grid electricity / Generator
- Back button on pages 2 and 3 goes to previous page
- Next button on page 1 and 2 DISABLED until selection made
- Submit button on page 3 DISABLED until selection made
- On submit: save all 3 values to users table, set onboarding_complete = true
- Progress indicator at top showing step 1/3, 2/3, 3/3

---

### F-S-05 + F-S-06: Transport Selection + Distance
- Full screen step inside checkin PageView (step 1 of 3)
- Title at top: "How did you get to school today?"
- 5 icon cards in a 2+2+1 grid layout:
  - Walking (SVG icon + label "Walking")
  - Cycling (SVG icon + label "Cycling")
  - Microbus (SVG icon + label "Microbus")
  - Bus (SVG icon + label "Bus")
  - Private Vehicle (SVG icon + label "Private Vehicle")
- Tapping a card selects it — selected card gets colored border + background tint
- Tapping selected card again deselects it
- Only ONE card can be selected at a time
- Below the grid: text field labeled "Distance from home to school (km)"
- Distance field is numeric keyboard, decimal allowed, max 3 digits before decimal
- "Next" button at bottom — DISABLED until BOTH a transport card is selected AND distance field is not empty AND distance > 0
- Distance field shows "km" suffix inside the field

---

### F-S-07: Meal Type Selector
- Full screen step inside checkin PageView (step 2 of 3)
- Title: "What did you eat today?"
- 3 large vertical cards taking most of screen height:
  - Card 1: SVG food illustration + "Meat" label + small CO₂ hint "~2.5 kg CO₂"
  - Card 2: SVG food illustration + "Vegetarian" label + "~1.2 kg CO₂"
  - Card 3: SVG food illustration + "Vegan" label + "~0.5 kg CO₂"
- Tapping selects — selected card gets full colored background
- Only ONE selectable at a time
- "Next" button DISABLED until one selected
- "Back" button goes to transport step

---

### F-S-08: Waste Level Selector
- Full screen step inside checkin PageView (step 3 of 3)
- Title: "How much waste did you produce today?"
- 3 horizontal tap cards stacked vertically:
  - "Low" — green background when selected — description "Minimal packaging, reusable bag"
  - "Medium" — yellow/amber background when selected — description "Some packaging waste"
  - "High" — red background when selected — description "Lots of single-use items"
- Only ONE selectable at a time
- "Submit" button at bottom — DISABLED until one selected
- "Back" goes to meal step
- On Submit: trigger submitCheckin() in provider — show loading indicator on button while processing

---

### F-S-09 + F-S-10 + F-S-11: Result Screen
- Shown immediately after checkin submission completes
- Cannot go back to checkin from here (use go() not push())
- Screen has 5 distinct sections top to bottom:
  1. CO₂ Result: large number "X.XX kg CO₂" with label "produced today"
     - If below class average: green color + "Below class average!"
     - If above class average: amber color + "Room to improve tomorrow"
  2. Nepali Metaphors: 3 rows each with icon + text:
     - "Like X trees absorbing CO₂ for a day"
     - "Could charge a phone X times"
     - "Equivalent to cooking X meals"
     - All numbers calculated from CarbonCalculator.calculateMetaphors()
  3. XP Section: "+XX XP" in large bold text, label "earned today"
  4. Streak Section: "X day streak!" — only shown if streak >= 2
  5. Encouragement: one of these 5 messages rotated randomly:
     - "Every small choice adds up. Keep going!"
     - "Nepal's future is greener because of you"
     - "You're making a difference, one day at a time"
     - "Your choices inspire your classmates"
     - "The planet thanks you for today"
- Single button at bottom: "Back to Dashboard" → /student/dashboard
- If badge was earned: show badge popup BEFORE main result content fades in
  - Badge popup: dark overlay, badge SVG centered, badge name, "New Badge Unlocked!" text, tap anywhere to dismiss

---

### F-S-12 + F-S-13 + F-S-17: XP + Streak + Instant Feedback
- XP toast notification appears from top of screen after ANY XP-earning action:
  - Green pill shape, "+XX XP" text, appears for 2 seconds then fades out
  - Does not block interaction with screen behind it
- Streak update shown on result screen only (not as separate notification)
- Badge popup shown on result screen if badge earned (see F-S-11)
- All three happen in sequence: badge popup first → then result screen fades in with XP toast

---

### F-S-14 + F-S-15: Badges + Climate Levels
- Badge types to implement:
  - "First Step" — earned on first ever checkin
  - "Green Commuter" — earned when walking or cycling 5 times total
  - "Vegan Week" — earned when choosing vegan 7 times total
  - "Streak Starter" — earned at 3 day streak
  - "Streak Master" — earned at 7 day streak
  - "Low Waste Hero" — earned when choosing low waste 5 times total
- Climate levels by total XP (shown as badge + title everywhere in app):
  - 0–99 XP = "New Warrior"
  - 100–299 XP = "Eco Explorer"
  - 300–699 XP = "Green Guardian"
  - 700–1499 XP = "Climate Champion"
  - 1500+ XP = "Legend"
- Level badge appears: top of student dashboard, result screen, profile screen, leaderboard

---

### F-S-16: Leaderboard
- Accessible from student dashboard via "Leaderboard" tab or button
- Shows all students in same class_code ordered by total_xp descending
- Each row: rank number, username, climate level badge, total XP
- Current student's row is highlighted with different background
- Top 3 rows get medal icons: gold / silver / bronze
- Fetched fresh from Supabase users table every time screen opens
- No pagination needed — max 40 students per class

---

### F-S-18 + F-S-19: Class Carbon Contribution + Realtime Participation
- Every submitted daily_log automatically counted in class totals (by class_code join)
- Student dashboard shows participation bar: "X of Y students checked in today"
  - X = count of distinct student_ids in daily_logs where log_date = today AND class_code = student's class
  - Y = count of users where class_code = student's class AND role = 'student'
- This bar updates in REALTIME using Supabase stream subscription
- No pull to refresh needed — updates automatically when classmate submits

---

### F-S-20: Visual Forest
- Section on student dashboard below participation bar
- Shows a row of tree SVGs that grow as class hits milestones
- Milestone logic:
  - 0% class participation = bare ground, no trees
  - 1–25% participation = 1 small tree
  - 26–50% participation = 2 trees
  - 51–75% participation = 3 trees
  - 76–99% participation = 4 trees
  - 100% participation = 5 full trees + "Full Forest!" label
- Trees are SVG assets, swap between small/medium/full variants based on milestone

---

### F-S-21 + F-S-22: Class Achievements + Collective Rewards
- Below forest section on student dashboard
- Shows class-level badges earned (stored in a class_badges table):
  - "Full Participation" — all students checked in same day
  - "Green Week" — class average CO₂ below threshold 5 days in a row
  - "Carbon Champions" — class total CO₂ reduced 20% vs previous week
- Each badge shows as a card: badge SVG + badge name + date earned
- Collective reward shown when class hits Full Participation:
  - Banner at top of dashboard: "Class goal reached today!"
  - Banner auto-dismisses after 5 seconds

---

### F-S-29 + F-S-30 + F-S-31: Student Profile + Dashboard
- Profile screen accessible from bottom navigation icon
- Profile screen sections top to bottom:
  1. Avatar placeholder (colored circle with username initial) + username + climate level badge
  2. Stats row: Total XP | Current Streak | Total Checkins (3 numbers side by side)
  3. "My Badges" section: horizontal scroll row of earned badge SVGs (grayed out if not earned)
  4. "My Impact" section:
     - Total CO₂ produced (sum of all daily_logs co2_kg)
     - Total CO₂ saved vs baseline (calculated)
     - Equivalent trees saved (total_saved / 21.7)
  5. "Activity" section: list of last 10 daily_logs with date, transport icon, CO₂ value
- Dashboard screen (home tab) shows:
  - Running total CO₂ this week as main number
  - Line or bar chart of last 7 days CO₂ values
  - Today's checkin status (done or not done)

---

### F-T-01: Generate Class Code
- Teacher dashboard has "My Class Code" section
- Shows teacher's class code in large text with copy button
- Copy button copies to clipboard, shows "Copied!" toast for 2 seconds
- Class code is set when teacher account is created — not generated dynamically
- Teacher shares this code with students verbally or via WhatsApp

---

### F-T-02 + F-T-09: Daily Participation View
- Top section of teacher dashboard
- Shows: "Today — X / Y students checked in" as large text
- Below: list of ALL students in class, each row shows:
  - Student username
  - Green checkmark if checked in today
  - Gray dash if not checked in today
  - Their CO₂ for today if checked in
- List sorted: checked-in students first, then not-checked-in
- Updates in realtime via Supabase stream

---

### F-T-03: Carbon Trend Chart
- Section on teacher dashboard below participation
- Bar chart showing last 7 days:
  - X axis: day labels (Mon, Tue, Wed...)
  - Y axis: total class CO₂ in kg
  - Each bar = sum of all daily_logs co2_kg for that day for this class
- Use fl_chart package for rendering
- Tapping a bar shows tooltip: "X.XX kg CO₂ — Y students"

---

### F-T-04: Top Improving Students
- Section on teacher dashboard
- Shows top 5 students by XP earned THIS WEEK (not all time)
- Each row: rank, username, XP this week, climate level badge
- "This week" = Monday to today

---

### F-T-05: Class Performance Summary
- Bottom section of teacher dashboard
- Shows 4 summary stats in a 2x2 grid:
  - Class average CO₂ today
  - Class average CO₂ this week
  - Most common transport type this week
  - Most common meal type this week

---

### F-T-08: Task Verification
- Separate screen at /teacher/verify
- List of task_submissions where teacher_id = this teacher AND status = 'pending'
- Each card shows: student username, task description, date submitted
- Two buttons per card: "Approve" (green) and "Reject" (red)
- Approve: update status = 'approved' + award 100 XP to student
- Reject: update status = 'rejected' + no XP
- Approved/rejected cards slide out of list with animation
- Empty state: "All caught up! No pending tasks"
- Badge on teacher dashboard navigation showing pending count

---

### F-P-01: Assign Classrooms to Teachers
- Section on principal dashboard
- Table/list showing all classes in school:
  - Class name, class code, assigned teacher name, student count
- "Assign Teacher" button per class row
- Tapping opens bottom sheet with dropdown of all teachers in school
- On select teacher: update classes table teacher_id
- Changes reflected immediately in list

---

### F-P-02: School-wide Sustainability Dashboard
- Main screen for principal at /principal/dashboard
- Top section: school name + today's date
- 3 summary stat cards:
  - Total students checked in today across all classes
  - School total CO₂ today in kg
  - School total CO₂ this month in kg
- Below: per-class breakdown list (see F-P-03)

---

### F-P-03: Cross-class Carbon Comparison
- Section below summary stats on principal dashboard
- Each class shown as a card:
  - Class name
  - Teacher name
  - Today's participation: "X/Y students"
  - Today's total CO₂: "X.XX kg"
  - Horizontal bar showing CO₂ relative to highest class (visual comparison)
- Cards sorted by participation rate descending
- Best performing class card has green border
- Worst performing class card has amber border

---

### F-P-04: Export Reports
- Button on principal dashboard: "Export Report"
- Tapping shows bottom sheet with options:
  - "This Week"
  - "This Month"
- On select: generate a simple PDF with:
  - School name + date range at top
  - Table: Class | Teacher | Students | Total CO₂ | Avg CO₂ per student | Participation %
  - School totals row at bottom
- Use printing or pdf package for generation
- PDF opens in device share sheet so principal can save or send via WhatsApp

---

### F-T-06: Teacher Video Upload
- Section on teacher dashboard: "Content Library"
- "Upload Video" button opens device file picker
- Only video files allowed (mp4, mov) max 50MB
- On select: upload video file to Supabase Storage bucket named "class-videos"
- During upload: show progress bar with percentage
- After upload: save record to videos table:
  - id, teacher_id, class_code, title, description, storage_url, created_at
- Teacher must fill in title field before upload allowed
- Description field optional
- After upload completes: trigger AI quiz generation automatically (see F-T-07)
- Videos list below upload button showing all uploaded videos for this class:
  - Video thumbnail (first frame), title, upload date, quiz status (Generated/Pending)
  - Delete button per video (deletes from storage + videos table + linked quizzes)

---

### F-T-07: AI Quiz Generation + Teacher Curation
- Triggered automatically after video upload completes
- Flow:
  1. After video uploads to Supabase Storage: send video title + description to Supabase Edge Function named "generate-quiz"
  2. Edge Function calls Claude API (claude-haiku-3) with this prompt:
     "Generate 5 multiple choice quiz questions about [video title] focused on climate change, carbon footprint, and environmental impact relevant to Nepal school students aged 12-18. Each question must have 4 options with exactly one correct answer. Return as JSON array: [{question, options: [a,b,c,d], correct_answer: 'a'|'b'|'c'|'d', explanation}]"
  3. Edge Function returns generated questions as JSON
  4. Save all generated questions to quiz_questions table with status = 'pending_review'
  5. Show notification badge on teacher dashboard: "Quiz ready for review"
- Teacher review screen at /teacher/quiz-review:
  - Shows all pending_review questions for a video one by one
  - Each question card shows:
    - Question text
    - All 4 options labeled A B C D
    - Which answer is marked correct (highlighted green)
    - Explanation text
    - "Keep" button (green) — sets status = 'approved'
    - "Discard" button (red) — sets status = 'rejected'
    - "Edit" button — opens inline edit mode where teacher can modify question text, options, or correct answer before approving
  - Progress indicator: "Reviewing X of 5 questions"
  - After all reviewed: "Publish Quiz" button appears
  - Publish sets all approved questions to status = 'published' and links them to the video
  - Minimum 1 approved question required to publish
  - After publish: quiz becomes visible to students in that class

---

### F-S-23 + F-S-24: Student Video Watching + XP
- Videos section accessible from student dashboard bottom nav or "Learn" tab
- Shows list of all published videos for student's class_code:
  - Video thumbnail, title, duration, XP reward shown as "+30 XP"
  - "Watched" green badge if student already completed this video
  - Videos sorted newest first
- Tapping video opens full screen video player:
  - Use video_player Flutter package
  - Standard controls: play/pause, seek bar, fullscreen toggle
  - No skip forward allowed — student must watch to 90% completion minimum
  - Progress tracked locally as video plays
  - At 90% completion: mark as completed in content_completions table
  - Award +30 XP immediately at 90% completion
  - Show XP toast "+30 XP" from top of screen
  - After video ends: show "Take Quiz" button if quiz exists for this video

---

### F-S-25: Student Quiz Taking + XP
- Accessible after watching linked video OR from Learn tab (shows locked if video not watched)
- Quiz screen shows one question at a time:
  - Question number indicator: "Question X of Y"
  - Question text in large font
  - 4 option buttons labeled A B C D
  - Tapping an option selects it — highlighted border
  - "Submit Answer" button — DISABLED until option selected
  - On submit:
    - If correct: option turns green + show explanation text + "+5 XP" micro toast
    - If wrong: selected option turns red + correct option turns green + show explanation
  - "Next Question" button appears after answer shown
  - Cannot go back to previous question
- After last question: show results screen:
  - "X out of Y correct"
  - Total XP earned from quiz: X correct × 5 XP per correct answer + 20 XP bonus if all correct
  - "Back to Learn" button
- Quiz attempts saved to quiz_attempts table:
  - student_id, video_id, score, total_questions, xp_earned, completed_at
- Student can only attempt each quiz once — shows score from first attempt if already done

---

### F-AUTH-01: Role Selection Screen
- Shown AFTER landing page, BEFORE login screen
- New route: /role-select
- Navigation flow change:
  - / (landing) → /role-select → /login → (rest of flow)
- Screen shows 3 large tap cards vertically stacked:
  - Card 1: Student icon (SVG) + "I am a Student" + subtitle "Track your daily carbon footprint"
  - Card 2: Teacher icon (SVG) + "I am a Teacher" + subtitle "Monitor your class progress"
  - Card 3: Principal icon (SVG) + "I am a Principal" + subtitle "View school-wide sustainability"
- Tapping a card:
  - Highlights selected card with colored border
  - Stores selected role in local state
  - Shows "Continue" button at bottom
- "Continue" button DISABLED until a card is selected
- On Continue: navigate to /login passing selected role as route extra
- On login screen: role field is pre-filled and hidden — user only sees class code, username, PIN
- No Figma design exists for this screen — design it with these rules:
  - Match exact colors, fonts, border radius from app_theme.dart
  - Student card accent color: green (AppTheme.primary)
  - Teacher card accent color: blue (AppTheme.infoBlue)
  - Principal card accent color: purple — add to app_theme.dart if missing
  - Cards have subtle shadow, rounded corners matching rest of app
  - App logo small at top of screen
  - "Who are you?" as screen heading

---

## Figma MCP Instructions — Critical
Before writing ANY screen's UI code follow this exact process:
1. Connect to Figma via MCP
2. Fetch the complete file and list ALL frames and pages available
3. For every screen in the app — even ones not explicitly mentioned in CLAUDE.md — check if a Figma frame exists
4. If Figma frame EXISTS for a screen:
   - Extract exact colors (hex values)
   - Extract exact font sizes, weights, line heights
   - Extract exact spacing, padding, margin values
   - Extract exact border radius values
   - Extract exact component layout and order
   - Build the screen to match pixel perfectly
   - Every color used must be added to app_theme.dart before using it in the widget
5. If Figma frame DOES NOT EXIST for a screen:
   - Look at 3 existing screens that are already built
   - Extract the design pattern: colors, spacing, card style, button style, typography
   - Apply the exact same design language to the missing screen
   - Do NOT invent new colors or styles — only use what is already in app_theme.dart
6. After building every screen: cross-check against Figma one more time and fix any differences

Figma frame names to look for (check all of these AND any additional frames in the file):
- Landing Page
- Role Selection (may not exist — design it yourself if missing)
- Student Login
- Student Onboarding
- Climate Identity / Welcome (may not exist — design it yourself if missing)
- Student Dashboard
- Checkin - Transport
- Checkin - Meal
- Checkin - Waste
- Checkin - Energy
- Checkin Result
- Student Profile
- Leaderboard
- Learn / Videos
- Video Player
- Quiz Screen
- Teacher Dashboard
- Teacher Participation List
- Add Videos
- Quiz Review
- Principal Dashboard
- Class Assignment
- Report Export

If you find ANY frame in Figma that is not listed above and not covered in CLAUDE.md features — build it anyway. Figma is the complete source of truth for screens. CLAUDE.md is the source of truth for logic and data.
