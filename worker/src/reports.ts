// Mistakes students report in exam questions, and the admin's follow-up.
//
//   POST /reports {device, exam, question, kind, note?}   ->  {ok}        (students)
//   GET  /reports?status=open|closed                      ->  {reports}   (admin)
//   POST /reports/status {exam, question, status}         ->  {updated}   (admin)
//   POST /admin/device/delete {device}                    ->  {deleted}   (admin)
//
// The admin panel is a public page, so the admin routes ask for the GitHub
// token the panel already uses and check with GitHub that its owner can write
// to the repository. The token is never stored or logged.

export const KINDS = ['answer', 'solution', 'text', 'image', 'other'] as const;
export const STATUSES = ['open', 'fixed', 'dismissed'] as const;
export const MAX_NOTE = 500;
const MAX_PER_DEVICE_PER_DAY = 30;
const MAX_PER_DAY_TOTAL = 1000;
const MAX_LISTED = 1000;

import type { Notify } from './telegram.ts';

export class ReportError extends Error {
  readonly status: number;
  constructor(status: number, message: string) {
    super(message);
    this.status = status;
  }
}

export interface ReportEnv {
  DB: D1Database;
  /** "owner/name" of the repository whose writers may read the reports. */
  GITHUB_REPO: string;
  /** Only for local tests against a mock server. */
  GITHUB_API?: string;
}

export function target(body: any): { exam: string; question: number } {
  const exam = body?.exam;
  const question = body?.question;
  if (typeof exam !== 'string' || !/^[a-z0-9-]{3,64}$/.test(exam)) throw new ReportError(400, 'النموذج غير صالح');
  if (!Number.isInteger(question) || question < 1 || question > 500) throw new ReportError(400, 'رقم السؤال غير صالح');
  return { exam, question };
}

export function parseReport(body: any) {
  const device = body?.device;
  if (typeof device !== 'string' || !/^[A-Za-z0-9-]{8,64}$/.test(device)) throw new ReportError(400, 'معرّف الجهاز غير صالح');
  if (!KINDS.includes(body.kind)) throw new ReportError(400, 'نوع الخطأ غير صالح');
  const note = typeof body.note === 'string' ? body.note.trim().slice(0, MAX_NOTE) : '';
  if (body.kind === 'other' && !note) throw new ReportError(400, 'اكتب وصفاً للخطأ');
  return { ...target(body), device, kind: body.kind as (typeof KINDS)[number], note };
}

export function parseStatus(body: any) {
  if (!STATUSES.includes(body?.status)) throw new ReportError(400, 'الحالة غير صالحة');
  return { ...target(body), status: body.status as (typeof STATUSES)[number] };
}

export async function addReport(body: any, env: ReportEnv, notify?: Notify) {
  const r = parseReport(body);
  const now = new Date().toISOString();
  const count = await env.DB.prepare(
    `SELECT COUNT(*) AS total, COALESCE(SUM(device = ?1), 0) AS mine FROM reports WHERE created >= ?2`,
  )
    .bind(r.device, now.slice(0, 10))
    .first<{ total: number; mine: number }>();
  if ((count?.mine ?? 0) >= MAX_PER_DEVICE_PER_DAY || (count?.total ?? 0) >= MAX_PER_DAY_TOTAL) {
    throw new ReportError(429, 'وصلت البلاغات إلى الحد اليومي. حاول غداً');
  }
  await env.DB.prepare(
    `INSERT INTO reports (device, exam, question, kind, note, created) VALUES (?1, ?2, ?3, ?4, ?5, ?6)
     ON CONFLICT (device, exam, question) DO UPDATE SET
       kind = excluded.kind, note = excluded.note, created = excluded.created, status = 'open'`,
  )
    .bind(r.device, r.exam, r.question, r.kind, r.note, now)
    .run();
  notify?.({ type: 'report', exam: r.exam, question: r.question, kind: r.kind, note: r.note });
  return { ok: true };
}

export async function requireAdmin(req: Request, env: ReportEnv, fetcher: typeof fetch = fetch) {
  const auth = req.headers.get('Authorization') ?? '';
  if (!/^Bearer [A-Za-z0-9_]{20,255}$/.test(auth)) throw new ReportError(401, 'أدخل رمز GitHub في الإعدادات');
  const res = await fetcher(`${env.GITHUB_API ?? 'https://api.github.com'}/repos/${env.GITHUB_REPO}`, {
    headers: { Authorization: auth, Accept: 'application/vnd.github+json', 'User-Agent': 'tawjihi-worker' },
  });
  if (res.status === 401) throw new ReportError(401, 'رمز GitHub غير صحيح أو منتهٍ');
  if (!res.ok && res.status !== 403 && res.status !== 404) throw new ReportError(502, 'تعذّر التحقق من رمز GitHub الآن');
  const repo = res.ok ? ((await res.json()) as { permissions?: { push?: boolean } }) : null;
  if (repo?.permissions?.push !== true) throw new ReportError(403, 'هذا الرمز لا يملك صلاحية على المستودع');
}

/** Newest first. Device ids stay on the server. */
export async function listReports(status: string | null, env: ReportEnv) {
  const { results } = await env.DB.prepare(
    `SELECT exam, question, kind, note, status, created FROM reports
     WHERE (status = 'open') = ?1 ORDER BY created DESC LIMIT ${MAX_LISTED}`,
  )
    .bind(status === 'closed' ? 0 : 1)
    .all();
  return { reports: results };
}

/** Closes or reopens every report on one question. */
export async function setStatus(body: any, env: ReportEnv) {
  const s = parseStatus(body);
  const res = await env.DB.prepare('UPDATE reports SET status = ?1 WHERE exam = ?2 AND question = ?3 AND status <> ?1')
    .bind(s.status, s.exam, s.question)
    .run();
  return { updated: res.meta.changes };
}

/** Everything stored under one device id, deleted when its owner asks. */
export async function deleteDevice(body: any, env: ReportEnv) {
  const device = body?.device;
  if (typeof device !== 'string' || !/^[A-Za-z0-9-]{8,64}$/.test(device)) throw new ReportError(400, 'معرّف الجهاز غير صالح');
  const results = await env.DB.batch(
    ['usage_daily', 'reports', 'ai_reports', 'reviewer_requests', 'exam_results'].map((t) =>
      env.DB.prepare(`DELETE FROM ${t} WHERE device = ?1`).bind(device),
    ),
  );
  return { deleted: results.reduce((n, r) => n + r.meta.changes, 0) };
}
