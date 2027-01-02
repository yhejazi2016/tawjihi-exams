// Exams a teacher puts together from the bank, either for their own students,
// who get a link or a code, or for all students of some streams, who find the
// exam in its subject once the admin publishes it. Called from reviewers.ts.
//
//   GET  /exams/shared?code=ABC234                              ->  {exam}   (students)
//   GET  /exams/public?subject=math                             ->  {exams}  (students)
//   GET  /reviewer/exams                                        ->  {exams}  (teacher)
//   POST /reviewer/exams {subject, title, duration, questions,
//                         audience?, branches?, region?,
//                         sections?, bubble?}                   ->  {exam}   (teacher)
//   GET  /reviewer/exams/sections                               ->  {sections}  (teacher)
//   POST /reviewer/exams/sections {sections}                    ->  {sections}  (teacher)
//   POST /reviewer/exams/delete {code}                          ->  {ok}     (teacher)
//   GET  /admin/exams                                           ->  {exams}  (admin)
//   POST /admin/exams/publish {codes}                           ->  {published}  (admin)
//   POST /admin/exams/return {code, note}                       ->  {ok}     (admin)
//
// An exam cannot be edited: whoever opens the code, now or later, gets the
// same questions in the same order. Students' results are in exam_results.ts.

import { handleResults } from './exam_results.ts';
import { ReportError, type ReportEnv } from './reports.ts';
import type { Notify } from './telegram.ts';

export const MAX_QUESTIONS = 50;
export const MAX_TITLE = 80;
const MAX_PER_TEACHER = 100;
const MAX_LISTED = 200;
const MAX_NOTE = 1000;
const MAX_SECTIONS = 20;
const MAX_SECTION = 30;
// The alphabet of the sign-in codes; the shorter length tells the two apart.
const CODE_CHARS = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
const CODE = new RegExp(`^[${CODE_CHARS}]{6}$`);

const newCode = () => Array.from(crypto.getRandomValues(new Uint8Array(6)), (b) => CODE_CHARS[b % 32]).join('');

export function parseSharedExam(body: any) {
  const { subject, duration, questions } = body ?? {};
  if (typeof subject !== 'string' || !/^[a-z]{2,32}$/.test(subject)) throw new ReportError(400, 'اختر المبحث');
  const title = typeof body.title === 'string' ? body.title.replace(/\s+/g, ' ').trim() : '';
  if (!title) throw new ReportError(400, 'اكتب اسم الاختبار');
  if (title.length > MAX_TITLE) throw new ReportError(400, `اسم الاختبار أطول من ${MAX_TITLE} حرفاً`);
  if (!Number.isInteger(duration) || duration < 5 || duration > 300) throw new ReportError(400, 'وقت الاختبار غير صالح');
  if (!Array.isArray(questions) || !questions.length || questions.length > MAX_QUESTIONS) {
    throw new ReportError(400, `اختر من سؤال واحد إلى ${MAX_QUESTIONS} سؤالاً`);
  }
  // Exam ids start with their subject id.
  const valid = (q: unknown) => typeof q === 'string' && /^[a-z0-9-]{3,64}#\d{1,3}$/.test(q) && q.split('-')[0] === subject;
  if (!questions.every(valid) || new Set(questions).size < questions.length) throw new ReportError(400, 'أسئلة الاختبار غير صالحة');
  const audience = parseAudience(body);
  // One for all students takes no names, so it has no sections either.
  const sections = audience.audience === 'class' ? parseSections(body.sections ?? []) : [];
  return { subject, title, duration: duration as number, questions: questions as string[], ...audience, sections, bubble: body.bubble === true };
}

/** Names of sections or groups, tidied. Students read them. */
export function parseSections(value: unknown): string[] {
  if (!Array.isArray(value) || value.length > MAX_SECTIONS) throw new ReportError(400, `الحد الأقصى ${MAX_SECTIONS} شعبة`);
  const names = value.map((s) => (typeof s === 'string' ? s.replace(/[\p{Cc}\p{Cf}]/gu, ' ').replace(/\s+/g, ' ').trim() : ''));
  if (names.some((s) => !s)) throw new ReportError(400, 'اكتب اسم الشعبة');
  if (names.some((s) => s.length > MAX_SECTION)) throw new ReportError(400, `اسم الشعبة أطول من ${MAX_SECTION} حرفاً`);
  if (new Set(names).size < names.length) throw new ReportError(400, 'يوجد شعبتان بالاسم نفسه');
  return names;
}

