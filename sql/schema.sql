-- FA Request Tracker schema (SQLite)
-- All data in this project is FAKE. Never put real company data here.

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS analysts (
  analyst_id   INTEGER PRIMARY KEY AUTOINCREMENT,
  name         TEXT    NOT NULL,
  skill_level  INTEGER NOT NULL CHECK (skill_level BETWEEN 1 AND 5),
  shift        TEXT    NOT NULL CHECK (shift IN ('Day', 'Night'))
);

CREATE TABLE IF NOT EXISTS requests (
  request_id    INTEGER PRIMARY KEY AUTOINCREMENT,
  request_no    TEXT    NOT NULL UNIQUE,          -- e.g. FA-2026-0001
  requester     TEXT    NOT NULL,
  department    TEXT    NOT NULL,
  failure_mode  TEXT    NOT NULL,                 -- e.g. Leakage, Open, Short
  priority      TEXT    NOT NULL CHECK (priority IN ('Low', 'Normal', 'High', 'Urgent')),
  status        TEXT    NOT NULL DEFAULT 'Open'
                CHECK (status IN ('Open', 'In Progress', 'On Hold', 'Completed', 'Cancelled')),
  analyst_id    INTEGER REFERENCES analysts(analyst_id),
  created_at    TEXT    NOT NULL,                 -- ISO date 'YYYY-MM-DD'
  completed_at  TEXT                              -- NULL until completed
);

CREATE TABLE IF NOT EXISTS samples (
  sample_id     INTEGER PRIMARY KEY AUTOINCREMENT,
  request_id    INTEGER NOT NULL REFERENCES requests(request_id) ON DELETE CASCADE,
  lot_id        TEXT    NOT NULL,
  wafer_no      INTEGER,
  technique     TEXT    NOT NULL                  -- e.g. SEM, FIB, Optical
);

CREATE INDEX IF NOT EXISTS idx_requests_status  ON requests(status);
CREATE INDEX IF NOT EXISTS idx_requests_analyst ON requests(analyst_id);
