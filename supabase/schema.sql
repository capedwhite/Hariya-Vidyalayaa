-- =============================================================================
-- HARIYA VIDYALAYA — SUPABASE SCHEMA
-- Run in Supabase SQL Editor: Dashboard → SQL Editor → New Query → Run
-- This script drops everything first, then recreates clean.
-- =============================================================================

-- =============================================================================
-- STEP 0: DROP EVERYTHING (reverse FK order)
-- =============================================================================
DROP TABLE IF EXISTS eco_challenges       CASCADE;
DROP TABLE IF EXISTS task_submissions     CASCADE;
DROP TABLE IF EXISTS quiz_attempts        CASCADE;
DROP TABLE IF EXISTS quizzes              CASCADE;
DROP TABLE IF EXISTS content_completions  CASCADE;
DROP TABLE IF EXISTS videos              CASCADE;
DROP TABLE IF EXISTS class_badges         CASCADE;
DROP TABLE IF EXISTS class_progress       CASCADE;
DROP TABLE IF EXISTS user_badges          CASCADE;
DROP TABLE IF EXISTS badges              CASCADE;
DROP TABLE IF EXISTS xp_events           CASCADE;
DROP TABLE IF EXISTS daily_logs          CASCADE;
DROP TABLE IF EXISTS user_profiles       CASCADE;
DROP TABLE IF EXISTS classes             CASCADE;
DROP TABLE IF EXISTS schools             CASCADE;

DROP FUNCTION IF EXISTS update_updated_at_column() CASCADE;
DROP FUNCTION IF EXISTS get_my_role()              CASCADE;
DROP FUNCTION IF EXISTS get_my_class_id()          CASCADE;
DROP FUNCTION IF EXISTS get_my_school_id()         CASCADE;

