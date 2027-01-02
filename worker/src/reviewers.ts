// Teachers who review the questions of their subject.
//
//   GET  /reviewers                                         ->  {reviewers}  (students)
//   GET  /reviews?exam=physics-2025-s1                      ->  {reviews, authors}  (students)
//   POST /reviewers/requests {device, name, school?, subjects, phone}  ->  {ok}  (a teacher asking to join)
//
//   GET  /reviewer/me                                       ->  {reviewer, reviews, reports, questions}  (teacher)
//   POST /reviewer/consent {consent}                        ->  {ok}                          (teacher)
//   POST /reviewer/reviews {exam, question, version, verdict, note?}  ->  {ok}                (teacher)
//
//   GET  /admin/reviewers                                   ->  {reviewers}      (admin)
//   POST /admin/reviewers {id?, name, school?, subjects, phone?, active?}  ->  {id, code?}  (admin)
//   POST /admin/reviewers/code {id}                         ->  {code}           (admin)
//   POST /admin/reviewers/delete {id}                       ->  {ok}             (admin)
//   GET  /admin/reviewers/requests                          ->  {requests, questions, exams}  (admin; the last two are counts)
//   POST /admin/reviewers/requests/accept {id}              ->  {code}           (admin)
//   POST /admin/reviewers/requests/reject {id}              ->  {ok}             (admin)
//   GET  /admin/reviews?status=open|closed                  ->  {reviews}        (admin)
//   POST /admin/reviews/status {reviewer, exam, question, status}  ->  {updated} (admin)
//
// The questions teachers write themselves are in teacher_questions.ts, and the
// exams they make for students in shared_exams.ts, with the students'
// results in exam_results.ts. Reading questions out of
// a teacher's file is in extract.ts.
//
// A teacher signs in with a private code sent as a bearer token. The admin
// routes use the same GitHub check as the error reports. A teacher's name
// reaches students only after the teacher agrees to it in their own page.

import { addResult } from './exam_results.ts';
import { ReportError, requireAdmin, STATUSES, target, type ReportEnv } from './reports.ts';
import { handleAdminExams, handleTeacherExams, publicExams, sharedExam, waitingExams } from './shared_exams.ts';
import { authors, handleAdmin, handleTeacher, myQuestions } from './teacher_questions.ts';
import type { Notify } from './telegram.ts';

export const MAX_REVIEW_NOTE = 1000;
const MAX_LISTED = 1000;
// Anyone can send a request, so what waits for the admin is capped.
const MAX_REQUESTS_PER_IP = 5;
const MAX_REQUESTS = 200;
// 32 characters without the look-alikes 0/O and 1/I; 10 of them are 50 random bits.
const CODE_CHARS = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
const CODE_LENGTH = 10;

const text = (v: unknown, max: number) => (typeof v === 'string' ? v.replace(/\s+/g, ' ').trim().slice(0, max) : '');

export function newCode(): string {
  const bytes = crypto.getRandomValues(new Uint8Array(CODE_LENGTH));
  const code = Array.from(bytes, (b) => CODE_CHARS[b % 32]).join('');
  return `${code.slice(0, 5)}-${code.slice(5)}`;
}

/** Case, spaces and the dash do not matter when a teacher types the code. */
export async function hashCode(code: string): Promise<string | null> {
  const clean = code.toUpperCase().replace(/[\s-]/g, '');
  if (clean.length !== CODE_LENGTH || [...clean].some((c) => !CODE_CHARS.includes(c))) return null;
  return sha256(clean);
}

/**
 * True when a report's note is nothing but a teacher's sign-in code. Google
 * Play's automatic review types the test code it was given into every field of
 * the app, so such a report says nothing and must not reach the admin.
 */
export async function isSignInCode(note: unknown, env: Pick<ReportEnv, 'DB'>): Promise<boolean> {
  const hash = typeof note === 'string' && note.length <= 40 ? await hashCode(note) : null;
  if (!hash) return false;
  return (await env.DB.prepare('SELECT 1 FROM reviewers WHERE code_hash = ?1').bind(hash).first()) !== null;
}

