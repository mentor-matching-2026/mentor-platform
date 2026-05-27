-- MentorMatch Database Schema
-- Designed for PostgreSQL (MVP-compatible with SQLite option)

-- ========== ENUMS (PostgreSQL style, commented for SQLite) ==========
-- CREATE TYPE user_role AS ENUM ('student', 'mentor', 'admin');
-- CREATE TYPE contract_status AS ENUM ('pending', 'active', 'completed', 'cancelled', 'disputed');
-- CREATE TYPE meeting_status AS ENUM ('scheduled', 'confirmed', 'missed', 'completed');
-- CREATE TYPE deposit_status AS ENUM ('frozen', 'held', 'returned', 'forfeited');

-- ========== USERS ==========
CREATE TABLE IF NOT EXISTS users (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    email           TEXT UNIQUE NOT NULL,
    password_hash   TEXT NOT NULL,
    role            TEXT NOT NULL CHECK(role IN ('student', 'mentor', 'admin')) DEFAULT 'student',
    full_name       TEXT NOT NULL,
    avatar_url      TEXT,
    is_verified     INTEGER DEFAULT 0,
    seriousness_rating REAL DEFAULT 50.0,
    created_at      TEXT DEFAULT (datetime('now')),
    updated_at      TEXT DEFAULT (datetime('now'))
);

-- ========== STUDENT PROFILES ==========
CREATE TABLE IF NOT EXISTS student_profiles (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id         INTEGER UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    university      TEXT,
    major           TEXT,
    year_of_study   INTEGER,
    bio             TEXT,
    goals           TEXT, -- JSON array: ['career_switch', 'skill_up', 'project_help']
    interests       TEXT, -- JSON array: ['web_dev', 'ml', 'design']
    experience_level TEXT CHECK(experience_level IN ('beginner', 'intermediate', 'advanced')),
    created_at      TEXT DEFAULT (datetime('now')),
    updated_at      TEXT DEFAULT (datetime('now'))
);

-- ========== MENTOR PROFILES ==========
CREATE TABLE IF NOT EXISTS mentor_profiles (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id         INTEGER UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    company         TEXT,
    position        TEXT,
    experience_years INTEGER,
    bio             TEXT,
    specializations TEXT, -- JSON array: ['web_dev', 'ml', 'product_mgmt']
    formats         TEXT, -- JSON array: ['online', 'offline', 'hybrid']
    time_pledge     INTEGER DEFAULT 4, -- hours per month
    price_per_hour  REAL DEFAULT 0,
    is_available    INTEGER DEFAULT 1,
    completed_contracts INTEGER DEFAULT 0,
    rating          REAL DEFAULT 0.0,
    created_at      TEXT DEFAULT (datetime('now')),
    updated_at      TEXT DEFAULT (datetime('now'))
);

-- ========== MENTOR AVAILABILITY ==========
CREATE TABLE IF NOT EXISTS mentor_availability (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    mentor_id       INTEGER NOT NULL REFERENCES mentor_profiles(id) ON DELETE CASCADE,
    day_of_week     INTEGER NOT NULL CHECK(day_of_week BETWEEN 0 AND 6),
    start_time      TEXT NOT NULL, -- HH:MM
    end_time        TEXT NOT NULL, -- HH:MM
    is_active       INTEGER DEFAULT 1
);

-- ========== INTENT DEPOSITS ==========
CREATE TABLE IF NOT EXISTS deposits (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id      INTEGER NOT NULL REFERENCES users(id),
    mentor_id       INTEGER NOT NULL REFERENCES users(id),
    amount          REAL NOT NULL DEFAULT 500.0,
    status          TEXT NOT NULL CHECK(status IN ('frozen', 'held', 'returned', 'forfeited')) DEFAULT 'frozen',
    payment_id      TEXT, -- external payment system transaction ID
    created_at      TEXT DEFAULT (datetime('now')),
    updated_at      TEXT DEFAULT (datetime('now'))
);

