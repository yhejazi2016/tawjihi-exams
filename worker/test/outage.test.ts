import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
// @ts-expect-error: the Workers types do not have it.
import { DatabaseSync } from 'node:sqlite';
import { test } from 'node:test';

import Anthropic from '@anthropic-ai/sdk';

import { diagnose, tutorDown, tutorUp, type Failure } from '../src/outage.ts';
import { alertText, type Alert } from '../src/telegram.ts';

const apiError = (status: number, type: string, message = type, code?: string) =>
  Anthropic.APIError.generate(
    status,
    { type: 'error', error: { type, message, details: code ? { error_code: code } : null } },
    undefined,
    new Headers(),
  );
const works = async () => {};
const fails = (e: unknown) => async () => {
  throw e;
};
const noProbe = fails(new Error('probed'));

test('each API error gets its cause', async () => {
  const cause = async (e: unknown, probe = noProbe as () => Promise<unknown>) => (await diagnose(e, probe))?.cause;
  assert.equal(await cause(apiError(401, 'authentication_error')), 'key');
  assert.equal(await cause(apiError(403, 'permission_error')), 'key');
  assert.equal(await cause(apiError(402, 'billing_error')), 'billing');
  assert.equal(await cause(apiError(404, 'not_found_error')), 'model');
  assert.equal(await cause(apiError(429, 'rate_limit_error')), 'temporary');
  assert.equal(await cause(apiError(429, 'rate_limit_error', 'cap', 'enforced_spend_limit_reached')), 'billing');
  assert.equal(await cause(apiError(529, 'overloaded_error')), 'temporary');
  assert.equal(await cause(new Anthropic.APIConnectionError({ message: 'x' })), 'temporary');
  assert.equal(await cause(new Error('D1')), undefined);
});

test('a 400 is the account only when the smallest request is refused too', async () => {
  const photo = apiError(400, 'invalid_request_error', 'Could not process image');
  const credit = apiError(400, 'invalid_request_error', 'Your credit balance is too low');
  assert.equal(await diagnose(photo, works), null);
  assert.deepEqual(await diagnose(photo, fails(credit)), { cause: 'billing', detail: 'Your credit balance is too low' });
  assert.equal((await diagnose(photo, fails(apiError(529, 'overloaded_error'))))?.cause, 'temporary');
});

/** The few D1 calls outage.ts makes, on a real SQLite. */
function setup() {
  const db = new DatabaseSync(':memory:');
  db.exec(readFileSync(new URL('../migrations/0008_tutor_outage.sql', import.meta.url), 'utf8'));
  const prepare = (sql: string) => ({
    bind: (...args: any[]) => {
      const params = Object.fromEntries(args.map((v, i) => [`?${i + 1}`, v]));
      return { run: async () => db.prepare(sql).run(params), first: async () => db.prepare(sql).get(params) ?? null };
    },
  });
  const sent: Alert[] = [];
  let delivered = true;
  const env = { DB: { prepare }, GITHUB_REPO: 'a/b', ADMIN_URL: '' } as any;
  const send = async (a: Alert) => {
    if (delivered) sent.push(a);
    return delivered;
  };
  const t0 = Date.parse('2026-12-26T10:00:00Z');
  return {
    sent,
    setDelivered: (v: boolean) => (delivered = v),
    down: (cause: Failure['cause'], minute: number) => tutorDown({ cause, detail: 'd' }, env, t0 + minute * 60_000, send),
    up: (minute: number) => tutorUp(t0 + minute * 60_000, env, send),
  };
}
const summary = (sent: Alert[]) =>
  sent.map((a) => (a.type !== 'tutor' ? a.type : a.state === 'up' ? 'up' : `${a.cause}${a.reminder ? ' again' : ''}`));

test('an outage is announced once, reminded daily, and its end announced', async () => {
  const { sent, down, up } = setup();
  await Promise.all([down('billing', 0), down('billing', 0), down('billing', 0)]);
  await down('billing', 5);
  await down('temporary', 6);
  await down('billing', 600);
  assert.deepEqual(summary(sent), ['billing']);
  await down('billing', 24 * 60 + 1);
  assert.deepEqual(summary(sent), ['billing', 'billing again']);
  await up(24 * 60); // began before the latest failure
  assert.equal(sent.length, 2);
  await up(24 * 60 + 5);
  await up(24 * 60 + 6);
  assert.deepEqual(summary(sent), ['billing', 'billing again', 'up']);
  await down('key', 24 * 60 + 10);
  assert.equal(summary(sent).at(-1), 'key');
});

test('a short fault is not announced, a lasting one is', async () => {
  const { sent, down, up } = setup();
  for (const m of [0, 1, 2]) await down('temporary', m);
  await up(3);
  for (const m of [4, 8, 200, 205]) await down('temporary', m); // two separate faults
  assert.deepEqual(sent, []);
  await down('temporary', 211);
  await down('temporary', 215);
  assert.deepEqual(summary(sent), ['temporary']);
  await down('billing', 220); // a new cause
  assert.deepEqual(summary(sent), ['temporary', 'billing']);
});

test('an alert Telegram did not take is tried again', async () => {
  const { sent, down, setDelivered } = setup();
  setDelivered(false);
  await down('key', 0);
  setDelivered(true);
  await down('key', 1);
  await down('key', 2);
  assert.deepEqual(summary(sent), ['key']);
});

test('the alert says why, since when, and what to do', () => {
  const since = '2026-12-26T10:00:00Z';
  const text = alertText({ type: 'tutor', state: 'down', cause: 'billing', detail: 'credit too low', since, reminder: false }, null);
  assert.match(text, /^🔴 توقف المعلم الذكي\nالسبب: نفد رصيد/);
  assert.match(text, /12:00/); // Palestine time
  assert.match(text, /رد Claude: credit too low$/);
  assert.match(alertText({ type: 'tutor', state: 'up', since }, null), /عاد المعلم الذكي/);
});
