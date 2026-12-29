import assert from 'node:assert/strict';
import { readdirSync, readFileSync } from 'node:fs';
// @ts-expect-error: the Workers types do not have it.
import { DatabaseSync } from 'node:sqlite';
import { test } from 'node:test';

import { handleReviewers } from '../src/reviewers.ts';
import { imageType, MAX_IMAGE, MAX_TEXT, parseQuestion } from '../src/teacher_questions.ts';
import { alertText } from '../src/telegram.ts';

const mcq = { subject: 'math', unit: ' التكامل  المحدود ', type: 'mcq', text: ' كم؟ ', options: ['1', ' 2 '], answer: 0, explanation: '' };
const written = { subject: 'math', type: 'written', text: 'أثبت', model_answer: ' الحل ' };
const JPEG = Buffer.from([0xff, 0xd8, 0xff, 0xe0, 1, 2, 3, 4]).toString('base64');
const PNG = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0, 0, 0, 0]).toString('base64');
const WEBP = Buffer.from('RIFF1234WEBPVP8 ').toString('base64');

test('a question is stored in the format of the exam files', () => {
  assert.deepEqual(parseQuestion(mcq), {
    subject: 'math', unit: 'التكامل المحدود', type: 'mcq', text: 'كم؟', options: ['1', '2'], answer: 0,
    model_answer: '', explanation: '', image: undefined, edit: null,
  });
  const w = parseQuestion({ ...written, options: ['x'], answer: 0 });
  assert.deepEqual([w.options, w.answer, w.model_answer], [[], 1, 'الحل']);
});

test('an incomplete question is refused', () => {
  for (const bad of [
    null,
    { ...mcq, subject: "a'b" },
    { ...mcq, type: 'other' },
    { ...mcq, text: ' ' },
    { ...mcq, text: 'x'.repeat(MAX_TEXT + 1) },
    { ...mcq, options: ['1'] },
    { ...mcq, options: ['1', ' '] },
    { ...mcq, options: ['1', '1 '] },
    { ...mcq, options: ['1', '2', '3', '4', '5', '6', '7'] },
    { ...mcq, answer: 2 },
    { ...mcq, answer: undefined },
    { ...written, model_answer: '' },
  ]) {
    assert.throws(() => parseQuestion(bad), { status: 400 });
  }
});

test('only pictures are accepted, and leaving them out keeps the earlier one', () => {
  assert.deepEqual([JPEG, PNG, WEBP].map(imageType), ['image/jpeg', 'image/png', 'image/webp']);
  assert.equal(parseQuestion({ ...mcq, image: JPEG }).image, JPEG);
  assert.equal(parseQuestion({ ...mcq, image: null }).image, null);
  for (const image of ['', 'PHN2Zz4=', `${JPEG}"><script>`, 'UklGRg==']) {
    assert.throws(() => parseQuestion({ ...mcq, image }), { status: 400 });
  }
  assert.throws(() => parseQuestion({ ...mcq, image: JPEG + 'A'.repeat(MAX_IMAGE) }), { status: 413 });
});

test('the alert names the teacher and subject and shortens the text', () => {
  const index = { subjects: [{ id: 'math', name: 'الرياضيات', exams: [] }] };
  const text = alertText({ type: 'question', name: 'أحمد', subject: 'math', edit: false, text: 'س'.repeat(400) }, index);
  assert.match(text, /سؤال جديد من المعلم أحمد\nالمبحث: الرياضيات\n\nس{300}…$/);
});

/** The D1 calls these routes make, on a real SQLite with every migration. */
function database() {
  const db = new DatabaseSync(':memory:');
  const dir = new URL('../migrations/', import.meta.url);
  for (const f of readdirSync(dir).sort()) {
    const sql = readFileSync(new URL(f, dir), 'utf8');
    if (!sql.includes('fts5')) db.exec(sql);
  }
  const statement = (sql: string, values: unknown[] = []): any => {
    const args = [Object.fromEntries(values.map((v, i) => [`?${i + 1}`, v]))];
    const first = async (column?: string) => {
      const row: any = db.prepare(sql).get(...args);
      return row ? (column ? row[column] : { ...row }) : null;
    };
    return {
      bind: (...v: unknown[]) => statement(sql, v),
      first,
      all: async () => ({ results: db.prepare(sql).all(...args).map((r: any) => ({ ...r })) }),
      run: async () => ({ meta: { changes: db.prepare(sql).run(...args).changes } }),
    };
  };
  return { prepare: statement, batch: (s: any[]) => Promise.all(s.map((x) => x.run())) };
}

function setup(t: any) {
  const env = { DB: database(), GITHUB_REPO: 'a/b' } as any;
  t.mock.method(globalThis, 'fetch', async () => Response.json({ permissions: { push: true } }));
  const alerts: any[] = [];
  const call = (token: string, method: string, path: string, body?: unknown): Promise<any> => {
    const url = new URL(`https://x.dev${path}`);
    const req = new Request(url, { method, headers: { Authorization: `Bearer ${token}` }, body: body ? JSON.stringify(body) : undefined });
    return handleReviewers(req, url, env, (a) => alerts.push(a));
  };
  return { call, alerts };
}

