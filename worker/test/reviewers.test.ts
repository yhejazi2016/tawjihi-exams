import assert from 'node:assert/strict';
import { test } from 'node:test';

import { connection, coversExam, hashCode, isSignInCode, MAX_REVIEW_NOTE, newCode, parseRequest, parseReview, parseReviewer } from '../src/reviewers.ts';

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

test('only a real sign-in code alone marks a report as empty', async () => {
  const code = newCode();
  const known = await hashCode(code);
  let lookups = 0;
  const DB = {
    prepare: () => ({
      bind: (hash: string) => ({
        first: async () => {
          lookups++;
          return hash === known ? { 1: 1 } : null;
        },
      }),
    }),
  } as unknown as D1Database;
  assert.equal(await isSignInCode(` ${code} `, { DB }), true);
  assert.equal(await isSignInCode(newCode(), { DB }), false);
  assert.equal(lookups, 2);
  for (const note of [undefined, null, 5, '', 'الإجابة ب', `${code} الإجابة ب`, 'x'.repeat(500)]) {
    assert.equal(await isSignInCode(note, { DB }), false);
  }
  assert.equal(lookups, 2, 'ordinary notes never reach the database');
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
  assert.deepEqual(parseReviewer(r), { name: 'أحمد محمد', school: 'مدرسة', subjects: 'math,mathlit', phone: '', active: 1 });
  assert.equal(parseReviewer({ ...r, active: false }).active, 0);
  for (const bad of [null, { ...r, name: ' ' }, { ...r, subjects: [] }, { ...r, subjects: ["a'b"] }]) {
    assert.throws(() => parseReviewer(bad), { status: 400 });
  }
});

test('a request to join needs a WhatsApp number', () => {
  const r = { device: 'abcdefgh1234', name: 'أحمد محمد', subjects: ['math'], phone: '970599123456' };
  assert.equal(parseRequest(r).phone, '970599123456');
  for (const bad of [null, { ...r, device: 'x' }, { ...r, phone: undefined }, { ...r, phone: '0599123456' }, { ...r, phone: '970"><b>' }]) {
    assert.throws(() => parseRequest(bad), { status: 400 });
  }
});

test('addresses of one connection count together', () => {
  assert.equal(connection('1.2.3.4'), '1.2.3.4');
  assert.equal(connection('2001:DB8:0:1:aaaa::1'), connection('2001:db8:0000:1:b:c:d:e'));
  assert.notEqual(connection('2001:db8:0:1::1'), connection('2001:db8:0:2::1'));
});
