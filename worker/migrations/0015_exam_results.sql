-- A student's first result in a teacher's exam, shown to that teacher only.
-- The student typed the name and was told who sees it. The answers themselves
-- are never sent. The device id keeps one result per student, and lets the
-- student have it deleted; the teacher never gets it.
CREATE TABLE exam_results (
    id              INTEGER PRIMARY KEY,
    exam            TEXT NOT NULL,      -- code from shared_exams
    device          TEXT NOT NULL,
    attempt         INTEGER NOT NULL,   -- recognises the attempt when its marks are updated
    name            TEXT NOT NULL,
    mcq_correct     INTEGER NOT NULL,
    mcq_total       INTEGER NOT NULL,
    written_correct INTEGER NOT NULL,   -- by the student's own marking
    written_total   INTEGER NOT NULL,
    pending         INTEGER NOT NULL,   -- written answers the student has not marked yet
    created         TEXT NOT NULL,      -- ISO time, UTC
    UNIQUE (exam, device)
);
CREATE INDEX exam_results_device ON exam_results(device);
