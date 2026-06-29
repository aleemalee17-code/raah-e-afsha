-- ============================================================
-- Raah-e-Afsha  Database Schema (PostgreSQL)
-- Ye file pehli baar app chalne par khud database banati hai.
-- ============================================================

-- UUID banane ke liye extension
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ---------- Parents (walidain) ----------
CREATE TABLE IF NOT EXISTS parents (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name        VARCHAR(100) NOT NULL,
    email       VARCHAR(150) UNIQUE,
    created_at  TIMESTAMP DEFAULT NOW()
);

-- ---------- Students (bachay) ----------
CREATE TABLE IF NOT EXISTS students (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(100) NOT NULL,
    date_of_birth   DATE,
    age_group       VARCHAR(10) NOT NULL,   -- '4-5','6-7','8-9','10'
    parent_id       UUID REFERENCES parents(id),
    avatar_id       INTEGER,
    current_level   INTEGER DEFAULT 1,
    total_xp        INTEGER DEFAULT 0,
    streak_current  INTEGER DEFAULT 0,
    streak_best     INTEGER DEFAULT 0,
    last_session_at TIMESTAMP,
    created_at      TIMESTAMP DEFAULT NOW()
);

-- ---------- Lessons (sabaq) ----------
CREATE TABLE IF NOT EXISTS lessons (
    id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    module                VARCHAR(40) NOT NULL,  -- noorani_qaida, duas, hadith, salah...
    lesson_number         INTEGER,
    title                 VARCHAR(200),
    arabic_content        TEXT,
    transliteration       TEXT,
    translation           TEXT,
    audio_url             VARCHAR(500),          -- Qari ki pehle se record ki hui awaaz
    difficulty_level      INTEGER,               -- 1 se 5
    age_min               INTEGER DEFAULT 4,
    age_max               INTEGER DEFAULT 10,
    prerequisite_lesson_id UUID REFERENCES lessons(id),
    embedding_id          VARCHAR(100)
);

-- ---------- Student Progress (bachay ki taraqqi) ----------
CREATE TABLE IF NOT EXISTS student_progress (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id       UUID REFERENCES students(id),
    lesson_id        UUID REFERENCES lessons(id),
    status           VARCHAR(20) DEFAULT 'not_started', -- not_started, in_progress, mastered
    accuracy_score   DECIMAL(5,2),
    attempts_total   INTEGER DEFAULT 0,
    srs_ease_factor  DECIMAL(4,2) DEFAULT 2.50,
    srs_interval_days INTEGER DEFAULT 1,
    next_review_at   TIMESTAMP,
    last_reviewed_at TIMESTAMP,
    mastered_at      TIMESTAMP
);

-- ---------- Duas ----------
CREATE TABLE IF NOT EXISTS duas (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name             VARCHAR(200),
    arabic_text      TEXT,
    transliteration  TEXT,
    translation_en   TEXT,
    occasion         VARCHAR(200),
    source_reference VARCHAR(300),
    audio_url        VARCHAR(500),
    level            INTEGER
);

-- ---------- Hadith ----------
CREATE TABLE IF NOT EXISTS hadith (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    arabic_text      TEXT,
    transliteration  TEXT,
    translation_en   TEXT,
    narrator         VARCHAR(200),
    source           VARCHAR(200),
    tier             VARCHAR(1),   -- A, B, C
    theme            VARCHAR(100),
    child_story      TEXT,
    audio_url        VARCHAR(500)
);

-- ---------- AI Sessions ----------
CREATE TABLE IF NOT EXISTS ai_sessions (
    id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id           UUID REFERENCES students(id),
    lesson_id            UUID REFERENCES lessons(id),
    session_type         VARCHAR(20),  -- new_lesson, revision, practice, free_talk, story
    started_at           TIMESTAMP,
    ended_at             TIMESTAMP,
    turns_count          INTEGER,
    xp_earned            INTEGER DEFAULT 0,
    conversation_log     JSONB,
    pronunciation_scores JSONB,
    missions_assigned    JSONB
);

-- ---------- Missions (homework) ----------
CREATE TABLE IF NOT EXISTS missions (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id      UUID REFERENCES students(id),
    session_id      UUID REFERENCES ai_sessions(id),
    mission_text    TEXT,
    assigned_at     TIMESTAMP,
    due_at          TIMESTAMP,
    status          VARCHAR(20) DEFAULT 'assigned', -- assigned, completed, skipped, expired
    completed_at    TIMESTAMP,
    parent_verified BOOLEAN DEFAULT FALSE
);

-- ---------- Curriculum Lessons (Qurani Qaida — 24 sabaq) ----------
-- Ye table CSV file se khud bhar jati hai jab app pehli baar chalti hai.
-- Columns: qurani_qaida_bilingual.csv ki structure ke mutabiq
CREATE TABLE IF NOT EXISTS curriculum_lessons (
    lesson_id       TEXT PRIMARY KEY,  -- jaise QQ-01
    lesson_number   INTEGER,
    lesson_title    TEXT,              -- urdu unwan
    lesson_title_en TEXT,              -- english title
    lesson_type     TEXT,              -- huroof, harakat, madd, sukoon, tashdeed, leen, tajweed, joray, khaas
    hidayat         TEXT,              -- bachay ke liye urdu hidayat/tashreeh
    hidayat_en      TEXT,              -- english guidance
    takhti_letters  TEXT               -- | se alag kiye hue arabic huroof, jaise "ا|ب|ت|ث"
);

-- ============================================================
-- Test ke liye thora sa shuruaati data (sample data)
-- ============================================================
INSERT INTO parents (name, email)
VALUES ('Test Parent', 'parent@example.com')
ON CONFLICT (email) DO NOTHING;
