-- Single values the admin sets from the panel, such as the Telegram chat
-- that receives the alerts (see src/telegram.ts).
CREATE TABLE settings (
    key   TEXT PRIMARY KEY,
    value TEXT NOT NULL
);

-- How many alerts of each kind were sent per day, to keep a flood of reports
-- from flooding the admin's phone.
CREATE TABLE alerts_daily (
    day  TEXT NOT NULL,             -- YYYY-MM-DD, UTC
    kind TEXT NOT NULL,             -- report | join | review
    n    INTEGER NOT NULL,
    PRIMARY KEY (day, kind)
);
