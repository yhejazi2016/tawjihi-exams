-- Mistakes students report in exam questions. One row per device and
-- question: reporting the same question again replaces the earlier report.
CREATE TABLE reports (
    id       INTEGER PRIMARY KEY,
    device   TEXT NOT NULL,
    exam     TEXT NOT NULL,             -- exam id from data/index.json
    question INTEGER NOT NULL,          -- question id inside the exam file
    kind     TEXT NOT NULL,             -- see KINDS in src/reports.ts
    note     TEXT NOT NULL DEFAULT '',
    status   TEXT NOT NULL DEFAULT 'open',  -- open | fixed | dismissed
    created  TEXT NOT NULL,             -- ISO time, UTC
    UNIQUE (device, exam, question)
);
CREATE INDEX reports_status ON reports(status, created);
CREATE INDEX reports_created ON reports(created);