/** Versions of the app from before this choice send none: a class exam. */
function parseAudience(body: any) {
  const { audience = 'class', branches, region = '' } = body;
  if (audience === 'class') return { audience: 'class' as const, branches: [] as string[], region: '' };
  if (audience !== 'all') throw new ReportError(400, 'حدد من يرى الاختبار');
  const valid = (b: unknown) => typeof b === 'string' && /^[a-z]{2,32}$/.test(b);
  if (!Array.isArray(branches) || !branches.length || branches.length > 20 || !branches.every(valid)) {
    throw new ReportError(400, 'اختر فرعاً واحداً على الأقل');
  }
  if (region !== '' && region !== 'gaza' && region !== 'westbank') throw new ReportError(400, 'المنطقة غير صالحة');
  return { audience: 'all' as const, branches: [...new Set<string>(branches)], region: region as string };
}

const FIELDS = 'e.code, e.subject, e.title, e.duration, e.questions, e.created, e.audience, e.branches, e.region, e.status, e.note, e.sections, e.bubble';
const toJson = (row: any) => ({
  ...row,
  questions: JSON.parse(row.questions),
  branches: row.branches ? row.branches.split(',') : [],
  sections: JSON.parse(row.sections ?? '[]'),
  bubble: !!row.bubble, // answered on a sheet of circles
});

/** Stops working when the teacher deletes the exam or the admin stops the teacher. */
export async function sharedExam(code: string | null, env: Pick<ReportEnv, 'DB'>) {
  const row =
    code && CODE.test(code)
      ? await env.DB.prepare(
          `SELECT ${FIELDS} FROM shared_exams e JOIN reviewers r ON r.id = e.reviewer WHERE e.code = ?1 AND r.active = 1`,
        )
          .bind(code)
          .first()
      : null;
  if (!row) throw new ReportError(404, 'لا يوجد اختبار بهذا الرمز. تأكد منه، أو اطلب الرابط من معلمك مجدداً');
  // A code of these is only in the hands of a teacher with an older version of the app.
  if (row.audience === 'all') throw new ReportError(404, 'هذا الاختبار لكل الطلاب، ولا يُفتح بالرمز. تجده بعد نشره في مادته تحت «من المعلمين»');
  return { exam: toJson(row) };
}

/** Exams for all students, newest first. The app keeps those of the student's
 * stream and region, so the server is not told which they are. */
export async function publicExams(subject: string | null, env: Pick<ReportEnv, 'DB'>) {
  if (!subject || !/^[a-z]{2,32}$/.test(subject)) throw new ReportError(400, 'المبحث غير صالح');
  const { results } = await env.DB.prepare(
    `SELECT e.code, e.subject, e.title, e.duration, e.questions, e.created, e.audience, e.branches, e.region, e.bubble
     FROM shared_exams e JOIN reviewers r ON r.id = e.reviewer
     WHERE e.audience = 'all' AND e.status = 'published' AND e.subject = ?1 AND r.active = 1
     ORDER BY e.created DESC LIMIT ${MAX_LISTED}`,
  )
    .bind(subject)
    .all();
  return { exams: results.map(toJson) };
}

/** How many exams for all students wait for the admin. */
export const waitingExams = (env: Pick<ReportEnv, 'DB'>) =>
  env.DB.prepare("SELECT COUNT(*) AS n FROM shared_exams WHERE audience = 'all' AND status = 'open'").first<number>('n');

/** The caller has checked that the admin is asking. */
export async function handleAdminExams(route: string, req: Request, env: Pick<ReportEnv, 'DB'>): Promise<unknown> {
  const db = env.DB;
  if (route === 'GET /admin/exams') {
    const { results } = await db
      .prepare(
        `SELECT ${FIELDS}, r.name FROM shared_exams e JOIN reviewers r ON r.id = e.reviewer
         WHERE e.audience = 'all' ORDER BY e.status <> 'open', e.created DESC LIMIT ${MAX_LISTED}`,
      )
      .all();
    return { exams: results.map(toJson) };
  }
  if (route === 'POST /admin/exams/publish') {
    const codes = ((await req.json()) as any)?.codes;
    if (!Array.isArray(codes) || !codes.length || codes.length > MAX_LISTED || !codes.every((c) => typeof c === 'string' && CODE.test(c))) {
      throw new ReportError(400, 'طلب غير صالح');
    }
    const done = await db.batch(
      codes.map((c) =>
        db.prepare("UPDATE shared_exams SET status = 'published', note = '' WHERE code = ?1 AND audience = 'all' AND status <> 'published'").bind(c),
      ),
    );
    return { published: done.reduce((n, r) => n + r.meta.changes, 0) };
  }
  if (route === 'POST /admin/exams/return') {
    // Also takes back an exam that is already published.
    const body: any = await req.json();
    const note = typeof body?.note === 'string' ? body.note.trim() : '';
    if (!note) throw new ReportError(400, 'اكتب السبب ليعرف المعلم ما المطلوب');
    if (note.length > MAX_NOTE) throw new ReportError(400, `السبب أطول من ${MAX_NOTE} حرف`);
    if (typeof body.code !== 'string') throw new ReportError(400, 'الاختبار غير معروف');
    const res = await db
      .prepare("UPDATE shared_exams SET status = 'returned', note = ?1 WHERE code = ?2 AND audience = 'all'")
      .bind(note, body.code)
      .run();
    if (!res.meta.changes) throw new ReportError(404, 'الاختبار غير موجود، وربما حذفه المعلم. اضغط تحديث');
    return { ok: true };
  }
  return null;
}

