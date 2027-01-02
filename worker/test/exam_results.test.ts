import assert from 'node:assert/strict';
import { test } from 'node:test';

import { parseResult } from '../src/exam_results.ts';
import { deleteDevice } from '../src/reports.ts';
import { setup } from './database.ts';

const admin = 't'.repeat(30);
const score = { mcq_correct: 1, mcq_total: 2, written_correct: 0, written_total: 2, pending: 2 };
const result = { device: 'device-one', code: 'AAAAAA', attempt: 1000, name: ' ليلى  أحمد ', ...score };

test('an unreadable result is refused', () => {
  assert.equal(parseResult(result).name, 'ليلى أحمد');
  for (const bad of [
    null,
    { ...result, device: '' },
    { ...result, code: 5 },
    { ...result, attempt: 1.5 },
    { ...result, name: ' 1 ' },
    { ...result, name: 'ا'.repeat(61) },
    { ...result, mcq_correct: 3 },
    { ...result, mcq_correct: -1 },
    { ...result, written_correct: 1 },
    { ...result, pending: '2' },
  ]) {
    assert.throws(() => parseResult(bad), { status: 400 });
  }
});

async function school(t: any) {
  const s = setup(t);
  const add = (name: string) => s.call(admin, 'POST', '/admin/reviewers', { name, subjects: ['math'] });
  const [ahmad, sara] = [await add('أحمد'), await add('سارة')];
  const questions = ['math-2025-s1#0', 'math-2025-s1#1', 'math-2025-s1#2', 'math-2025-s1#3'];
  const { code } = (await s.call(ahmad.code, 'POST', '/reviewer/exams', { subject: 'math', title: 'اختبار', duration: 40, questions })).exam;
  const send = (more: object = {}) => s.call('', 'POST', '/exams/results', { ...result, code, ...more });
  const list = async (who = ahmad.code) => (await s.call(who, 'GET', `/reviewer/exams/results?code=${code}`)).results;
  return { ...s, ahmad, sara, code, send, list };
}

test('the teacher gets the first attempt, and its marks as the student gives them', async (t) => {
  const { call, ahmad, send, list } = await school(t);
  assert.deepEqual(await send(), { recorded: true });
  assert.deepEqual(await send({ written_correct: 2, pending: 0 }), { recorded: true });
  assert.deepEqual(await send({ attempt: 2000, mcq_correct: 2 }), { recorded: false });
  await send({ device: 'device-two', name: 'عمر' });
  const rows = await list();
  assert.equal(rows.length, 2);
  const layla = rows.find((r: any) => r.name === 'ليلى أحمد');
  assert.deepEqual([layla.mcq_correct, layla.written_correct, layla.pending], [1, 2, 0]);
  assert.ok(!JSON.stringify(rows).includes('device-'));
  assert.equal((await call(ahmad.code, 'GET', '/reviewer/exams')).exams[0].results, 2);

  await assert.rejects(send({ mcq_total: 3 }), { status: 400 });
  await assert.rejects(send({ code: 'BBBBBB' }), { status: 410 });
  await assert.rejects(send({ name: ahmad.code }), { status: 400 });

  // One offered to all students takes no names.
  const body = { subject: 'math', title: 'للجميع', duration: 40, questions: ['math-2025-s1#0'], audience: 'all', branches: ['science'] };
  const open = (await call(ahmad.code, 'POST', '/reviewer/exams', body)).exam;
  await assert.rejects(send({ code: open.code, mcq_total: 1, written_total: 0, pending: 0 }), { status: 410 });
});

