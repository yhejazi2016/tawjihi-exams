-- Questions read by the AI from a teacher's file (src/extract.ts). The file and
-- the questions themselves are not stored: the teacher checks them on their own
-- device and sends each one like any other question.
-- Money is in millionths of a US dollar.
CREATE TABLE extract_spend (
    month TEXT PRIMARY KEY,                     -- 2026-12, UTC
    micro INTEGER NOT NULL
);
CREATE TABLE extract_turns (
    day      TEXT NOT NULL,                     -- 2026-12-30, UTC
    reviewer INTEGER NOT NULL,
    n        INTEGER NOT NULL,
    PRIMARY KEY (day, reviewer)
);
-- What each file cost, without saying whose it was.
CREATE TABLE extracts (
    id            INTEGER PRIMARY KEY,
    created       TEXT NOT NULL,                -- ISO time, UTC
    kind          TEXT NOT NULL,                -- pdf | images
    input_tokens  INTEGER NOT NULL,
    output_tokens INTEGER NOT NULL,
    micro         INTEGER NOT NULL,
    questions     INTEGER NOT NULL              -- 0 when nothing came out of it
);
CREATE INDEX extracts_created ON extracts(created);