test('students see nothing of a question until it is published, nor a name without consent', async (t) => {
  const { call, alerts } = setup(t);
  const admin = 't'.repeat(30);
  const student = () => call('', 'GET', '/reviews?exam=math-2026-teachers-1');
  const add = async (name: string, subjects: string[]) => (await call(admin, 'POST', '/admin/reviewers', { name, subjects })).code;
  const ahmad = await add('أحمد', ['math']);
  const sara = await add('سارة', ['physics']);

  const { id } = await call(ahmad, 'POST', '/reviewer/questions', { ...mcq, image: JPEG });
  assert.deepEqual(alerts.map((a) => a.type), ['question']);
  await assert.rejects(call(sara, 'POST', '/reviewer/questions', mcq), { status: 403 });
  await assert.rejects(call(ahmad, 'POST', '/reviewer/questions', { ...mcq, text: ahmad }), { status: 400 });
  // Another teacher can neither change nor delete it.
  await assert.rejects(call(sara, 'POST', '/reviewer/questions', { ...mcq, subject: 'physics', id }), { status: 409 });
  await assert.rejects(call(sara, 'POST', '/reviewer/questions/delete', { id }), { status: 409 });

  assert.equal((await call(admin, 'GET', '/admin/reviewers/requests')).questions, 1);
  assert.deepEqual(await student(), { reviews: [], authors: [] });

  await call(admin, 'POST', '/admin/questions/return', { id, note: 'وضّح' });
  let [mine] = (await call(ahmad, 'GET', '/reviewer/me')).questions;
  assert.deepEqual([mine.status, mine.note, mine.has_image, mine.options], ['returned', 'وضّح', true, ['1', '2']]);
  await call(ahmad, 'POST', '/reviewer/questions', { ...mcq, text: 'كم الناتج؟', id });
  assert.equal(alerts.length, 2);
  const [open] = (await call(admin, 'GET', '/admin/questions?status=open')).questions;
  assert.deepEqual([open.text, open.name, open.note, open.has_image], ['كم الناتج؟', 'أحمد', '', true]);
  assert.equal((await call(admin, 'GET', `/admin/questions/image?id=${id}`)).image, `data:image/jpeg;base64,${JPEG}`);

  await call(admin, 'POST', '/admin/questions/published', { items: [{ id, exam: 'math-2026-teachers-1', question: 1 }] });
  assert.deepEqual((await student()).authors, []);
  await call(ahmad, 'POST', '/reviewer/consent', { consent: true });
  assert.deepEqual((await student()).authors, [{ question: 1, name: 'أحمد' }]);
  // The author's own approval is not shown as a review.
  const review = { exam: 'math-2026-teachers-1', question: 1, version: '0123456789abcdef', verdict: 'ok' };
  await call(ahmad, 'POST', '/reviewer/reviews', review);
  assert.deepEqual((await student()).reviews, []);
  await call(ahmad, 'POST', '/reviewer/consent', { consent: false });
  assert.deepEqual((await student()).authors, []);

  [mine] = (await call(ahmad, 'GET', '/reviewer/me')).questions;
  assert.deepEqual([mine.status, mine.exam, mine.question, mine.has_image], ['published', 'math-2026-teachers-1', 1, false]);
  await assert.rejects(call(ahmad, 'POST', '/reviewer/questions', { ...mcq, id }), { status: 409 });
  await assert.rejects(call(ahmad, 'POST', '/reviewer/questions/delete', { id }), { status: 409 });
});

test('a correction replaces the one waiting, and once published counts as the teacher\'s review', async (t) => {
  const { call, alerts } = setup(t);
  const admin = 't'.repeat(30);
  const { code } = await call(admin, 'POST', '/admin/reviewers', { name: 'أحمد', subjects: ['math'] });
  await call(code, 'POST', '/reviewer/consent', { consent: true });
  const edit = { exam: 'math-2025-s1', question: 4, version: '0123456789abcdef' };
  const { id } = await call(code, 'POST', '/reviewer/questions', { ...mcq, edit });
  assert.equal((await call(code, 'POST', '/reviewer/questions', { ...mcq, text: 'أصح', image: null, edit })).id, id);
  assert.deepEqual(alerts.map((a) => a.edit), [true]);
  for (const bad of [{ ...edit, exam: 'mathlit-2025-s1' }, { ...edit, version: 'x' }, { ...edit, question: 0 }]) {
    await assert.rejects(call(code, 'POST', '/reviewer/questions', { ...mcq, edit: bad }), { status: 400 });
  }
  const { questions } = await call(admin, 'GET', '/admin/questions');
  assert.equal(questions.length, 1);
  assert.deepEqual(
    [questions[0].text, questions[0].edit_exam, questions[0].edit_question, questions[0].edit_version, questions[0].image_removed],
    ['أصح', edit.exam, 4, edit.version, true],
  );
  const version = 'f'.repeat(16);
  await call(admin, 'POST', '/admin/questions/published', { items: [{ id, exam: edit.exam, question: 4, version }] });
  // Credited as the reviewer, not as the author of a ministry question.
  assert.deepEqual(await call('', 'GET', `/reviews?exam=${edit.exam}`), { reviews: [{ question: 4, version, name: 'أحمد' }], authors: [] });
});
