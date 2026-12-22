-- How many students got each question right or wrong the first time they
-- answered it. Only totals: nothing here says who answered.
CREATE TABLE answer_stats (
    exam     TEXT NOT NULL,             -- exam id from data/index.json
    question INTEGER NOT NULL,          -- question id inside the exam file
    correct  INTEGER NOT NULL DEFAULT 0,
    wrong    INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (exam, question)
) WITHOUT ROWID;

-- Answers received per day, to keep within the free plan's daily writes.
CREATE TABLE answer_days (
    day     TEXT PRIMARY KEY,
    answers INTEGER NOT NULL
) WITHOUT ROWID;
