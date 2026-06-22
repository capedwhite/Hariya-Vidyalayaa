-- =============================================================================
-- HARIYA VIDYALAYA — DEMO SEED DATA
-- Run AFTER schema.sql in the Supabase SQL Editor.
-- Seeds: 1 school · 1 principal · 3 teachers · 3 classes · 8 students
-- ALL accounts use PIN: 123456
-- Safe to re-run (cleanup block runs first).
-- =============================================================================

-- =============================================================================
-- CLEANUP (removes any previous run of this seed)
-- =============================================================================
DELETE FROM auth.identities WHERE user_id IN (
  'bbbbbbbb-0001-0001-0001-000000000000',
  'bbbbbbbb-0002-0001-0001-000000000000',
  'bbbbbbbb-0002-0002-0001-000000000000',
  'bbbbbbbb-0002-0003-0001-000000000000',
  'dddddddd-0001-0001-0001-000000000000',
  'dddddddd-0001-0002-0001-000000000000',
  'dddddddd-0001-0003-0001-000000000000',
  'dddddddd-0002-0001-0001-000000000000',
  'dddddddd-0002-0002-0001-000000000000',
  'dddddddd-0002-0003-0001-000000000000',
  'dddddddd-0003-0001-0001-000000000000',
  'dddddddd-0003-0002-0001-000000000000'
);
DELETE FROM auth.users WHERE id IN (
  'bbbbbbbb-0001-0001-0001-000000000000',
  'bbbbbbbb-0002-0001-0001-000000000000',
  'bbbbbbbb-0002-0002-0001-000000000000',
  'bbbbbbbb-0002-0003-0001-000000000000',
  'dddddddd-0001-0001-0001-000000000000',
  'dddddddd-0001-0002-0001-000000000000',
  'dddddddd-0001-0003-0001-000000000000',
  'dddddddd-0002-0001-0001-000000000000',
  'dddddddd-0002-0002-0001-000000000000',
  'dddddddd-0002-0003-0001-000000000000',
  'dddddddd-0003-0001-0001-000000000000',
  'dddddddd-0003-0002-0001-000000000000'
);
DELETE FROM schools WHERE id = 'aaaaaaaa-0001-0001-0001-000000000000';

-- =============================================================================
-- 1. SCHOOL
-- =============================================================================
INSERT INTO schools (id, name, address, district) VALUES
  ('aaaaaaaa-0001-0001-0001-000000000000',
   'Shree Janajyoti Secondary School', 'Naxal, Kathmandu', 'Kathmandu');

