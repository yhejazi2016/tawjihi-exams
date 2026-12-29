import assert from 'node:assert/strict';
import { test } from 'node:test';

import { MAX_QUESTIONS, parseSharedExam } from '../src/shared_exams.ts';
import { setup } from './database.ts';

const exam = { subject: 'math', title: ' اختبار  الشهر الأول ', duration: 40, questions: ['math-2025-s1#3', 'math-2024-s2-p1#0', 'math-2025-s1#1'] };

test('an incomplete exam is refused', () => {
  assert.equal(parseSharedExam(exam).title, 'اختبار الشهر الأول');
  for (const bad of [
    null,
    { ...exam, subject: "a'b" },
    { ...exam, title: ' ' },
    { ...exam, title: 'x'.repeat(81) },
    { ...exam, duration: 0 },
    { ...exam, duration: '40' },
    { ...exam, questions: [] },
    { ...exam, questions: Array.from({ length: MAX_QUESTIONS + 1 }, (_, i) => `math-2025-s1#${i}`) },
    { ...exam, questions: ['math-2025-s1#1', 'math-2025-s1#1'] },
    { ...exam, questions: ['mathlit-2025-s1#1'] },
    { ...exam, questions: ['math-2025-s1'] },
  ]) {
    assert.throws(() => parseSharedExam(bad), { status: 400 });
  }
});

test('students get the same questions in the same order until the exam is stopped', async (t) => {
  const { call } = setup(t);
  const admin = 't'.repeat(30);
  const add = (name: string, subjects: string[]) => call(admin, 'POST', '/admin/reviewers', { name, subjects });
  const ahmad = await add('أحمد', ['math']);
  const sara = await add('سارة', ['physics']);
  const open = (code: string) => call('', 'GET', `/exams/shared?code=${code}`);

  await assert.rejects(call('', 'POST', '/reviewer/exams', exam), { status: 401 });
  await assert.rejects(call('', 'GET', '/reviewer/exams'), { status: 401 });
  await assert.rejects(call(sara.code, 'POST', '/reviewer/exams', exam), { status: 403 });
  await assert.rejects(call(ahmad.code, 'POST', '/reviewer/exams', { ...exam, title: ahmad.code }), { status: 400 });
  const { code } = (await call(ahmad.code, 'POST', '/reviewer/exams', exam)).exam;
  assert.match(code, /^[2-9A-HJ-NP-Z]{6}$/);

  const got = (await open(code)).exam;
  assert.deepEqual([got.title, got.duration, got.questions], ['اختبار الشهر الأول', 40, exam.questions]);
  assert.ok(!JSON.stringify(got).includes('أحمد'));
  await assert.rejects(open('AAAAAA'), { status: 404 });
  await assert.rejects(open("'"), { status: 404 });

  // Another teacher neither sees nor deletes it.
  assert.deepEqual((await call(sara.code, 'GET', '/reviewer/exams')).exams, []);
  await call(sara.code, 'POST', '/reviewer/exams/delete', { code });
  assert.equal((await call(ahmad.code, 'GET', '/reviewer/exams')).exams.length, 1);

  const active = (on: boolean) => call(admin, 'POST', '/admin/reviewers', { id: ahmad.id, name: 'أحمد', subjects: ['math'], active: on });
  await active(false);
  await assert.rejects(open(code), { status: 404 });
  await active(true);
  assert.equal((await open(code)).exam.code, code);
  await call(ahmad.code, 'POST', '/reviewer/exams/delete', { code });
  await assert.rejects(open(code), { status: 404 });
});