-- =============================================================================
-- STEP 1: EXTENSIONS
-- =============================================================================
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- =============================================================================
-- 1. SCHOOLS
-- =============================================================================
CREATE TABLE schools (
    id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    name       TEXT        NOT NULL,
    address    TEXT,
    district   TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- 2. CLASSES
-- class_code is the 6-character code students use to log in.
-- =============================================================================
CREATE TABLE classes (
    id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id  UUID        NOT NULL REFERENCES schools(id) ON DELETE CASCADE,
    teacher_id UUID        REFERENCES auth.users(id) ON DELETE SET NULL,
    name       TEXT        NOT NULL,
    class_code TEXT        NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- 3. USER_PROFILES
-- Extends auth.users with all app-specific data.
-- =============================================================================
CREATE TABLE user_profiles (
    id                    UUID        PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    school_id             UUID        REFERENCES schools(id) ON DELETE SET NULL,
    class_id              UUID        REFERENCES classes(id) ON DELETE SET NULL,
    role                  TEXT        NOT NULL CHECK (role IN ('student','teacher','principal')),
    username              TEXT        NOT NULL,
    display_name          TEXT,
    is_rural              BOOLEAN     NOT NULL DEFAULT FALSE,
    home_distance_km      NUMERIC(6,2),
    energy_type           TEXT,       -- 'grid','solar','biogas','kerosene','mixed'
    water_source          TEXT,       -- 'tap','well','river','rainwater'
    cooking_fuel          TEXT,       -- 'wood','gas','electric','biogas'
    has_agricultural_land BOOLEAN,
    has_forest_access     BOOLEAN,
    total_xp              INTEGER     NOT NULL DEFAULT 0,
    current_streak        INTEGER     NOT NULL DEFAULT 0,
    longest_streak        INTEGER     NOT NULL DEFAULT 0,
    climate_level         TEXT        NOT NULL DEFAULT 'New Warrior'
                              CHECK (climate_level IN (
                                  'New Warrior','Eco Explorer','Green Guardian',
                                  'Climate Champion','Legend'
                              )),
    onboarding_complete   BOOLEAN     NOT NULL DEFAULT FALSE,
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
-- One row per student per day. Supports both urban and rural flows.
-- =============================================================================
CREATE TABLE daily_logs (
    id                      UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id                 UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    class_id                UUID        NOT NULL REFERENCES classes(id) ON DELETE CASCADE,
    log_date                DATE        NOT NULL DEFAULT CURRENT_DATE,
    flow_type               TEXT        NOT NULL CHECK (flow_type IN ('urban','rural')),
    transport_type          TEXT,       -- 'walking','cycling','microbus','bus','private_vehicle'
    commute_distance_km     NUMERIC(6,2),
    meal_type               TEXT,       -- 'meat','vegetarian','vegan'
    waste_level             TEXT,       -- 'low','medium','high'
    agricultural_waste_type TEXT,
    cooking_fuel_today      TEXT,
    market_distance_km      NUMERIC(6,2),
    total_co2_kg            NUMERIC(8,4),
    transport_co2_kg        NUMERIC(8,4),
    food_co2_kg             NUMERIC(8,4),
    waste_co2_kg            NUMERIC(8,4),
    synced_at               TIMESTAMPTZ,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, log_date)
);

-- =============================================================================
-- 5. XP_EVENTS
-- Immutable append-only log of every XP award.
-- source: 'daily_log','video_complete','quiz_correct','task_verified','streak_bonus'
-- =============================================================================
CREATE TABLE xp_events (
    id           UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id      UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    source       TEXT        NOT NULL,
    xp_awarded   INTEGER     NOT NULL CHECK (xp_awarded > 0),
    reference_id UUID,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- 6. BADGES  (master list — seeded below)
-- =============================================================================
CREATE TABLE badges (
    id             UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    code           TEXT        NOT NULL UNIQUE,
    name_en        TEXT        NOT NULL,
    name_ne        TEXT        NOT NULL,
    description_en TEXT,
    description_ne TEXT,
    icon_asset     TEXT,
    category       TEXT        NOT NULL CHECK (category IN ('streak','log','eco','learning','class')),
    created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- 7. USER_BADGES
-- =============================================================================
CREATE TABLE user_badges (
    id        UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id   UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    badge_id  UUID        NOT NULL REFERENCES badges(id) ON DELETE CASCADE,
    earned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, badge_id)
);

-- =============================================================================
-- 8. CLASS_PROGRESS  (daily aggregated stats — realtime subscription target)
-- =============================================================================
CREATE TABLE class_progress (
    id                       UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    class_id                 UUID        NOT NULL REFERENCES classes(id) ON DELETE CASCADE,
    progress_date            DATE        NOT NULL DEFAULT CURRENT_DATE,
    total_students           INTEGER     NOT NULL DEFAULT 0,
    checked_in_count         INTEGER     NOT NULL DEFAULT 0,
    total_co2_kg             NUMERIC(10,4) NOT NULL DEFAULT 0,
    avg_co2_per_student_kg   NUMERIC(8,4),
    co2_saved_vs_baseline_kg NUMERIC(10,4),
    milestone_level          INTEGER     NOT NULL DEFAULT 0, -- 0=none,1=25%,2=50%,3=75%,4=100%
    created_at               TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at               TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (class_id, progress_date)
);

CREATE TRIGGER trg_class_progress_updated_at
    BEFORE UPDATE ON class_progress
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =============================================================================
-- 9. CLASS_BADGES  (collective achievements earned by the whole class)
-- badge_type: 'full_participation','green_week','carbon_champions'
-- =============================================================================
CREATE TABLE class_badges (
    id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    class_id   UUID        NOT NULL REFERENCES classes(id) ON DELETE CASCADE,
    badge_type TEXT        NOT NULL,
    badge_name TEXT        NOT NULL,
    earned_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    details    JSONB
);

-- =============================================================================
-- 10. VIDEOS
-- =============================================================================
CREATE TABLE videos (
    id               UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id        UUID        REFERENCES schools(id) ON DELETE CASCADE,
    uploaded_by      UUID        REFERENCES auth.users(id) ON DELETE SET NULL,
    title_en         TEXT        NOT NULL,
    title_ne         TEXT,
    description_en   TEXT,
    description_ne   TEXT,
    video_url        TEXT        NOT NULL,
    thumbnail_url    TEXT,
    duration_seconds INTEGER,
    xp_reward        INTEGER     NOT NULL DEFAULT 30,
    is_published     BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- 11. CONTENT_COMPLETIONS
-- =============================================================================
CREATE TABLE content_completions (
    id           UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id      UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    video_id     UUID        NOT NULL REFERENCES videos(id) ON DELETE CASCADE,
    completed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, video_id)
);

-- =============================================================================
-- 12. QUIZZES  (one row = one question)
-- status: 'pending_review' → teacher reviewing AI-generated
--         'approved'       → teacher approved, not yet published
--         'rejected'       → teacher discarded
--         'published'      → live and visible to students
-- =============================================================================
CREATE TABLE quizzes (
    id             UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    video_id       UUID        REFERENCES videos(id) ON DELETE SET NULL,
    school_id      UUID        REFERENCES schools(id) ON DELETE CASCADE,
    created_by     UUID        REFERENCES auth.users(id) ON DELETE SET NULL,
    topic          TEXT        NOT NULL DEFAULT '',
    question_en    TEXT        NOT NULL,
    question_ne    TEXT,
    option_a_en    TEXT        NOT NULL,
    option_b_en    TEXT        NOT NULL,
    option_c_en    TEXT        NOT NULL,
    option_d_en    TEXT        NOT NULL,
    option_a_ne    TEXT,
    option_b_ne    TEXT,
    option_c_ne    TEXT,
    option_d_ne    TEXT,
    correct_option TEXT        NOT NULL CHECK (correct_option IN ('a','b','c','d')),
    explanation    TEXT,
    xp_reward      INTEGER     NOT NULL DEFAULT 5,
    status         TEXT        NOT NULL DEFAULT 'published'
                       CHECK (status IN ('pending_review','approved','rejected','published')),
    created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- 13. QUIZ_ATTEMPTS  (one attempt per student per question)
-- =============================================================================
CREATE TABLE quiz_attempts (
    id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    quiz_id         UUID        NOT NULL REFERENCES quizzes(id) ON DELETE CASCADE,
    selected_option TEXT        NOT NULL CHECK (selected_option IN ('a','b','c','d')),
    is_correct      BOOLEAN     NOT NULL,
    xp_awarded      INTEGER     NOT NULL DEFAULT 0,
    attempted_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, quiz_id)
);

-- =============================================================================
-- 14. TASK_SUBMISSIONS  (student submits, teacher verifies)
-- =============================================================================
CREATE TABLE task_submissions (
    id               UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id          UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    class_id         UUID        NOT NULL REFERENCES classes(id) ON DELETE CASCADE,
    challenge_id     UUID,
    task_description TEXT        NOT NULL,
    status           TEXT        NOT NULL DEFAULT 'pending'
                         CHECK (status IN ('pending','approved','rejected')),
    verified_by      UUID        REFERENCES auth.users(id) ON DELETE SET NULL,
    verified_at      TIMESTAMPTZ,
    xp_awarded       INTEGER,
    submitted_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- 15. ECO_CHALLENGES  (personalised weekly challenges per student)
-- =============================================================================
CREATE TABLE eco_challenges (
    id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    challenge_type  TEXT        NOT NULL CHECK (challenge_type IN ('transport','food','waste')),
    title_en        TEXT        NOT NULL,
    title_ne        TEXT,
    description_en  TEXT,
    description_ne  TEXT,
    target_value    NUMERIC(8,2),
    target_unit     TEXT,
    week_start_date DATE        NOT NULL,
    week_end_date   DATE        NOT NULL,
    is_completed    BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- INDEXES
-- =============================================================================
CREATE INDEX idx_daily_logs_user_date       ON daily_logs (user_id, log_date DESC);
CREATE INDEX idx_daily_logs_class_date      ON daily_logs (class_id, log_date DESC);
CREATE INDEX idx_xp_events_user             ON xp_events (user_id, created_at DESC);
CREATE INDEX idx_user_badges_user           ON user_badges (user_id);
CREATE INDEX idx_class_progress_class_date  ON class_progress (class_id, progress_date DESC);
CREATE INDEX idx_class_badges_class         ON class_badges (class_id, earned_at DESC);
CREATE INDEX idx_content_completions_user   ON content_completions (user_id);
CREATE INDEX idx_quizzes_video_status       ON quizzes (video_id, status);
CREATE INDEX idx_quiz_attempts_user         ON quiz_attempts (user_id);
CREATE INDEX idx_task_submissions_class     ON task_submissions (class_id, status);
CREATE INDEX idx_eco_challenges_user_week   ON eco_challenges (user_id, week_start_date);

-- =============================================================================
-- RLS — enable on all tables
-- =============================================================================
ALTER TABLE schools             ENABLE ROW LEVEL SECURITY;
ALTER TABLE classes             ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_profiles       ENABLE ROW LEVEL SECURITY;
ALTER TABLE daily_logs          ENABLE ROW LEVEL SECURITY;
ALTER TABLE xp_events           ENABLE ROW LEVEL SECURITY;
ALTER TABLE badges              ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_badges         ENABLE ROW LEVEL SECURITY;
ALTER TABLE class_progress      ENABLE ROW LEVEL SECURITY;
ALTER TABLE class_badges        ENABLE ROW LEVEL SECURITY;
ALTER TABLE videos              ENABLE ROW LEVEL SECURITY;
ALTER TABLE content_completions ENABLE ROW LEVEL SECURITY;
ALTER TABLE quizzes             ENABLE ROW LEVEL SECURITY;
ALTER TABLE quiz_attempts       ENABLE ROW LEVEL SECURITY;
ALTER TABLE task_submissions    ENABLE ROW LEVEL SECURITY;
ALTER TABLE eco_challenges      ENABLE ROW LEVEL SECURITY;

-- =============================================================================
-- RLS HELPER FUNCTIONS  (SECURITY DEFINER so they bypass RLS when called)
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
-- RLS POLICIES
-- =============================================================================

-- SCHOOLS
CREATE POLICY "read own school"    ON schools FOR SELECT TO authenticated
    USING (id = get_my_school_id());
CREATE POLICY "principal update school" ON schools FOR UPDATE TO authenticated
    USING (get_my_role() = 'principal' AND id = get_my_school_id());

-- CLASSES
CREATE POLICY "students read own class"  ON classes FOR SELECT TO authenticated
    USING (id = get_my_class_id());
CREATE POLICY "staff read school classes" ON classes FOR SELECT TO authenticated
    USING (get_my_role() IN ('teacher','principal') AND school_id = get_my_school_id());
CREATE POLICY "principal update classes" ON classes FOR UPDATE TO authenticated
    USING (get_my_role() = 'principal' AND school_id = get_my_school_id());

-- USER_PROFILES
CREATE POLICY "read own profile"           ON user_profiles FOR SELECT TO authenticated
    USING (id = auth.uid());
CREATE POLICY "insert own profile"         ON user_profiles FOR INSERT TO authenticated
    WITH CHECK (id = auth.uid());
CREATE POLICY "update own profile"         ON user_profiles FOR UPDATE TO authenticated
    USING (id = auth.uid());
CREATE POLICY "teacher reads class profiles" ON user_profiles FOR SELECT TO authenticated
    USING (get_my_role() = 'teacher' AND class_id = get_my_class_id());
CREATE POLICY "principal reads school profiles" ON user_profiles FOR SELECT TO authenticated
    USING (get_my_role() = 'principal' AND school_id = get_my_school_id());

-- DAILY_LOGS
CREATE POLICY "read own logs"         ON daily_logs FOR SELECT TO authenticated
    USING (user_id = auth.uid());
CREATE POLICY "insert own log"        ON daily_logs FOR INSERT TO authenticated
    WITH CHECK (user_id = auth.uid());
CREATE POLICY "update own log"        ON daily_logs FOR UPDATE TO authenticated
    USING (user_id = auth.uid());
CREATE POLICY "teacher reads class logs" ON daily_logs FOR SELECT TO authenticated
    USING (get_my_role() = 'teacher' AND class_id = get_my_class_id());
CREATE POLICY "principal reads school logs" ON daily_logs FOR SELECT TO authenticated
    USING (get_my_role() = 'principal' AND
           class_id IN (SELECT id FROM classes WHERE school_id = get_my_school_id()));

-- XP_EVENTS
CREATE POLICY "read own xp"    ON xp_events FOR SELECT TO authenticated
    USING (user_id = auth.uid());
CREATE POLICY "insert own xp"  ON xp_events FOR INSERT TO authenticated
    WITH CHECK (user_id = auth.uid());
CREATE POLICY "teacher reads class xp" ON xp_events FOR SELECT TO authenticated
    USING (get_my_role() = 'teacher' AND
           user_id IN (SELECT id FROM user_profiles WHERE class_id = get_my_class_id()));

-- BADGES  (public read)
CREATE POLICY "anyone reads badges" ON badges FOR SELECT TO authenticated USING (true);

-- USER_BADGES
CREATE POLICY "read own badges"    ON user_badges FOR SELECT TO authenticated
    USING (user_id = auth.uid());
CREATE POLICY "insert own badge"   ON user_badges FOR INSERT TO authenticated
    WITH CHECK (user_id = auth.uid());
CREATE POLICY "teacher reads class badges" ON user_badges FOR SELECT TO authenticated
    USING (get_my_role() = 'teacher' AND
           user_id IN (SELECT id FROM user_profiles WHERE class_id = get_my_class_id()));

-- CLASS_PROGRESS
CREATE POLICY "read own class progress" ON class_progress FOR SELECT TO authenticated
    USING (class_id = get_my_class_id());
CREATE POLICY "principal reads school progress" ON class_progress FOR SELECT TO authenticated
    USING (get_my_role() = 'principal' AND
           class_id IN (SELECT id FROM classes WHERE school_id = get_my_school_id()));
CREATE POLICY "insert class progress" ON class_progress FOR INSERT TO authenticated
    WITH CHECK (class_id = get_my_class_id());
CREATE POLICY "update class progress" ON class_progress FOR UPDATE TO authenticated
    USING (class_id = get_my_class_id());

-- CLASS_BADGES
CREATE POLICY "read own class badges" ON class_badges FOR SELECT TO authenticated
    USING (class_id = get_my_class_id());
CREATE POLICY "principal reads school class badges" ON class_badges FOR SELECT TO authenticated
    USING (get_my_role() = 'principal' AND
           class_id IN (SELECT id FROM classes WHERE school_id = get_my_school_id()));
CREATE POLICY "insert class badge" ON class_badges FOR INSERT TO authenticated
    WITH CHECK (class_id = get_my_class_id());

-- VIDEOS
CREATE POLICY "read published videos" ON videos FOR SELECT TO authenticated
    USING (is_published = true AND school_id = get_my_school_id());
CREATE POLICY "teacher reads own videos" ON videos FOR SELECT TO authenticated
    USING (get_my_role() = 'teacher' AND uploaded_by = auth.uid());
CREATE POLICY "teacher inserts video"    ON videos FOR INSERT TO authenticated
    WITH CHECK (get_my_role() = 'teacher' AND school_id = get_my_school_id());
CREATE POLICY "teacher updates own video" ON videos FOR UPDATE TO authenticated
    USING (get_my_role() = 'teacher' AND uploaded_by = auth.uid());
CREATE POLICY "teacher deletes own video" ON videos FOR DELETE TO authenticated
    USING (get_my_role() = 'teacher' AND uploaded_by = auth.uid());

-- CONTENT_COMPLETIONS
CREATE POLICY "own completions" ON content_completions FOR ALL TO authenticated
    USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

-- QUIZZES
CREATE POLICY "students read published quizzes" ON quizzes FOR SELECT TO authenticated
    USING (status = 'published' AND school_id = get_my_school_id());
CREATE POLICY "teacher reads own quizzes" ON quizzes FOR SELECT TO authenticated
    USING (get_my_role() = 'teacher' AND created_by = auth.uid());
CREATE POLICY "teacher inserts quiz"     ON quizzes FOR INSERT TO authenticated
    WITH CHECK (get_my_role() = 'teacher' AND school_id = get_my_school_id());
CREATE POLICY "teacher updates own quiz" ON quizzes FOR UPDATE TO authenticated
    USING (get_my_role() = 'teacher' AND created_by = auth.uid());
CREATE POLICY "teacher deletes own quiz" ON quizzes FOR DELETE TO authenticated
    USING (get_my_role() = 'teacher' AND created_by = auth.uid());

-- QUIZ_ATTEMPTS
CREATE POLICY "own quiz attempts" ON quiz_attempts FOR ALL TO authenticated
    USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());
CREATE POLICY "teacher reads class attempts" ON quiz_attempts FOR SELECT TO authenticated
    USING (get_my_role() = 'teacher' AND
           user_id IN (SELECT id FROM user_profiles WHERE class_id = get_my_class_id()));

-- TASK_SUBMISSIONS
CREATE POLICY "own submissions"       ON task_submissions FOR SELECT TO authenticated
    USING (user_id = auth.uid());
CREATE POLICY "insert own submission" ON task_submissions FOR INSERT TO authenticated
    WITH CHECK (user_id = auth.uid());
CREATE POLICY "teacher reads class submissions" ON task_submissions FOR SELECT TO authenticated
    USING (get_my_role() = 'teacher' AND class_id = get_my_class_id());
CREATE POLICY "teacher updates class submissions" ON task_submissions FOR UPDATE TO authenticated
    USING (get_my_role() = 'teacher' AND class_id = get_my_class_id());

-- ECO_CHALLENGES
CREATE POLICY "own challenges" ON eco_challenges FOR ALL TO authenticated
    USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

-- =============================================================================
-- REALTIME  (tables the Flutter app subscribes to)
-- =============================================================================
ALTER PUBLICATION supabase_realtime ADD TABLE class_progress;
ALTER PUBLICATION supabase_realtime ADD TABLE daily_logs;
ALTER PUBLICATION supabase_realtime ADD TABLE task_submissions;

-- =============================================================================
-- BADGE SEED DATA  (master list — do not edit codes, app references them)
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

-- =============================================================================
-- ATOMIC XP INCREMENT RPC
-- Prevents the read-then-add race condition when multiple XP sources
-- fire close together (video watched + quiz correct in the same session).
-- Call via: supabase.rpc('increment_user_xp', {'user_id': uid, 'amount': n})
-- =============================================================================
CREATE OR REPLACE FUNCTION increment_user_xp(p_user_id UUID, p_amount INT)
RETURNS void LANGUAGE sql SECURITY DEFINER AS $$
  UPDATE user_profiles
     SET total_xp   = total_xp + p_amount,
         updated_at = NOW()
   WHERE id = p_user_id;
$$;

GRANT EXECUTE ON FUNCTION increment_user_xp(UUID, INT) TO authenticated;
