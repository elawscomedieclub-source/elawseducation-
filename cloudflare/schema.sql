CREATE TABLE IF NOT EXISTS usage_daily (
  day_key TEXT PRIMARY KEY,
  logins INTEGER NOT NULL DEFAULT 0,
  sessions INTEGER NOT NULL DEFAULT 0,
  unique_users INTEGER NOT NULL DEFAULT 0,
  total_seconds INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE IF NOT EXISTS daily_users (
  day_key TEXT NOT NULL,
  uid TEXT NOT NULL,
  PRIMARY KEY(day_key, uid)
);
CREATE TABLE IF NOT EXISTS sessions (
  id TEXT PRIMARY KEY,
  uid TEXT NOT NULL,
  day_key TEXT NOT NULL,
  started_ms INTEGER NOT NULL,
  last_ms INTEGER NOT NULL,
  seconds INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_sessions_uid ON sessions(uid);

-- Intelligence pédagogique collective : aucun UID ou nom d'élève n'est stocké.
-- Le pseudonyme HMAC est limité à une journée et supprimable après 30 jours.
CREATE TABLE IF NOT EXISTS learning_skill_daily (
  day_key TEXT NOT NULL,
  level_id TEXT NOT NULL,
  subject_id TEXT NOT NULL,
  chapter_id TEXT NOT NULL,
  skill_id TEXT NOT NULL,
  attempts INTEGER NOT NULL DEFAULT 0,
  correct INTEGER NOT NULL DEFAULT 0,
  wrong INTEGER NOT NULL DEFAULT 0,
  contributor_count INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY(day_key, level_id, subject_id, chapter_id, skill_id)
);
CREATE TABLE IF NOT EXISTS learning_skill_contributors_daily (
  day_key TEXT NOT NULL,
  level_id TEXT NOT NULL,
  subject_id TEXT NOT NULL,
  chapter_id TEXT NOT NULL,
  skill_id TEXT NOT NULL,
  contributor_hash TEXT NOT NULL,
  PRIMARY KEY(day_key, level_id, subject_id, chapter_id, skill_id, contributor_hash)
);
CREATE TABLE IF NOT EXISTS learning_rate_daily (
  day_key TEXT NOT NULL,
  contributor_hash TEXT NOT NULL,
  event_count INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY(day_key, contributor_hash)
);
CREATE INDEX IF NOT EXISTS idx_learning_skill_day_level
  ON learning_skill_daily(day_key, level_id, subject_id);

-- Contributions de cours : propositions volontairement partagées et validées.
CREATE TABLE IF NOT EXISTS shared_course_candidates (
 id TEXT PRIMARY KEY, contributor_hash TEXT NOT NULL, level TEXT NOT NULL,
 subject TEXT NOT NULL, chapter TEXT NOT NULL, title TEXT NOT NULL,
 content TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'pending'
 CHECK(status IN ('pending','approved','rejected')),
 created_ms INTEGER NOT NULL, reviewed_ms INTEGER
);
CREATE INDEX IF NOT EXISTS idx_shared_course_candidates_status ON shared_course_candidates(status,created_ms);
CREATE INDEX IF NOT EXISTS idx_shared_course_candidates_contributor ON shared_course_candidates(contributor_hash,created_ms);
CREATE TABLE IF NOT EXISTS shared_course_library (
 id TEXT PRIMARY KEY, level TEXT NOT NULL, subject TEXT NOT NULL,
 chapter TEXT NOT NULL, title TEXT NOT NULL, content TEXT NOT NULL,
 source_count INTEGER NOT NULL DEFAULT 1, validated_ms INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_shared_course_library_level_subject ON shared_course_library(level,subject,validated_ms);
