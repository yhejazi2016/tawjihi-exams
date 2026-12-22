-- Teachers asking from the app to become reviewers. A request is deleted
-- once the admin accepts it (it becomes a reviewers row) or rejects it.
CREATE TABLE reviewer_requests (
    id       INTEGER PRIMARY KEY,
    device   TEXT NOT NULL UNIQUE,      -- sending again replaces the earlier request
    ip_hash  TEXT NOT NULL,             -- only to limit how many come from one connection
    name     TEXT NOT NULL,
    school   TEXT NOT NULL DEFAULT '',
    subjects TEXT NOT NULL,
    phone    TEXT NOT NULL,             -- WhatsApp number in international form, digits only
    created  TEXT NOT NULL
);

-- Never sent to students; lets the admin send the code on WhatsApp.
ALTER TABLE reviewers ADD COLUMN phone TEXT NOT NULL DEFAULT '';