/** Exam ids start with their subject id: "mathlit-2025-s1" is not "math". */
export function coversExam(subjects: string, exam: string): boolean {
  return subjects.split(',').includes(exam.split('-')[0]);
}

export function parseReview(body: any) {
  const t = target(body);
  if (typeof body.version !== 'string' || !/^[0-9a-f]{16}$/.test(body.version)) throw new ReportError(400, 'نسخة السؤال غير صالحة');
  if (body.verdict !== 'ok' && body.verdict !== 'change') throw new ReportError(400, 'التقييم غير صالح');
  const note = typeof body.note === 'string' ? body.note.trim().slice(0, MAX_REVIEW_NOTE) : '';
  if (body.verdict === 'change' && !note) throw new ReportError(400, 'اكتب التعديل المطلوب');
  return { ...t, version: body.version as string, verdict: body.verdict as 'ok' | 'change', note };
}

export function parseReviewer(body: any) {
  const name = text(body?.name, 60);
  if (name.length < 3) throw new ReportError(400, 'اكتب اسم المعلم');
  const subjects: unknown[] = Array.isArray(body.subjects) ? body.subjects : [];
  if (!subjects.length || subjects.length > 20 || !subjects.every((s) => typeof s === 'string' && /^[a-z]{2,32}$/.test(s))) {
    throw new ReportError(400, 'اختر مبحث المعلم');
  }
  const phone = body.phone ?? '';
  if (phone !== '' && (typeof phone !== 'string' || !/^[1-9]\d{8,14}$/.test(phone))) throw new ReportError(400, 'رقم الواتساب غير صالح');
  return { name, school: text(body.school, 80), subjects: [...new Set(subjects)].join(','), phone, active: body.active === false ? 0 : 1 };
}

export function parseRequest(body: any) {
  const device = body?.device;
  if (typeof device !== 'string' || !/^[A-Za-z0-9-]{8,64}$/.test(device)) throw new ReportError(400, 'معرّف الجهاز غير صالح');
  const { name, school, subjects, phone } = parseReviewer(body);
  if (!phone) throw new ReportError(400, 'اكتب رقم الواتساب');
  return { device, name, school, subjects, phone };
}

/** One IPv6 connection owns a whole /64, so only that part counts. */
export function connection(ip: string): string {
  if (!ip.includes(':')) return ip;
  const [head, tail] = ip.toLowerCase().split('::');
  const left = head ? head.split(':') : [];
  const right = tail ? tail.split(':') : [];
  const groups = tail === undefined ? left : [...left, ...Array(Math.max(0, 8 - left.length - right.length)).fill('0'), ...right];
  return groups.slice(0, 4).map((g) => g.replace(/^0+(?=.)/, '')).join(':');
}

async function sha256(value: string): Promise<string> {
  const digest = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(value));
  return Array.from(new Uint8Array(digest), (b) => b.toString(16).padStart(2, '0')).join('');
}

async function addRequest(req: Request, env: ReportEnv, notify?: Notify) {
  const r = parseRequest(await req.json());
  const ip = await sha256(connection(req.headers.get('CF-Connecting-IP') ?? ''));
  const count = await env.DB.prepare(
    'SELECT COUNT(*) AS total, COALESCE(SUM(ip_hash = ?1), 0) AS mine FROM reviewer_requests WHERE device <> ?2',
  )
    .bind(ip, r.device)
    .first<{ total: number; mine: number }>();
  if ((count?.mine ?? 0) >= MAX_REQUESTS_PER_IP || (count?.total ?? 0) >= MAX_REQUESTS) {
    throw new ReportError(429, 'وصلت طلبات كثيرة ولم تُراجع بعد. حاول لاحقاً أو راسلنا عبر واتساب');
  }
  await env.DB.prepare(
    `INSERT INTO reviewer_requests (device, ip_hash, name, school, subjects, phone, created) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7)
     ON CONFLICT (device) DO UPDATE SET ip_hash = excluded.ip_hash, name = excluded.name, school = excluded.school,
       subjects = excluded.subjects, phone = excluded.phone, created = excluded.created`,
  )
    .bind(r.device, ip, r.name, r.school, r.subjects, r.phone, new Date().toISOString())
    .run();
  notify?.({ type: 'join', name: r.name, school: r.school, subjects: r.subjects });
  return { ok: true };
}

