-- The teacher can have an exam answered by shading circles on an answer sheet.
ALTER TABLE shared_exams ADD COLUMN bubble INTEGER NOT NULL DEFAULT 0;
