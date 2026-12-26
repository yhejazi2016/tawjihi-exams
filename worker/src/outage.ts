// Tells the admin on Telegram when the AI tutor stops answering, and why, and
// again when it is back. The outage is kept in D1 so that it is announced once,
// however many students run into it.

import Anthropic from '@anthropic-ai/sdk';

import { sendAlert, type Alert, type TelegramEnv } from './telegram.ts';

/** All but `temporary` last until the admin does something. */
export type Cause = 'billing' | 'key' | 'model' | 'temporary';

export interface Failure {
  cause: Cause;
  /** What the API answered, for the admin only. */
  detail: string;
}

export const TEMPORARY_MESSAGE = 'تعذّر الوصول إلى المعلم الآن. حاول بعد قليل';
export const STOPPED_MESSAGE = 'المعلم الذكي متوقف مؤقتاً ونعمل على إعادته. يمكنك متابعة حل النماذج ومراجعة الحلول';

/** A temporary fault is announced only when it goes on: this many failures over this long, and no reply in between. */
export const MIN_FAILURES = 3;
const MIN_MS = 10 * 60_000;
/** Failures further apart than this are separate faults. */
const GAP_MS = 60 * 60_000;
const REMIND_MS = 24 * 60 * 60_000;

const BILLING_CODES = ['enforced_spend_limit_reached', 'contract_spend_limit_reached'];

function classify(e: InstanceType<typeof Anthropic.APIError>): Cause | 'bad_request' {
  if (e.status === 402 || BILLING_CODES.includes(e.errorCode ?? '')) return 'billing';
  if (e.status === 401 || e.status === 403 || e.errorCode === 'organization_on_hold') return 'key';
  if (e.status === 404) return 'model';
  // No status: the API could not be reached.
  if (!e.status || e.status === 408 || e.status === 409 || e.status === 429 || e.status >= 500) return 'temporary';
  return 'bad_request';
}

/**
 * Why Claude could not answer, or null when the tutor itself is fine.
 *
 * Used-up credit and the owner's own spend limit come back as a plain 400, like
 * a broken photo does, with no code to tell them apart. So after a 400, `probe`
 * sends the smallest valid request: if that is refused too, it is the account.
 */
export async function diagnose(e: unknown, probe: () => Promise<unknown>): Promise<Failure | null> {
  if (!(e instanceof Anthropic.APIError)) return null;
  const failure = (err: InstanceType<typeof Anthropic.APIError>, cause: Cause): Failure => ({
    cause,
    detail: (err.apiMessage ?? err.message).slice(0, 300),
  });
  const cause = classify(e);
  if (cause !== 'bad_request') return failure(e, cause);
  try {
    await probe();
    return null;
  } catch (p) {
    if (!(p instanceof Anthropic.APIError)) return null;
    const cause = classify(p);
    return failure(p, cause === 'bad_request' ? 'billing' : cause);
  }
}

type Send = (alert: Alert, env: TelegramEnv) => Promise<boolean>;

/** Records a failed request and alerts the admin when it is time to. Never throws. */
export async function tutorDown(f: Failure, env: TelegramEnv, now = Date.now(), send: Send = sendAlert): Promise<void> {
  const iso = (ms: number) => new Date(ms).toISOString();
  try {
    // An overload during a billing or key outage does not hide it.
    const same = `(cause = excluded.cause AND (cause <> 'temporary' OR alerted IS NOT NULL OR last >= ?3))`;
    await env.DB.prepare(
      `INSERT INTO tutor_outage (id, cause, since, last, n) VALUES (1, ?1, ?2, ?2, 1)
       ON CONFLICT (id) DO UPDATE SET
         since = CASE WHEN ${same} THEN since ELSE excluded.since END,
         n = CASE WHEN ${same} THEN n + 1 ELSE 1 END,
         alerted = CASE WHEN ${same} THEN alerted END,
         alerts = CASE WHEN ${same} THEN alerts ELSE 0 END,
         cause = excluded.cause,
         last = excluded.last
       WHERE excluded.cause <> 'temporary' OR cause = 'temporary'`,
    )
      .bind(f.cause, iso(now), iso(now - GAP_MS))
      .run();
    // One statement claims the alert, so students failing together send one.
    const due = await env.DB.prepare(
      `UPDATE tutor_outage SET alerted = ?2, alerts = alerts + 1
       WHERE cause = ?1 AND (alerted IS NULL OR alerted <= ?3)
         AND (cause <> 'temporary' OR (n >= ${MIN_FAILURES} AND since <= ?4))
       RETURNING since, alerts`,
    )
      .bind(f.cause, iso(now), iso(now - REMIND_MS), iso(now - MIN_MS))
      .first<{ since: string; alerts: number }>();
    if (!due) return;
    const sent = await send({ type: 'tutor', state: 'down', ...f, since: due.since, reminder: due.alerts > 1 }, env);
    // Not delivered: the next failed request tries again.
    if (!sent) await env.DB.prepare('UPDATE tutor_outage SET alerted = NULL, alerts = alerts - 1 WHERE alerted = ?1').bind(iso(now)).run();
  } catch (e) {
    console.error('outage', e instanceof Error ? e.message : e);
  }
}

/** Ends the outage after a reply to a request that came in at `started`. Never throws. */
export async function tutorUp(started: number, env: TelegramEnv, send: Send = sendAlert): Promise<void> {
  try {
    // A slow reply that began before the latest failure proves nothing.
    const row = await env.DB.prepare('DELETE FROM tutor_outage WHERE last < ?1 RETURNING since, alerted')
      .bind(new Date(started).toISOString())
      .first<{ since: string; alerted: string | null }>();
    if (row?.alerted) await send({ type: 'tutor', state: 'up', since: row.since }, env);
  } catch (e) {
    console.error('outage', e instanceof Error ? e.message : e);
  }
}