function parseId(value: unknown): number {
  if (!Number.isInteger(value) || (value as number) < 1) throw new ReportError(400, 'المعلم غير معروف');
  return value as number;
}

interface Reviewer {
  id: number;
  name: string;
  school: string;
  subjects: string;
  consent_at: string | null;
}

export async function requireReviewer(req: Request, env: ReportEnv): Promise<Reviewer> {
  const code = (req.headers.get('Authorization') ?? '').replace(/^Bearer /, '');
  const hash = await hashCode(code);
  const row =
    hash &&
    (await env.DB.prepare('SELECT id, name, school, subjects, consent_at FROM reviewers WHERE code_hash = ?1 AND active = 1')
      .bind(hash)
      .first<Reviewer>());
  if (!row) throw new ReportError(401, 'الرمز غير صحيح أو أُوقف. تأكد منه أو اطلب رمزاً جديداً');
  return row;
}

/** The body to send, or null when the path belongs to another part of the worker. */
export async function handleReviewers(req: Request, url: URL, env: ReportEnv, notify?: Notify): Promise<unknown> {
  const db = env.DB;
  const route = `${req.method} ${url.pathname}`;

  // ------------------------------------------------------------ students
  if (route === 'GET /reviewers') {
    const { results } = await db
      .prepare('SELECT name, school, subjects, reviewed FROM reviewers WHERE consent_at IS NOT NULL ORDER BY reviewed DESC, id')
      .all<{ subjects: string }>();
    return { reviewers: results.map((r) => ({ ...r, subjects: r.subjects.split(',') })) };
  }
  if (route === 'POST /reviewers/requests') return addRequest(req, env, notify);
  if (route === 'POST /exams/results') return addResult(await req.json(), env, (text) => isSignInCode(text, env));
  if (route === 'GET /exams/shared') return sharedExam(url.searchParams.get('code'), env);
  if (route === 'GET /exams/public') return publicExams(url.searchParams.get('subject'), env);
  if (route === 'GET /reviews') {
    const exam = url.searchParams.get('exam') ?? '';
    if (!/^[a-z0-9-]{3,64}$/.test(exam)) throw new ReportError(400, 'النموذج غير صالح');
    // A question another teacher is disputing is not shown as reviewed, and
    // nobody counts as the reviewer of a question they wrote.
    const reviews = db
      .prepare(
        `SELECT v.question, v.version, r.name FROM reviews v JOIN reviewers r ON r.id = v.reviewer
         WHERE v.exam = ?1 AND v.verdict = 'ok' AND r.consent_at IS NOT NULL
           AND NOT EXISTS (SELECT 1 FROM teacher_questions q WHERE q.exam = v.exam AND q.question = v.question
                             AND q.reviewer = v.reviewer AND q.edit_exam IS NULL)
           AND NOT EXISTS (SELECT 1 FROM reviews d WHERE d.exam = v.exam AND d.question = v.question
                             AND d.version = v.version AND d.verdict = 'change' AND d.status = 'open')
         ORDER BY v.question, v.created`,
      )
      .bind(exam)
      .all();
    const [{ results }, written] = await Promise.all([reviews, authors(exam, env)]);
    return { reviews: results, authors: written };
  }

  // ------------------------------------------------------------- teacher
  if (url.pathname.startsWith('/reviewer/')) {
    const me = await requireReviewer(req, env);
    if (route === 'GET /reviewer/me') {
      const subjects = me.subjects.split(',');
      const [reviews, reports, questions] = await Promise.all([
        db.prepare('SELECT exam, question, version, verdict, note, status FROM reviews WHERE reviewer = ?1').bind(me.id).all(),
        db
          .prepare(
            `SELECT exam, question, kind, note FROM reports WHERE status = 'open'
             AND (${subjects.map((_, i) => `exam LIKE ?${i + 1}`).join(' OR ')}) ORDER BY created DESC LIMIT ${MAX_LISTED}`,
          )
          .bind(...subjects.map((s) => `${s}-%`))
          .all(),
        myQuestions(me.id, env),
      ]);
      return {
        reviewer: { name: me.name, school: me.school, subjects, consent: me.consent_at !== null },
        reviews: reviews.results,
        reports: reports.results,
        questions,
      };
    }
    if (route === 'POST /reviewer/consent') {
      const body: any = await req.json();
      if (typeof body?.consent !== 'boolean') throw new ReportError(400, 'طلب غير صالح');
      await db
        .prepare('UPDATE reviewers SET consent_at = ?1 WHERE id = ?2')
        .bind(body.consent ? new Date().toISOString() : null, me.id)
        .run();
      return { ok: true };
    }
    if (route === 'POST /reviewer/reviews') {
      const v = parseReview(await req.json());
      if (!coversExam(me.subjects, v.exam)) throw new ReportError(403, 'هذا السؤال ليس من مبحثك');
      await db.batch([
        db
          .prepare(
            `INSERT INTO reviews (reviewer, exam, question, version, verdict, note, created) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7)
             ON CONFLICT (reviewer, exam, question) DO UPDATE SET version = excluded.version, verdict = excluded.verdict,
               note = excluded.note, created = excluded.created, status = 'open'`,
          )
          .bind(me.id, v.exam, v.question, v.version, v.verdict, v.note, new Date().toISOString()),
        db.prepare('UPDATE reviewers SET reviewed = (SELECT COUNT(*) FROM reviews WHERE reviewer = ?1) WHERE id = ?1').bind(me.id),
      ]);
      if (v.verdict === 'change') notify?.({ type: 'review', name: me.name, exam: v.exam, question: v.question, note: v.note });
      return { ok: true };
    }
    const signInCode = (text: unknown) => isSignInCode(text, env);
    if (url.pathname.startsWith('/reviewer/exams')) return handleTeacherExams(route, req, env, me, signInCode, notify);
    return handleTeacher(route, req, env, me, signInCode, notify);
  }

  // --------------------------------------------------------------- admin
  if (!url.pathname.startsWith('/admin/')) return null;
  await requireAdmin(req, env);

  if (route === 'GET /admin/reviewers') {
    const { results } = await db
      .prepare('SELECT id, name, school, subjects, phone, active, consent_at, reviewed, created FROM reviewers ORDER BY id')
      .all<{ subjects: string; active: number }>();
    return { reviewers: results.map((r) => ({ ...r, subjects: r.subjects.split(','), active: Boolean(r.active) })) };
  }
  if (route === 'POST /admin/reviewers') {
    const body: any = await req.json();
    const r = parseReviewer(body);
    if (body.id !== undefined) {
      // The teacher agreed to show a certain name and school, so changing either asks again.
      const res = await db
        .prepare(
          `UPDATE reviewers SET consent_at = CASE WHEN name = ?1 AND school = ?2 THEN consent_at END,
             name = ?1, school = ?2, subjects = ?3, active = ?4, phone = ?6 WHERE id = ?5`,
        )
        .bind(r.name, r.school, r.subjects, r.active, parseId(body.id), r.phone)
        .run();
      if (!res.meta.changes) throw new ReportError(404, 'المعلم غير موجود');
      return { id: body.id };
    }
    const code = newCode();
    const row = await db
      .prepare('INSERT INTO reviewers (name, school, subjects, code_hash, created, phone) VALUES (?1, ?2, ?3, ?4, ?5, ?6) RETURNING id')
      .bind(r.name, r.school, r.subjects, await hashCode(code), new Date().toISOString(), r.phone)
      .first<{ id: number }>();
    return { id: row!.id, code };
  }
  if (route === 'GET /admin/reviewers/requests') {
    const { results } = await db
      .prepare('SELECT id, name, school, subjects, phone, created FROM reviewer_requests ORDER BY created')
      .all<{ subjects: string }>();
    const questions = await db.prepare("SELECT COUNT(*) AS n FROM teacher_questions WHERE status = 'open'").first<number>('n');
    return { requests: results.map((r) => ({ ...r, subjects: r.subjects.split(',') })), questions, exams: await waitingExams(env) };
  }
  if (route === 'POST /admin/reviewers/requests/accept') {
    const id = parseId(((await req.json()) as any)?.id);
    const code = newCode();
    const [added] = await db.batch([
      db
        .prepare(
          `INSERT INTO reviewers (name, school, subjects, phone, code_hash, created)
           SELECT name, school, subjects, phone, ?2, ?3 FROM reviewer_requests WHERE id = ?1`,
        )
        .bind(id, await hashCode(code), new Date().toISOString()),
      db.prepare('DELETE FROM reviewer_requests WHERE id = ?1').bind(id),
    ]);
    if (!added.meta.changes) throw new ReportError(404, 'الطلب غير موجود. اضغط تحديث');
    return { code };
  }
  if (route === 'POST /admin/reviewers/requests/reject') {
    const id = parseId(((await req.json()) as any)?.id);
    await db.prepare('DELETE FROM reviewer_requests WHERE id = ?1').bind(id).run();
    return { ok: true };
  }
  if (route === 'POST /admin/reviewers/code') {
    const id = parseId(((await req.json()) as any)?.id);
    const code = newCode();
    const res = await db.prepare('UPDATE reviewers SET code_hash = ?1, active = 1 WHERE id = ?2').bind(await hashCode(code), id).run();
    if (!res.meta.changes) throw new ReportError(404, 'المعلم غير موجود');
    return { code };
  }
  if (route === 'POST /admin/reviewers/delete') {
    const id = parseId(((await req.json()) as any)?.id);
    await db.batch([
      db.prepare('DELETE FROM reviews WHERE reviewer = ?1').bind(id),
      db.prepare('DELETE FROM teacher_questions WHERE reviewer = ?1').bind(id),
      db.prepare('DELETE FROM exam_results WHERE exam IN (SELECT code FROM shared_exams WHERE reviewer = ?1)').bind(id),
      db.prepare('DELETE FROM shared_exams WHERE reviewer = ?1').bind(id),
      db.prepare('DELETE FROM extract_turns WHERE reviewer = ?1').bind(id),
      db.prepare('DELETE FROM reviewers WHERE id = ?1').bind(id),
    ]);
    return { ok: true };
  }
  if (route === 'GET /admin/reviews') {
    const { results } = await db
      .prepare(
        `SELECT v.reviewer, r.name, v.exam, v.question, v.version, v.note, v.status, v.created
         FROM reviews v JOIN reviewers r ON r.id = v.reviewer
         WHERE v.verdict = 'change' AND (v.status = 'open') = ?1 ORDER BY v.created DESC LIMIT ${MAX_LISTED}`,
      )
      .bind(url.searchParams.get('status') === 'closed' ? 0 : 1)
      .all();
    return { reviews: results };
  }
  if (route === 'POST /admin/reviews/status') {
    const body: any = await req.json();
    const t = target(body);
    if (!STATUSES.includes(body.status)) throw new ReportError(400, 'الحالة غير صالحة');
    const res = await db
      .prepare(`UPDATE reviews SET status = ?1 WHERE reviewer = ?2 AND exam = ?3 AND question = ?4 AND verdict = 'change'`)
      .bind(body.status, parseId(body.reviewer), t.exam, t.question)
      .run();
    return { updated: res.meta.changes };
  }
  if (url.pathname.startsWith('/admin/exams')) return handleAdminExams(route, req, env);
  return handleAdmin(route, req, url, env);
}
