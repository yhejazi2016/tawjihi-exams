-- A teacher names the sections they teach ("علمي أ"), picks some of them for
-- an exam, and the student says which one is theirs. Names only, as JSON
-- arrays: removing a section from the teacher's list changes no earlier exam.
ALTER TABLE reviewers ADD COLUMN sections TEXT NOT NULL DEFAULT '[]';
ALTER TABLE shared_exams ADD COLUMN sections TEXT NOT NULL DEFAULT '[]';
ALTER TABLE exam_results ADD COLUMN section TEXT NOT NULL DEFAULT '';  -- empty when the student did not find theirs
