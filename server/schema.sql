PRAGMA journal_mode=WAL;

CREATE TABLE IF NOT EXISTS reports (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  device_hash TEXT NOT NULL,
  type TEXT NOT NULL CHECK(type IN ('phone','url','text')),
  value_hash TEXT NOT NULL,
  text_hash TEXT,
  comment TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  UNIQUE(type, value_hash)
);

CREATE TABLE IF NOT EXISTS report_counts (
  type TEXT NOT NULL,
  value_hash TEXT NOT NULL,
  count INTEGER NOT NULL DEFAULT 1,
  PRIMARY KEY(type, value_hash)
);

CREATE TABLE IF NOT EXISTS phone_reports (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  device_hash TEXT NOT NULL,
  phone_hash TEXT NOT NULL,
  category TEXT NOT NULL,
  comment_hash TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  UNIQUE(device_hash, phone_hash, category)
);

CREATE TABLE IF NOT EXISTS phone_disputes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  device_hash TEXT NOT NULL,
  phone_hash TEXT NOT NULL,
  reason_hash TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  UNIQUE(device_hash, phone_hash)
);
