import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
// @ts-expect-error: the Workers types do not have it.
import { DatabaseSync } from 'node:sqlite';
import { test } from 'node:test';

import { handleTutorSwitch, tutorOn } from '../src/tutor_switch.ts';

/** The few D1 calls the switch makes, on a real SQLite. */
function setup() {
  const db = new DatabaseSync(':memory:');
  db.exec(readFileSync(new URL('../migrations/0006_telegram.sql', import.meta.url), 'utf8'));
  const prepare = (sql: string) => ({
    bind: (v: string) => ({
      run: async () => db.prepare(sql).run({ '?1': v }),
      first: async () => db.prepare(sql).get({ '?1': v }) ?? null,
    }),
  });
  return { DB: { prepare }, GITHUB_REPO: 'a/b' } as any;
}

const github = (push: boolean) => (async () => Response.json({ permissions: { push } })) as unknown as typeof fetch;

function call(env: any, method: string, path: string, body?: unknown, push = true) {
  const url = new URL(`https://x.dev${path}`);
  const headers = { Authorization: `Bearer ${'t'.repeat(30)}` };
  const req = new Request(url, { method, headers, body: body === undefined ? undefined : JSON.stringify(body) });
  return handleTutorSwitch(req, url, env, github(push));
}

test('the tutor is on until the admin turns it off, and comes back', async () => {
  const env = setup();
  assert.deepEqual(await call(env, 'GET', '/status'), { tutor: true });
  for (const on of [false, false, true, true]) {
    assert.deepEqual(await call(env, 'POST', '/admin/tutor', { on }), { tutor: on });
    assert.deepEqual(await call(env, 'GET', '/status'), { tutor: on });
    assert.equal(await tutorOn(env), on);
  }
});

test('only the admin can turn it off, with a clear value', async () => {
  const env = setup();
  await assert.rejects(call(env, 'POST', '/admin/tutor', { on: false }, false), { status: 403 });
  await assert.rejects(call(env, 'POST', '/admin/tutor', {}), { status: 400 });
  assert.equal(await tutorOn(env), true);
  assert.equal(await call(env, 'GET', '/books'), null);
});
