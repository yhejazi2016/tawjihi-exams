// Exams a teacher puts together from the bank and sends to their students as
// a link or a code. Called from reviewers.ts.
//
//   GET  /exams/shared?code=ABC234                              ->  {exam}   (students)
//   GET  /reviewer/exams                                        ->  {exams}  (teacher)
//   POST /reviewer/exams {subject, title, duration, questions}  ->  {exam}   (teacher)
//   POST /reviewer/exams/delete {code}                          ->  {ok}     (teacher)
//
// An exam cannot be edited: whoever opens the code, now or later, gets the
// same questions in the same order. Students' results are in exam_results.ts.

import { handleResults } from './exam_results.ts';
import { ReportError, type ReportEnv } from './reports.ts';

export const MAX_QUESTIONS = 50;
export const MAX_TITLE = 80;
const MAX_PER_TEACHER = 100;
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
  return { subject, title, duration: duration as number, questions: questions as string[] };
}

const FIELDS = 'e.code, e.subject, e.title, e.duration, e.questions, e.created';
const toJson = (row: any) => ({ ...row, questions: JSON.parse(row.questions) });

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
  return { exam: toJson(row) };
}

export async function handleTeacherExams(
  route: string,
  req: Request,
  env: ReportEnv,
  me: { id: number; subjects: string },
  isSignInCode: (text: unknown) => Promise<boolean>,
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
    const count = await db.prepare('SELECT COUNT(*) AS n FROM shared_exams WHERE reviewer = ?1').bind(me.id).first<number>('n');
    if (count! >= MAX_PER_TEACHER) throw new ReportError(429, `لديك ${MAX_PER_TEACHER} اختبار. احذف اختباراً قديماً ثم أضف غيره`);
    const created = new Date().toISOString();
    for (let attempt = 0; attempt < 5; attempt++) {
      const code = newCode();
      const res = await db
        .prepare(
          `INSERT INTO shared_exams (code, reviewer, subject, title, duration, questions, created)
           VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7) ON CONFLICT (code) DO NOTHING`,
        )
        .bind(code, me.id, e.subject, e.title, e.duration, JSON.stringify(e.questions), created)
        .run();
      if (res.meta.changes) return { exam: { code, ...e, created } };
    }
    throw new ReportError(503, 'تعذّر إنشاء الرمز. حاول مجدداً');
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