test('results go by the section the student chose, which the teacher can correct', async (t) => {
  const { call, ahmad, sara, send: _ } = await school(t);
  const save = (sections: unknown) => call(ahmad.code, 'POST', '/reviewer/exams/sections', { sections });
  assert.deepEqual(await call(ahmad.code, 'GET', '/reviewer/exams/sections'), { sections: [] });
  assert.deepEqual(await save([' علمي  أ ', 'علمي ب', 'تقوية']), { sections: ['علمي أ', 'علمي ب', 'تقوية'] });
  for (const bad of [null, [''], ['أ', ' أ'], ['x'.repeat(31)], Array.from({ length: 21 }, (_, i) => `${i}`), [ahmad.code]]) {
    await assert.rejects(save(bad), { status: 400 });
  }
  assert.deepEqual(await call(sara.code, 'GET', '/reviewer/exams/sections'), { sections: [] });

  const questions = ['math-2025-s1#0', 'math-2025-s1#1', 'math-2025-s1#2', 'math-2025-s1#3'];
  const body = { subject: 'math', title: 'اختبار', duration: 40, questions, sections: ['علمي أ', 'علمي ب'] };
  const { code } = (await call(ahmad.code, 'POST', '/reviewer/exams', body)).exam;
  await save([]); // earlier exams keep theirs
  assert.deepEqual((await call('', 'GET', `/exams/shared?code=${code}`)).exam.sections, ['علمي أ', 'علمي ب']);
  const send = (device: string, more: object) => call('', 'POST', '/exams/results', { ...result, code, device, ...more });
  const rows = async () => (await call(ahmad.code, 'GET', `/reviewer/exams/results?code=${code}`)).results;
  const of = async () => Object.fromEntries((await rows()).map((r: any) => [r.name, r.section]));
  await send('device-one', { name: 'ليلى', section: 'علمي أ' });
  await send('device-two', { name: 'عمر', section: 'غيرها' });
  await send('device-three', { name: 'هدى' }); // an older version of the app
  assert.deepEqual(await of(), { ليلى: 'علمي أ', عمر: '', هدى: '' });

  const { id } = (await rows()).find((r: any) => r.name === 'ليلى');
  const move = (who: string, section: unknown) => call(who, 'POST', '/reviewer/exams/results/move', { id, section });
  await assert.rejects(move(sara.code, 'علمي ب'), { status: 404 });
  await assert.rejects(move(ahmad.code, 'تقوية'), { status: 400 });
  await move(ahmad.code, 'علمي ب');
  // Marking a written answer does not undo it.
  await send('device-one', { name: 'ليلى', section: 'علمي أ', written_correct: 2, pending: 0 });
  assert.equal((await of()).ليلى, 'علمي ب');

  // One for all students has none.
  const open = { ...body, audience: 'all', branches: ['science'] };
  assert.deepEqual((await call(ahmad.code, 'POST', '/reviewer/exams', open)).exam.sections, []);
});

test('nobody but the teacher who sent the exam reads or deletes results', async (t) => {
  const { call, ahmad, sara, code, send, list } = await school(t);
  await send();
  await assert.rejects(list(''), { status: 401 });
  await assert.rejects(list(admin), { status: 401 });
  await assert.rejects(list(sara.code), { status: 404 });
  const [{ id }] = await list();
  await call(sara.code, 'POST', '/reviewer/exams/results/delete', { id });
  await call(sara.code, 'POST', '/reviewer/exams/delete', { code });
  assert.equal((await list()).length, 1);
  await call(ahmad.code, 'POST', '/reviewer/exams/results/delete', { id });
  assert.equal((await list()).length, 0);
});

test('results go with the exam, the teacher or the device', async (t) => {
  const { call, ahmad, code, send, env } = await school(t);
  const stored = () => env.DB.prepare('SELECT COUNT(*) AS n FROM exam_results').first('n');
  await send();
  await deleteDevice({ device: result.device }, env).catch(() => {}); // the fts tables are not in this database
  assert.equal(await stored(), 0);
  await send();
  await call(ahmad.code, 'POST', '/reviewer/exams/delete', { code });
  assert.equal(await stored(), 0);
  const questions = ['math-2025-s1#0', 'math-2025-s1#1', 'math-2025-s1#2', 'math-2025-s1#3'];
  const again = (await call(ahmad.code, 'POST', '/reviewer/exams', { subject: 'math', title: 'اختبار', duration: 40, questions })).exam;
  await send({ code: again.code });
  await call(admin, 'POST', '/admin/reviewers/delete', { id: ahmad.id });
  assert.equal(await stored(), 0);
});
