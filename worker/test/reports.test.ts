import assert from 'node:assert/strict';
import { test } from 'node:test';

import { MAX_NOTE, parseReport, parseStatus, requireAdmin } from '../src/reports.ts';

const good = { device: 'abcdefgh1234', exam: 'physics-2025-s1', question: 3, kind: 'answer', note: '  الإجابة ب  ' };
const env = { DB: null as never, GITHUB_REPO: 'o/r' };
const withToken = (t = 'github_pat_0123456789abcdef') =>
  new Request('https://x/reports', { headers: { Authorization: `Bearer ${t}` } });
const github = (status: number, body: unknown = {}) =>
  (async () => new Response(JSON.stringify(body), { status })) as unknown as typeof fetch;

test('a valid report is trimmed', () => {
  assert.equal(parseReport(good).note, 'الإجابة ب');
  assert.equal(parseReport({ ...good, note: 'x'.repeat(2000) }).note.length, MAX_NOTE);
});

test('bad reports are refused', () => {
  for (const bad of [
    null,
    { ...good, device: 'x' },
    { ...good, exam: '../etc' },
    { ...good, question: 0 },
    { ...good, question: '3' },
    { ...good, kind: 'spam' },
    { ...good, kind: 'other', note: ' ' },
  ]) {
    assert.throws(() => parseReport(bad), { status: 400 });
  }
});

test('status must be known', () => {
  assert.equal(parseStatus({ ...good, status: 'fixed' }).status, 'fixed');
  assert.throws(() => parseStatus({ ...good, status: 'gone' }), { status: 400 });
});

test('only someone who can write to the repository is an admin', async () => {
  await requireAdmin(withToken(), env, github(200, { permissions: { push: true } }));
  await assert.rejects(requireAdmin(new Request('https://x/reports'), env, github(200)), { status: 401 });
  await assert.rejects(requireAdmin(withToken(), env, github(401)), { status: 401 });
  await assert.rejects(requireAdmin(withToken(), env, github(404)), { status: 403 });
  await assert.rejects(requireAdmin(withToken(), env, github(200, {})), { status: 403 });
  await assert.rejects(requireAdmin(withToken(), env, github(200, { permissions: { push: false } })), { status: 403 });
  await assert.rejects(requireAdmin(withToken(), env, github(500)), { status: 502 });
});
