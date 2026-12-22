-- Replies of the AI tutor, and concept maps, that students flagged as
-- offensive or wrong. The text is kept because the server stores no chats.
CREATE TABLE ai_reports (
    id       INTEGER PRIMARY KEY,
    device   TEXT NOT NULL,
    kind     TEXT NOT NULL,                 -- see AI_KINDS in src/ai_reports.ts
    question TEXT NOT NULL DEFAULT '',      -- what the student asked
    reply    TEXT NOT NULL,                 -- what the AI answered
    note     TEXT NOT NULL DEFAULT '',
    status   TEXT NOT NULL DEFAULT 'open',  -- open | closed
    created  TEXT NOT NULL                  -- ISO time, UTC
);
CREATE INDEX ai_reports_status ON ai_reports(status, created);
CREATE INDEX ai_reports_created ON ai_reports(created);
