-- Textbooks, their searchable passages, and daily usage counters.
CREATE TABLE books (
    id       TEXT PRIMARY KEY,          -- e.g. physics-12-1
    subject  TEXT NOT NULL,             -- subject id from data/index.json
    title    TEXT NOT NULL,
    grade    TEXT NOT NULL DEFAULT 'الثاني عشر',
    part     TEXT,
    pdf_url  TEXT,
    pages    INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX books_subject ON books(subject);

CREATE TABLE chunks (
    id       INTEGER PRIMARY KEY,
    book_id  TEXT NOT NULL,
    page     INTEGER NOT NULL,
    unit     TEXT,
    text     TEXT NOT NULL
);
CREATE INDEX chunks_book ON chunks(book_id);

-- Full-text index over normalised Arabic (no diacritics, unified hamza, no "ال").
CREATE VIRTUAL TABLE chunks_fts USING fts5(norm, tokenize = 'unicode61 remove_diacritics 2');

CREATE TABLE usage_daily (
    day        TEXT NOT NULL,
    device     TEXT NOT NULL,
    questions  INTEGER NOT NULL DEFAULT 0,
    in_tokens  INTEGER NOT NULL DEFAULT 0,
    out_tokens INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (day, device)
);
