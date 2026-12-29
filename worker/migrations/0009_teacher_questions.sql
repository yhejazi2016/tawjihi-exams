-- Questions teachers write for their own subject. Nothing here reaches
-- students: the admin publishes a question by adding it to an exam file in
-- the repository, and the row then remembers where it went.
CREATE TABLE teacher_questions (
    id           INTEGER PRIMARY KEY,
    reviewer     INTEGER NOT NULL,
    subject      TEXT NOT NULL,                 -- subject id from data/index.json
    unit         TEXT NOT NULL DEFAULT '',
    type         TEXT NOT NULL,                 -- mcq | written
    text         TEXT NOT NULL,
    options      TEXT NOT NULL DEFAULT '[]',    -- JSON array, empty for written
    answer       INTEGER NOT NULL DEFAULT 1,    -- index of the right option; 1 for written
    model_answer TEXT NOT NULL DEFAULT '',
    explanation  TEXT NOT NULL DEFAULT '',
    image        TEXT,                          -- base64, deleted once published
    status       TEXT NOT NULL DEFAULT 'open',  -- open | published | returned
    note         TEXT NOT NULL DEFAULT '',      -- why the admin returned it
    exam         TEXT,                          -- where it was published
    question     INTEGER,
    created      TEXT NOT NULL                  -- ISO time, UTC, of the latest submission
);
CREATE INDEX teacher_questions_reviewer ON teacher_questions(reviewer);
CREATE INDEX teacher_questions_status ON teacher_questions(status, created);
CREATE INDEX teacher_questions_exam ON teacher_questions(exam);
