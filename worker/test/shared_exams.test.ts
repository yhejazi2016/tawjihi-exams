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
    { ...exam, audience: 'everyone' },
    { ...exam, audience: 'all' },
    { ...exam, audience: 'all', branches: [] },
    { ...exam, audience: 'all', branches: ['a,b'] },
    { ...exam, audience: 'all', branches: ['science'], region: 'jordan' },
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

test('an exam for all students waits for the admin, and only then is listed', async (t) => {
  const { call, alerts } = setup(t);
  const admin = 't'.repeat(30);
  const { id, code: teacher } = await call(admin, 'POST', '/admin/reviewers', { name: 'أحمد', subjects: ['math'] });
  const listed = async (subject = 'math') => (await call('', 'GET', `/exams/public?subject=${subject}`)).exams;
  const mine = async () => (await call(teacher, 'GET', '/reviewer/exams')).exams;
  const waiting = async () => (await call(admin, 'GET', '/admin/reviewers/requests')).exams;

  const forClass = (await call(teacher, 'POST', '/reviewer/exams', exam)).exam;
  assert.deepEqual([forClass.audience, forClass.status], ['class', 'published']);
  assert.deepEqual([alerts.length, await waiting()], [0, 0]);

  const offer = { ...exam, audience: 'all', branches: ['science', 'technology'], region: 'gaza' };
  const { code, status } = (await call(teacher, 'POST', '/reviewer/exams', offer)).exam;
  assert.equal(status, 'open');
  assert.deepEqual(alerts, [{ type: 'exam', name: 'أحمد', subject: 'math', title: 'اختبار الشهر الأول', count: 3 }]);
  assert.deepEqual([await waiting(), await listed()], [1, []]);
  await assert.rejects(call('', 'GET', `/exams/shared?code=${code}`), { status: 404 });

  await assert.rejects(call(admin, 'POST', '/admin/exams/publish', { codes: [] }), { status: 400 });
  // A class exam is never published by its code.
  assert.equal((await call(admin, 'POST', '/admin/exams/publish', { codes: [code, forClass.code] })).published, 1);
  const [got, ...others] = await listed();
  assert.equal(others.length, 0);
  assert.deepEqual([got.code, got.branches, got.region, got.questions], [code, ['science', 'technology'], 'gaza', exam.questions]);
  assert.ok(!JSON.stringify(got).includes('أحمد'));
  assert.deepEqual([await waiting(), await listed('physics')], [0, []]);
  await assert.rejects(call('', 'GET', '/exams/public'), { status: 400 });
  // Publishing does not make it open by code.
  await assert.rejects(call('', 'GET', `/exams/shared?code=${code}`), { status: 404 });

  const active = (on: boolean) => call(admin, 'POST', '/admin/reviewers', { id, name: 'أحمد', subjects: ['math'], active: on });
  await active(false);
  assert.deepEqual(await listed(), []);
  await active(true);

  await assert.rejects(call(admin, 'POST', '/admin/exams/return', { code, note: ' ' }), { status: 400 });
  await assert.rejects(call(admin, 'POST', '/admin/exams/return', { code: forClass.code, note: 'لا' }), { status: 404 });
  await call(admin, 'POST', '/admin/exams/return', { code, note: 'الاسم غير واضح' });
  assert.deepEqual(await listed(), []);
  assert.deepEqual((await mine()).find((e: any) => e.code === code).note, 'الاسم غير واضح');

  await call(admin, 'POST', '/admin/exams/publish', { codes: [code] });
  assert.equal((await listed()).length, 1);
  assert.deepEqual((await call(admin, 'GET', '/admin/exams')).exams.map((e: any) => [e.name, e.status]), [['أحمد', 'published']]);
  await call(teacher, 'POST', '/reviewer/exams/delete', { code });
  assert.deepEqual(await listed(), []);
});

test('students are told when an exam is answered on a sheet of circles', async (t) => {
  const { call } = setup(t);
  const { code: me } = await call('t'.repeat(30), 'POST', '/admin/reviewers', { name: 'أحمد', subjects: ['math'] });
  const body = { subject: 'math', title: 'اختبار', duration: 40, questions: ['math-2025-s1#0'] };
  const send = async (more: object) => (await call(me, 'POST', '/reviewer/exams', { ...body, ...more })).exam;
  const opened = async (code: string) => (await call('', 'GET', `/exams/shared?code=${code}`)).exam.bubble;
  assert.equal(await opened((await send({ bubble: true })).code), true);
  assert.equal(await opened((await send({})).code), false); // an older version of the app
  const { code } = await send({ bubble: true, audience: 'all', branches: ['science'] });
  await call('t'.repeat(30), 'POST', '/admin/exams/publish', { codes: [code] });
  assert.equal((await call('', 'GET', '/exams/public?subject=math')).exams[0].bubble, true);
});

test('only the admin reaches the exams waiting for publishing', async (t) => {
  const { call } = setup(t);
  t.mock.method(globalThis, 'fetch', async () => Response.json({ permissions: { push: false } }));
  for (const [method, path] of [['GET', '/admin/exams'], ['POST', '/admin/exams/publish'], ['POST', '/admin/exams/return']]) {
    await assert.rejects(call('x'.repeat(30), method, path, method === 'POST' ? { codes: ['K7M2QX'] } : undefined), (e: any) => e.status === 401 || e.status === 403);
  }
});
