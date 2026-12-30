-- Exams teachers put together for their students. Only references to the
-- questions are kept ("<exam id>#<position>"), in the order every student
-- gets them. Nothing about the students who open an exam is stored.
CREATE TABLE shared_exams (
    code      TEXT PRIMARY KEY,   -- 6 characters, given to the students
    reviewer  INTEGER NOT NULL,
    subject   TEXT NOT NULL,      -- subject id from data/index.json
    title     TEXT NOT NULL,
    duration  INTEGER NOT NULL,   -- minutes
    questions TEXT NOT NULL,      -- JSON array of references
    created   TEXT NOT NULL       -- ISO time, UTC
);
CREATE INDEX shared_exams_reviewer ON shared_exams(reviewer, created);
