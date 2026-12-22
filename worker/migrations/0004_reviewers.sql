-- Teachers who review the questions of their subject. Each signs in to the
-- app with a private code; only its SHA-256 is kept here.
CREATE TABLE reviewers (
    id         INTEGER PRIMARY KEY,
    name       TEXT NOT NULL,
    school     TEXT NOT NULL DEFAULT '',
    subjects   TEXT NOT NULL,              -- comma-separated ids from data/index.json
    code_hash  TEXT NOT NULL UNIQUE,
    active     INTEGER NOT NULL DEFAULT 1, -- 0: the code no longer opens the reviewer's page
    consent_at TEXT,                       -- when the teacher agreed to show their name; NULL: never shown
    reviewed   INTEGER NOT NULL DEFAULT 0, -- number of rows in reviews
    created    TEXT NOT NULL
);

-- One row per teacher and question: reviewing again replaces the earlier one.
CREATE TABLE reviews (
    reviewer INTEGER NOT NULL,
    exam     TEXT NOT NULL,
    question INTEGER NOT NULL,
    version  TEXT NOT NULL,                 -- fingerprint of the question as the teacher saw it
    verdict  TEXT NOT NULL,                 -- ok | change
    note     TEXT NOT NULL DEFAULT '',
    status   TEXT NOT NULL DEFAULT 'open',  -- for verdict "change": open | fixed | dismissed
    created  TEXT NOT NULL,                 -- ISO time, UTC
    PRIMARY KEY (reviewer, exam, question)
);
CREATE INDEX reviews_exam ON reviews(exam, question);
CREATE INDEX reviews_requests ON reviews(verdict, status, created);