-- ========== CONTRACTS ==========
CREATE TABLE IF NOT EXISTS contracts (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    deposit_id      INTEGER NOT NULL REFERENCES deposits(id),
    student_id      INTEGER NOT NULL REFERENCES users(id),
    mentor_id       INTEGER NOT NULL REFERENCES users(id),
    status          TEXT NOT NULL CHECK(status IN ('pending', 'active', 'completed', 'cancelled', 'disputed')) DEFAULT 'pending',
    max_meetings    INTEGER DEFAULT 2,
    completed_meetings INTEGER DEFAULT 0,
    expires_at      TEXT, -- created_at + 21 days
    created_at      TEXT DEFAULT (datetime('now')),
    updated_at      TEXT DEFAULT (datetime('now'))
);

-- ========== MEETINGS ==========
CREATE TABLE IF NOT EXISTS meetings (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    contract_id     INTEGER NOT NULL REFERENCES contracts(id),
    student_id      INTEGER NOT NULL REFERENCES users(id),
    mentor_id       INTEGER NOT NULL REFERENCES users(id),
    status          TEXT NOT NULL CHECK(status IN ('scheduled', 'confirmed', 'missed', 'completed')) DEFAULT 'scheduled',
    scheduled_at    TEXT NOT NULL,
    duration_minutes INTEGER DEFAULT 60,
    format          TEXT CHECK(format IN ('online', 'offline')),
    link_or_address TEXT,
    student_confirmed INTEGER DEFAULT 0,
    mentor_confirmed  INTEGER DEFAULT 0,
    notes           TEXT,
    created_at      TEXT DEFAULT (datetime('now')),
    updated_at      TEXT DEFAULT (datetime('now'))
);

-- ========== REVIEWS ==========
CREATE TABLE IF NOT EXISTS reviews (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    contract_id     INTEGER NOT NULL REFERENCES contracts(id),
    from_user_id    INTEGER NOT NULL REFERENCES users(id),
    to_user_id      INTEGER NOT NULL REFERENCES users(id),
    rating          INTEGER CHECK(rating BETWEEN 1 AND 5),
    comment         TEXT,
    created_at      TEXT DEFAULT (datetime('now')),
    UNIQUE(contract_id, from_user_id, to_user_id)
);

-- ========== MESSAGES ==========
CREATE TABLE IF NOT EXISTS messages (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    contract_id     INTEGER REFERENCES contracts(id),
    sender_id       INTEGER NOT NULL REFERENCES users(id),
    receiver_id     INTEGER NOT NULL REFERENCES users(id),
    content         TEXT NOT NULL,
    is_read         INTEGER DEFAULT 0,
    created_at      TEXT DEFAULT (datetime('now'))
);

-- ========== MATCH SCORES (AI CACHE) ==========
CREATE TABLE IF NOT EXISTS match_scores (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id      INTEGER NOT NULL REFERENCES users(id),
    mentor_id       INTEGER NOT NULL REFERENCES users(id),
    score           REAL NOT NULL CHECK(score BETWEEN 0 AND 100),
    features        TEXT, -- JSON breakdown of feature scores
    calculated_at   TEXT DEFAULT (datetime('now')),
    UNIQUE(student_id, mentor_id)
);

-- ========== NOTIFICATIONS ==========
CREATE TABLE IF NOT EXISTS notifications (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id         INTEGER NOT NULL REFERENCES users(id),
    type            TEXT NOT NULL,
    title           TEXT NOT NULL,
    body            TEXT,
    is_read         INTEGER DEFAULT 0,
    link            TEXT,
    created_at      TEXT DEFAULT (datetime('now'))
);

-- ========== INDEXES ==========
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);
CREATE INDEX IF NOT EXISTS idx_mentor_profiles_available ON mentor_profiles(is_available);
CREATE INDEX IF NOT EXISTS idx_contracts_student ON contracts(student_id);
CREATE INDEX IF NOT EXISTS idx_contracts_mentor ON contracts(mentor_id);
CREATE INDEX IF NOT EXISTS idx_meetings_contract ON meetings(contract_id);
CREATE INDEX IF NOT EXISTS idx_meetings_scheduled ON meetings(scheduled_at);
CREATE INDEX IF NOT EXISTS idx_messages_receiver ON messages(receiver_id, is_read);
CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id, is_read);
CREATE INDEX IF NOT EXISTS idx_match_scores_student ON match_scores(student_id);
CREATE INDEX IF NOT EXISTS idx_match_scores_mentor ON match_scores(mentor_id);
CREATE INDEX IF NOT EXISTS idx_deposits_status ON deposits(status);
