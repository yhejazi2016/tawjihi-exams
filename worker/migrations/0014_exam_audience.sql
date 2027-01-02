-- A teacher can offer an exam to every student of some streams instead of
-- only those who get its code. It then waits until the admin publishes it.
ALTER TABLE shared_exams ADD COLUMN audience TEXT NOT NULL DEFAULT 'class';    -- class | all
ALTER TABLE shared_exams ADD COLUMN branches TEXT NOT NULL DEFAULT '';         -- 'all' only: stream ids, separated by commas
ALTER TABLE shared_exams ADD COLUMN region TEXT NOT NULL DEFAULT '';           -- 'all' only: gaza | westbank, or empty for both
ALTER TABLE shared_exams ADD COLUMN status TEXT NOT NULL DEFAULT 'published';  -- 'all' starts open | published | returned
ALTER TABLE shared_exams ADD COLUMN note TEXT NOT NULL DEFAULT '';             -- why the admin returned it
CREATE INDEX shared_exams_audience ON shared_exams(audience, status, subject);