export async function handleTeacherExams(
  route: string,
  req: Request,
  env: ReportEnv,
  me: { id: number; name: string; subjects: string },
  isSignInCode: (text: unknown) => Promise<boolean>,
  notify?: Notify,
): Promise<unknown> {
  const db = env.DB;
  if (route === 'GET /reviewer/exams') {
    const { results } = await db
      .prepare(`SELECT ${FIELDS}, (SELECT COUNT(*) FROM exam_results WHERE exam = e.code) AS results
         FROM shared_exams e WHERE e.reviewer = ?1 ORDER BY e.created DESC`)
      .bind(me.id)
      .all();
    return { exams: results.map(toJson) };
  }
  if (route === 'POST /reviewer/exams') {
    const e = parseSharedExam(await req.json());
    if (!me.subjects.split(',').includes(e.subject)) throw new ReportError(403, 'هذا المبحث ليس من مباحثك');
    // The title goes to students, and the sign-in code must not.
    if (await isSignInCode(e.title)) throw new ReportError(400, 'اكتب اسم الاختبار');
    for (const s of e.sections) if (await isSignInCode(s)) throw new ReportError(400, 'اكتب اسم الشعبة');
    const count = await db.prepare('SELECT COUNT(*) AS n FROM shared_exams WHERE reviewer = ?1').bind(me.id).first<number>('n');
    if (count! >= MAX_PER_TEACHER) throw new ReportError(429, `لديك ${MAX_PER_TEACHER} اختبار. احذف اختباراً قديماً ثم أضف غيره`);
    const created = new Date().toISOString();
    const status = e.audience === 'all' ? 'open' : 'published';
    for (let attempt = 0; attempt < 5; attempt++) {
      const code = newCode();
      const res = await db
        .prepare(
          `INSERT INTO shared_exams (code, reviewer, subject, title, duration, questions, created, audience, branches, region, status, sections, bubble)
           VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?12, ?13) ON CONFLICT (code) DO NOTHING`,
        )
        .bind(code, me.id, e.subject, e.title, e.duration, JSON.stringify(e.questions), created, e.audience, e.branches.join(','), e.region, status, JSON.stringify(e.sections), e.bubble ? 1 : 0)
        .run();
      if (!res.meta.changes) continue;
      if (e.audience === 'all') notify?.({ type: 'exam', name: me.name, subject: e.subject, title: e.title, count: e.questions.length });
      return { exam: { code, ...e, created, status, note: '' } };
    }
    throw new ReportError(503, 'تعذّر إنشاء الرمز. حاول مجدداً');
  }
  if (route === 'GET /reviewer/exams/sections') {
    return { sections: JSON.parse((await db.prepare('SELECT sections FROM reviewers WHERE id = ?1').bind(me.id).first<string>('sections'))!) };
  }
  if (route === 'POST /reviewer/exams/sections') {
    const sections = parseSections(((await req.json()) as any)?.sections);
    for (const s of sections) if (await isSignInCode(s)) throw new ReportError(400, 'اكتب اسم الشعبة');
    await db.prepare('UPDATE reviewers SET sections = ?1 WHERE id = ?2').bind(JSON.stringify(sections), me.id).run();
    return { sections };
  }
  if (route === 'POST /reviewer/exams/delete') {
    const code = ((await req.json()) as any)?.code;
    if (typeof code !== 'string') throw new ReportError(400, 'الاختبار غير معروف');
    await db.batch([
      db
        .prepare('DELETE FROM exam_results WHERE exam IN (SELECT code FROM shared_exams WHERE code = ?1 AND reviewer = ?2)')
        .bind(code, me.id),
      db.prepare('DELETE FROM shared_exams WHERE code = ?1 AND reviewer = ?2').bind(code, me.id),
    ]);
    return { ok: true };
  }
  return handleResults(route, req, env, me);
}