-- =============================================================================
-- 2. AUTH USERS — Principal + 3 Teachers
-- Login: select Teacher/Principal tab · username (below) · PIN 123456
-- =============================================================================
INSERT INTO auth.users
  (id, aud, role, email, encrypted_password,
   email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
VALUES
  ('bbbbbbbb-0001-0001-0001-000000000000', 'authenticated', 'authenticated',
   'principal1@hariyavidyalaya.edu.np', crypt('123456', gen_salt('bf', 10)),
   now(), '{"provider":"email","providers":["email"]}', '{}', now(), now()),

  ('bbbbbbbb-0002-0001-0001-000000000000', 'authenticated', 'authenticated',
   'teacher1@hariyavidyalaya.edu.np',  crypt('123456', gen_salt('bf', 10)),
   now(), '{"provider":"email","providers":["email"]}', '{}', now(), now()),

  ('bbbbbbbb-0002-0002-0001-000000000000', 'authenticated', 'authenticated',
   'teacher2@hariyavidyalaya.edu.np',  crypt('123456', gen_salt('bf', 10)),
   now(), '{"provider":"email","providers":["email"]}', '{}', now(), now()),

  ('bbbbbbbb-0002-0003-0001-000000000000', 'authenticated', 'authenticated',
   'teacher3@hariyavidyalaya.edu.np',  crypt('123456', gen_salt('bf', 10)),
   now(), '{"provider":"email","providers":["email"]}', '{}', now(), now());

INSERT INTO auth.identities
  (id, provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
VALUES
  (gen_random_uuid(), 'principal1@hariyavidyalaya.edu.np',
   'bbbbbbbb-0001-0001-0001-000000000000',
   jsonb_build_object('sub','bbbbbbbb-0001-0001-0001-000000000000','email','principal1@hariyavidyalaya.edu.np'),
   'email', now(), now(), now()),

  (gen_random_uuid(), 'teacher1@hariyavidyalaya.edu.np',
   'bbbbbbbb-0002-0001-0001-000000000000',
   jsonb_build_object('sub','bbbbbbbb-0002-0001-0001-000000000000','email','teacher1@hariyavidyalaya.edu.np'),
   'email', now(), now(), now()),

  (gen_random_uuid(), 'teacher2@hariyavidyalaya.edu.np',
   'bbbbbbbb-0002-0002-0001-000000000000',
   jsonb_build_object('sub','bbbbbbbb-0002-0002-0001-000000000000','email','teacher2@hariyavidyalaya.edu.np'),
   'email', now(), now(), now()),

  (gen_random_uuid(), 'teacher3@hariyavidyalaya.edu.np',
   'bbbbbbbb-0002-0003-0001-000000000000',
   jsonb_build_object('sub','bbbbbbbb-0002-0003-0001-000000000000','email','teacher3@hariyavidyalaya.edu.np'),
   'email', now(), now(), now());

-- =============================================================================
-- 3. CLASSES
-- =============================================================================
INSERT INTO classes (id, school_id, teacher_id, name, class_code) VALUES
  ('cccccccc-0001-0001-0001-000000000000',
   'aaaaaaaa-0001-0001-0001-000000000000', 'bbbbbbbb-0002-0001-0001-000000000000',
   'Grade 8A', 'JAJ8A'),

  ('cccccccc-0002-0001-0001-000000000000',
   'aaaaaaaa-0001-0001-0001-000000000000', 'bbbbbbbb-0002-0002-0001-000000000000',
   'Grade 9A', 'JAJ9A'),

  ('cccccccc-0003-0001-0001-000000000000',
   'aaaaaaaa-0001-0001-0001-000000000000', 'bbbbbbbb-0002-0003-0001-000000000000',
   'Grade 9B', 'JAJ9B');

-- =============================================================================
-- 4. USER_PROFILES — Principal + Teachers
-- =============================================================================
INSERT INTO user_profiles
  (id, school_id, class_id, role, username, display_name, onboarding_complete, climate_level)
VALUES
  ('bbbbbbbb-0001-0001-0001-000000000000',
   'aaaaaaaa-0001-0001-0001-000000000000', NULL,
   'principal', 'principal1', 'Principal Sharma', TRUE, 'New Warrior'),

  ('bbbbbbbb-0002-0001-0001-000000000000',
   'aaaaaaaa-0001-0001-0001-000000000000', 'cccccccc-0001-0001-0001-000000000000',
   'teacher', 'teacher1', 'Ram Bahadur Shrestha', TRUE, 'New Warrior'),

  ('bbbbbbbb-0002-0002-0001-000000000000',
   'aaaaaaaa-0001-0001-0001-000000000000', 'cccccccc-0002-0001-0001-000000000000',
   'teacher', 'teacher2', 'Sita Devi Karki', TRUE, 'New Warrior'),

  ('bbbbbbbb-0002-0003-0001-000000000000',
   'aaaaaaaa-0001-0001-0001-000000000000', 'cccccccc-0003-0001-0001-000000000000',
   'teacher', 'teacher3', 'Bikash Kumar Rai', TRUE, 'New Warrior');

-- =============================================================================
-- 5. AUTH USERS — 8 Students
-- Login: select Student tab · class code (below) · username (below) · PIN 123456
-- =============================================================================
INSERT INTO auth.users
  (id, aud, role, email, encrypted_password,
   email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
VALUES
  -- Grade 8A  (class code: JAJ8A)
  ('dddddddd-0001-0001-0001-000000000000', 'authenticated', 'authenticated',
   'aarav.jaj8a@hariyavidyalaya.edu.np',  crypt('123456', gen_salt('bf', 10)),
   now(), '{"provider":"email","providers":["email"]}', '{}', now(), now()),

  ('dddddddd-0001-0002-0001-000000000000', 'authenticated', 'authenticated',
   'bibek.jaj8a@hariyavidyalaya.edu.np',  crypt('123456', gen_salt('bf', 10)),
   now(), '{"provider":"email","providers":["email"]}', '{}', now(), now()),

  ('dddddddd-0001-0003-0001-000000000000', 'authenticated', 'authenticated',
   'chanda.jaj8a@hariyavidyalaya.edu.np', crypt('123456', gen_salt('bf', 10)),
   now(), '{"provider":"email","providers":["email"]}', '{}', now(), now()),

  -- Grade 9A  (class code: JAJ9A)
  ('dddddddd-0002-0001-0001-000000000000', 'authenticated', 'authenticated',
   'deepa.jaj9a@hariyavidyalaya.edu.np',  crypt('123456', gen_salt('bf', 10)),
   now(), '{"provider":"email","providers":["email"]}', '{}', now(), now()),

  ('dddddddd-0002-0002-0001-000000000000', 'authenticated', 'authenticated',
   'eshwar.jaj9a@hariyavidyalaya.edu.np', crypt('123456', gen_salt('bf', 10)),
   now(), '{"provider":"email","providers":["email"]}', '{}', now(), now()),

  ('dddddddd-0002-0003-0001-000000000000', 'authenticated', 'authenticated',
   'fiona.jaj9a@hariyavidyalaya.edu.np',  crypt('123456', gen_salt('bf', 10)),
   now(), '{"provider":"email","providers":["email"]}', '{}', now(), now()),

  -- Grade 9B  (class code: JAJ9B)
  ('dddddddd-0003-0001-0001-000000000000', 'authenticated', 'authenticated',
   'gita.jaj9b@hariyavidyalaya.edu.np',   crypt('123456', gen_salt('bf', 10)),
   now(), '{"provider":"email","providers":["email"]}', '{}', now(), now()),

  ('dddddddd-0003-0002-0001-000000000000', 'authenticated', 'authenticated',
   'hari.jaj9b@hariyavidyalaya.edu.np',   crypt('123456', gen_salt('bf', 10)),
   now(), '{"provider":"email","providers":["email"]}', '{}', now(), now());

-- =============================================================================
-- 6. AUTH IDENTITIES — Students
-- =============================================================================
INSERT INTO auth.identities
  (id, provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
VALUES
  (gen_random_uuid(), 'aarav.jaj8a@hariyavidyalaya.edu.np',  'dddddddd-0001-0001-0001-000000000000',
   jsonb_build_object('sub','dddddddd-0001-0001-0001-000000000000','email','aarav.jaj8a@hariyavidyalaya.edu.np'),
   'email', now(), now(), now()),

  (gen_random_uuid(), 'bibek.jaj8a@hariyavidyalaya.edu.np',  'dddddddd-0001-0002-0001-000000000000',
   jsonb_build_object('sub','dddddddd-0001-0002-0001-000000000000','email','bibek.jaj8a@hariyavidyalaya.edu.np'),
   'email', now(), now(), now()),

  (gen_random_uuid(), 'chanda.jaj8a@hariyavidyalaya.edu.np', 'dddddddd-0001-0003-0001-000000000000',
   jsonb_build_object('sub','dddddddd-0001-0003-0001-000000000000','email','chanda.jaj8a@hariyavidyalaya.edu.np'),
   'email', now(), now(), now()),

  (gen_random_uuid(), 'deepa.jaj9a@hariyavidyalaya.edu.np',  'dddddddd-0002-0001-0001-000000000000',
   jsonb_build_object('sub','dddddddd-0002-0001-0001-000000000000','email','deepa.jaj9a@hariyavidyalaya.edu.np'),
   'email', now(), now(), now()),

  (gen_random_uuid(), 'eshwar.jaj9a@hariyavidyalaya.edu.np', 'dddddddd-0002-0002-0001-000000000000',
   jsonb_build_object('sub','dddddddd-0002-0002-0001-000000000000','email','eshwar.jaj9a@hariyavidyalaya.edu.np'),
   'email', now(), now(), now()),

  (gen_random_uuid(), 'fiona.jaj9a@hariyavidyalaya.edu.np',  'dddddddd-0002-0003-0001-000000000000',
   jsonb_build_object('sub','dddddddd-0002-0003-0001-000000000000','email','fiona.jaj9a@hariyavidyalaya.edu.np'),
   'email', now(), now(), now()),

  (gen_random_uuid(), 'gita.jaj9b@hariyavidyalaya.edu.np',   'dddddddd-0003-0001-0001-000000000000',
   jsonb_build_object('sub','dddddddd-0003-0001-0001-000000000000','email','gita.jaj9b@hariyavidyalaya.edu.np'),
   'email', now(), now(), now()),

  (gen_random_uuid(), 'hari.jaj9b@hariyavidyalaya.edu.np',   'dddddddd-0003-0002-0001-000000000000',
   jsonb_build_object('sub','dddddddd-0003-0002-0001-000000000000','email','hari.jaj9b@hariyavidyalaya.edu.np'),
   'email', now(), now(), now());

-- =============================================================================
-- 7. USER_PROFILES — Students (onboarding_complete = TRUE)
-- =============================================================================
INSERT INTO user_profiles
  (id, school_id, class_id, role, username, display_name, onboarding_complete, climate_level)
VALUES
  ('dddddddd-0001-0001-0001-000000000000',
   'aaaaaaaa-0001-0001-0001-000000000000', 'cccccccc-0001-0001-0001-000000000000',
   'student', 'aarav',  'Aarav Shrestha',       TRUE, 'New Warrior'),

  ('dddddddd-0001-0002-0001-000000000000',
   'aaaaaaaa-0001-0001-0001-000000000000', 'cccccccc-0001-0001-0001-000000000000',
   'student', 'bibek',  'Bibek Tamang',          TRUE, 'New Warrior'),

  ('dddddddd-0001-0003-0001-000000000000',
   'aaaaaaaa-0001-0001-0001-000000000000', 'cccccccc-0001-0001-0001-000000000000',
   'student', 'chanda', 'Chanda Gurung',         TRUE, 'New Warrior'),

  ('dddddddd-0002-0001-0001-000000000000',
   'aaaaaaaa-0001-0001-0001-000000000000', 'cccccccc-0002-0001-0001-000000000000',
   'student', 'deepa',  'Deepa Rai',             TRUE, 'New Warrior'),

  ('dddddddd-0002-0002-0001-000000000000',
   'aaaaaaaa-0001-0001-0001-000000000000', 'cccccccc-0002-0001-0001-000000000000',
   'student', 'eshwar', 'Eshwar Bhattarai',      TRUE, 'New Warrior'),

  ('dddddddd-0002-0003-0001-000000000000',
   'aaaaaaaa-0001-0001-0001-000000000000', 'cccccccc-0002-0001-0001-000000000000',
   'student', 'fiona',  'Fiona Lama',            TRUE, 'New Warrior'),

  ('dddddddd-0003-0001-0001-000000000000',
   'aaaaaaaa-0001-0001-0001-000000000000', 'cccccccc-0003-0001-0001-000000000000',
   'student', 'gita',   'Gita Magar',            TRUE, 'New Warrior'),

  ('dddddddd-0003-0002-0001-000000000000',
   'aaaaaaaa-0001-0001-0001-000000000000', 'cccccccc-0003-0001-0001-000000000000',
   'student', 'hari',   'Hari Bahadur Thapa',    TRUE, 'New Warrior');
