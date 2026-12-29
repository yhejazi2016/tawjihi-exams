-- A teacher can also correct a question that is already in the app. The row
-- then holds the whole corrected question and says which one it replaces.
ALTER TABLE teacher_questions ADD COLUMN edit_exam TEXT;      -- NULL for a new question
ALTER TABLE teacher_questions ADD COLUMN edit_question INTEGER;
ALTER TABLE teacher_questions ADD COLUMN edit_version TEXT;   -- fingerprint of what the teacher corrected
ALTER TABLE teacher_questions ADD COLUMN image_removed INTEGER NOT NULL DEFAULT 0;
