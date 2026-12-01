PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS categories (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL UNIQUE COLLATE NOCASE,
  slug TEXT NOT NULL UNIQUE,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS games (
  id TEXT PRIMARY KEY,
  slug TEXT NOT NULL UNIQUE COLLATE NOCASE,
  title TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  thumbnail_url TEXT,
  game_url TEXT,
  iframe_url TEXT,
  category_id INTEGER REFERENCES categories(id) ON UPDATE CASCADE ON DELETE SET NULL,
  developer TEXT,
  release_date TEXT,
  popularity_score REAL NOT NULL DEFAULT 0 CHECK (popularity_score >= 0),
  play_count INTEGER NOT NULL DEFAULT 0 CHECK (play_count >= 0),
  rating REAL CHECK (rating IS NULL OR (rating >= 0 AND rating <= 5)),
  featured INTEGER NOT NULL DEFAULT 0 CHECK (featured IN (0, 1)),
  verified INTEGER NOT NULL DEFAULT 0 CHECK (verified IN (0, 1)),
  mobile_compatible INTEGER NOT NULL DEFAULT 0 CHECK (mobile_compatible IN (0, 1)),
  multiplayer INTEGER NOT NULL DEFAULT 0 CHECK (multiplayer IN (0, 1)),
  source_provider TEXT,
  embed_permissions_json TEXT NOT NULL DEFAULT '{}',
  embed_status TEXT NOT NULL DEFAULT 'not_configured'
    CHECK (embed_status IN ('not_configured', 'allowed', 'blocked', 'unknown', 'pending_review')),
  availability_status TEXT NOT NULL DEFAULT 'catalog_only'
    CHECK (availability_status IN ('available', 'unavailable', 'catalog_only', 'maintenance', 'pending_review')),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS tags (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL UNIQUE COLLATE NOCASE,
  slug TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS game_tags (
  game_id TEXT NOT NULL REFERENCES games(id) ON DELETE CASCADE,
  tag_id INTEGER NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
  PRIMARY KEY (game_id, tag_id)
);

CREATE TABLE IF NOT EXISTS controls (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL UNIQUE COLLATE NOCASE,
  slug TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS game_controls (
  game_id TEXT NOT NULL REFERENCES games(id) ON DELETE CASCADE,
  control_id INTEGER NOT NULL REFERENCES controls(id) ON DELETE CASCADE,
  PRIMARY KEY (game_id, control_id)
);

CREATE INDEX IF NOT EXISTS idx_games_category ON games(category_id);
CREATE INDEX IF NOT EXISTS idx_games_featured ON games(featured, popularity_score DESC);
CREATE INDEX IF NOT EXISTS idx_games_popularity ON games(popularity_score DESC, play_count DESC);
CREATE INDEX IF NOT EXISTS idx_games_release_date ON games(release_date DESC);
CREATE INDEX IF NOT EXISTS idx_games_rating ON games(rating DESC);
CREATE INDEX IF NOT EXISTS idx_games_verified ON games(verified, availability_status);
CREATE INDEX IF NOT EXISTS idx_games_multiplayer ON games(multiplayer);
CREATE INDEX IF NOT EXISTS idx_game_tags_tag ON game_tags(tag_id, game_id);
CREATE INDEX IF NOT EXISTS idx_game_controls_control ON game_controls(control_id, game_id);

CREATE TABLE IF NOT EXISTS game_categories (
  game_id TEXT NOT NULL REFERENCES games(id) ON DELETE CASCADE,
  category_id INTEGER NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
  PRIMARY KEY (game_id, category_id)
);
CREATE INDEX IF NOT EXISTS idx_game_categories_category ON game_categories(category_id, game_id);

CREATE VIRTUAL TABLE IF NOT EXISTS games_search USING fts5(
  game_id UNINDEXED, title, slug, developer, categories, tags
);
CREATE VIRTUAL TABLE IF NOT EXISTS games_search_trigram USING fts5(
  game_id UNINDEXED, title, developer, categories, tags, tokenize='trigram'
);
