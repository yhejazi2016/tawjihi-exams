import assert from 'node:assert/strict';
import { test } from 'node:test';

import { coversExam, hashCode, MAX_REVIEW_NOTE, newCode, parseReview, parseReviewer } from '../src/reviewers.ts';

const good = { exam: 'physics-2025-s1', question: 3, version: '0123456789abcdef', verdict: 'change', note: ' الإجابة ب ' };

test('codes are random and typed forgivingly', async () => {
  const code = newCode();
  assert.match(code, /^[2-9A-HJ-NP-Z]{5}-[2-9A-HJ-NP-Z]{5}$/);
  assert.notEqual(code, newCode());
  const hash = await hashCode(code);
  assert.match(hash!, /^[0-9a-f]{64}$/);
  assert.equal(await hashCode(` ${code.toLowerCase().replace('-', ' ')} `), hash);
  for (const bad of ['', 'ABCDE', 'ABCDE-FGHJ0', 'ABCDE-FGHJKL']) assert.equal(await hashCode(bad), null);
});

test('a teacher covers only their own subjects', () => {
  assert.equal(coversExam('math,physics', 'physics-2025-s1'), true);
  assert.equal(coversExam('math', 'mathlit-2025-s1'), false);
  assert.equal(coversExam('mathlit', 'math-2025-s1'), false);
});

test('a change needs a note, an approval does not', () => {
  assert.equal(parseReview(good).note, 'الإجابة ب');
  assert.equal(parseReview({ ...good, note: 'x'.repeat(5000) }).note.length, MAX_REVIEW_NOTE);
  assert.equal(parseReview({ ...good, verdict: 'ok', note: undefined }).note, '');
  for (const bad of [
    { ...good, note: ' ' },
    { ...good, verdict: 'maybe' },
    { ...good, version: 'x' },
    { ...good, question: 0 },
    { ...good, exam: '../etc' },
    null,
  ]) {
    assert.throws(() => parseReview(bad), { status: 400 });
  }
});

test('a teacher needs a name and a subject', () => {
  const r = { name: '  أحمد   محمد ', school: 'مدرسة', subjects: ['math', 'mathlit', 'math'] };
  assert.deepEqual(parseReviewer(r), { name: 'أحمد محمد', school: 'مدرسة', subjects: 'math,mathlit', active: 1 });
  assert.equal(parseReviewer({ ...r, active: false }).active, 0);
  for (const bad of [null, { ...r, name: ' ' }, { ...r, subjects: [] }, { ...r, subjects: ["a'b"] }]) {
    assert.throws(() => parseReviewer(bad), { status: 400 });
  }
});
