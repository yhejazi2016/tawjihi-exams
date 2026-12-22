// Replies of the AI tutor that students flag from inside the app. Google Play
// requires this of apps whose chatbot is a central feature.
//
//   POST /ai-reports {device, kind, question?, reply, note?}  ->  {ok}        (students)
//   GET  /ai-reports?status=open|closed                       ->  {reports}   (admin)
//   POST /ai-reports/status {id, status}                      ->  {updated}   (admin)

import { MAX_NOTE, ReportError, type ReportEnv } from './reports.ts';
import type { Notify } from './telegram.ts';

export const AI_KINDS = ['offensive', 'wrong', 'other'] as const;
export const MAX_REPLY = 8000;
const MAX_QUESTION = 2000;
const MAX_PER_DEVICE_PER_DAY = 20;
const MAX_PER_DAY_TOTAL = 500;
const MAX_LISTED = 200;

const text = (v: unknown, max: number) => (typeof v === 'string' ? v.trim().slice(0, max) : '');

export function parseAiReport(body: any) {
  const device = body?.device;
  if (typeof device !== 'string' || !/^[A-Za-z0-9-]{8,64}$/.test(device)) throw new ReportError(400, 'معرّف الجهاز غير صالح');
  if (!AI_KINDS.includes(body.kind)) throw new ReportError(400, 'نوع البلاغ غير صالح');
  const reply = text(body.reply, MAX_REPLY);
  if (!reply) throw new ReportError(400, 'لا يوجد رد للإبلاغ عنه');
  return {
    device,
    kind: body.kind as (typeof AI_KINDS)[number],
    question: text(body.question, MAX_QUESTION),
    reply,
    note: text(body.note, MAX_NOTE),
  };
}

export async function addAiReport(body: any, env: ReportEnv, notify?: Notify) {
  const r = parseAiReport(body);
  const now = new Date().toISOString();
  const count = await env.DB.prepare(
    `SELECT COUNT(*) AS total, COALESCE(SUM(device = ?1), 0) AS mine FROM ai_reports WHERE created >= ?2`,
  )
    .bind(r.device, now.slice(0, 10))
    .first<{ total: number; mine: number }>();
  if ((count?.mine ?? 0) >= MAX_PER_DEVICE_PER_DAY || (count?.total ?? 0) >= MAX_PER_DAY_TOTAL) {
    throw new ReportError(429, 'وصلت البلاغات إلى الحد اليومي. حاول غداً');
  }
  await env.DB.prepare('INSERT INTO ai_reports (device, kind, question, reply, note, created) VALUES (?1, ?2, ?3, ?4, ?5, ?6)')
    .bind(r.device, r.kind, r.question, r.reply, r.note, now)
    .run();
  notify?.({ type: 'ai', kind: r.kind, note: r.note });
  return { ok: true };
}

/** Newest first. Device ids stay on the server. */
export async function listAiReports(status: string | null, env: ReportEnv) {
  const { results } = await env.DB.prepare(
    `SELECT id, kind, question, reply, note, status, created FROM ai_reports
     WHERE (status = 'open') = ?1 ORDER BY created DESC LIMIT ${MAX_LISTED}`,
  )
    .bind(status === 'closed' ? 0 : 1)
    .all();
  return { reports: results };
}

export async function setAiReportStatus(body: any, env: ReportEnv) {
  if (!Number.isInteger(body?.id) || (body.status !== 'open' && body.status !== 'closed')) throw new ReportError(400, 'طلب غير صالح');
  const res = await env.DB.prepare('UPDATE ai_reports SET status = ?1 WHERE id = ?2').bind(body.status, body.id).run();
  return { updated: res.meta.changes };
}
