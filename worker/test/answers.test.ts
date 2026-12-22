import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
// @ts-ignore the installed type definitions do not cover this built-in
import { DatabaseSync } from 'node:sqlite';
import { test } from 'node:test';

import { addAnswers, listAnswers, MAX_ANSWERS_PER_DAY, MAX_BATCH, parseAnswers } from '../src/answers.ts';

/** The few D1 calls the module uses, over an in-memory SQLite. */
function fakeEnv() {
  const db = new DatabaseSync(':memory:');
  db.exec(readFileSync(new URL('../migrations/0003_answer_stats.sql', import.meta.url), 'utf8'));
  const prepare = (sql: string, args: any[] = []) => ({
    bind: (...a: any[]) => prepare(sql, a),
    first: async () => db.prepare(sql).get(...args) ?? null,
    all: async () => ({ results: db.prepare(sql).all(...args).map((r: object) => ({ ...r })) }),
    run: async () => db.prepare(sql).run(...args),
  });
  const batch = (list: any[]) => Promise.all(list.map((s) => s.run()));
  return { db, env: { DB: { prepare, batch } as never, GITHUB_REPO: 'o/r' } };
}

test('bad batches are refused', () => {
  for (const answers of [
    undefined,
    [],
    [null],
    [['../etc', 1, 1]],
    [['physics-2025-s1', 0, 1]],
    [['physics-2025-s1', 1, 2]],
    [['physics-2025-s1', 1, true]],
    Array(MAX_BATCH + 1).fill(['physics-2025-s1', 1, 1]),
  ]) {
    assert.throws(() => parseAnswers({ answers }), { status: 400 });
  }
  assert.throws(() => parseAnswers(null), { status: 400 });
});

test('answers add up per question', async () => {
  const { env } = fakeEnv();
  await addAnswers({ answers: [['physics-2025-s1', 1, 0], ['physics-2025-s1', 2, 1]] }, env);
  await addAnswers({ answers: [['physics-2025-s1', 1, 0], ['physics-2025-s1', 1, 1]] }, env);
  assert.deepEqual((await listAnswers(env)).answers, [
    { exam: 'physics-2025-s1', question: 1, correct: 1, wrong: 2 },
    { exam: 'physics-2025-s1', question: 2, correct: 1, wrong: 0 },
  ]);
});

test('nothing is stored past the daily limit', async () => {
  const { db, env } = fakeEnv();
  db.prepare('INSERT INTO answer_days VALUES (?, ?)').run(new Date().toISOString().slice(0, 10), MAX_ANSWERS_PER_DAY);
  await assert.rejects(addAnswers({ answers: [['physics-2025-s1', 1, 0]] }, env), { status: 429 });
  assert.deepEqual((await listAnswers(env)).answers, []);
});
