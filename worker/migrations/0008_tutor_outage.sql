-- The outage of the AI tutor that is going on now, if any: one row at most,
-- deleted by the first reply that works (see src/outage.ts).
CREATE TABLE tutor_outage (
    id      INTEGER PRIMARY KEY CHECK (id = 1),
    cause   TEXT NOT NULL,              -- billing | key | model | temporary
    since   TEXT NOT NULL,              -- ISO times, UTC
    last    TEXT NOT NULL,              -- the latest failed request
    n       INTEGER NOT NULL,           -- failed requests
    alerted TEXT,                       -- the latest alert to the admin
    alerts  INTEGER NOT NULL DEFAULT 0  -- alerts sent
);
