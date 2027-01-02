// The results of a teacher's exam (see shared_exams.ts). A student types their
// name before starting, and the teacher who sent the exam sees the score.
//
//   POST /exams/results {device, code, attempt, name, mcq_correct, mcq_total,
//                        written_correct, written_total, pending, section?}  ->  {recorded}  (students)
//   GET  /reviewer/exams/results?code=ABC234    ->  {results}  (the exam's teacher)
//   POST /reviewer/exams/results/move {id, section}  ->  {ok}  (the exam's teacher)
//   POST /reviewer/exams/results/delete {id}    ->  {ok}       (the exam's teacher)
//
// Only for exams sent by code: one offered to all students takes no names.
// Only the first attempt counts. It is sent again when the student marks their
// written answers; "recorded" is false for any other attempt.

import { ReportError, type ReportEnv } from './reports.ts';

export const MAX_RESULTS_PER_EXAM = 500;
export const MAX_NAME = 60;

const isCount = (v: unknown): v is number => Number.isInteger(v) && (v as number) >= 0;

export function parseResult(body: any) {
  const { device, code, attempt } = body ?? {};
  if (typeof device !== 'string' || !/^[A-Za-z0-9-]{8,64}$/.test(device)) throw new ReportError(400, 'معرّف الجهاز غير صالح');
  if (typeof code !== 'string') throw new ReportError(400, 'الاختبار غير معروف');
  if (!Number.isSafeInteger(attempt) || attempt < 0) throw new ReportError(400, 'المحاولة غير صالحة');
  const name = typeof body.name === 'string' ? body.name.replace(/[\p{Cc}\p{Cf}]/gu, ' ').replace(/\s+/g, ' ').trim() : '';
  if (name.length > MAX_NAME || (name.match(/\p{L}/gu) ?? []).length < 2) throw new ReportError(400, 'اكتب اسمك');
  const { mcq_correct, mcq_total, written_correct, written_total, pending } = body;
  const valid =
    [mcq_correct, mcq_total, written_correct, written_total, pending].every(isCount) &&
    mcq_correct <= mcq_total &&
    written_correct + pending <= written_total;
  if (!valid) throw new ReportError(400, 'النتيجة غير صالحة');
  const section = typeof body.section === 'string' ? body.section : '';
  return { device, code, attempt, name, section, mcq_correct, mcq_total, written_correct, written_total, pending };
}

export async function addResult(body: any, env: ReportEnv, isSignInCode: (text: unknown) => Promise<boolean>) {
  const r = parseResult(body);
  // Google's reviewers type the test teacher's code into every field.
  if (await isSignInCode(r.name)) throw new ReportError(400, 'اكتب اسمك');
  const exam = await env.DB.prepare(
    `SELECT json_array_length(e.questions) AS questions, e.sections,
            (SELECT COUNT(*) FROM exam_results WHERE exam = e.code AND device <> ?2) AS others
     FROM shared_exams e JOIN reviewers r ON r.id = e.reviewer WHERE e.code = ?1 AND e.audience = 'class' AND r.active = 1`,
  )
    .bind(r.code, r.device)
    .first<{ questions: number; sections: string; others: number }>();
  // Not 404: the app must tell this from a server that does not know the route yet.
  if (!exam) throw new ReportError(410, 'أوقف المعلم هذا الاختبار');
  if (r.mcq_total + r.written_total !== exam.questions) throw new ReportError(400, 'النتيجة غير صالحة');
  if (exam.others >= MAX_RESULTS_PER_EXAM) throw new ReportError(429, 'وصل هذا الاختبار إلى الحد الأقصى من النتائج');
  const section = JSON.parse(exam.sections).includes(r.section) ? r.section : '';
  // The section stays as it was: the teacher may have corrected it since.
  const res = await env.DB.prepare(
    `INSERT INTO exam_results (exam, device, attempt, name, mcq_correct, mcq_total, written_correct, written_total, pending, created, section)
     VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11)
     ON CONFLICT (exam, device) DO UPDATE SET mcq_correct = excluded.mcq_correct, mcq_total = excluded.mcq_total,
       written_correct = excluded.written_correct, written_total = excluded.written_total, pending = excluded.pending
     WHERE exam_results.attempt = excluded.attempt`,
  )
    .bind(r.code, r.device, r.attempt, r.name, r.mcq_correct, r.mcq_total, r.written_correct, r.written_total, r.pending, new Date().toISOString(), section)
    .run();
  return { recorded: Number(res.meta.changes) > 0 };
}

/** What one teacher may see or delete: the results of their own exams. */
export async function handleResults(route: string, req: Request, env: ReportEnv, me: { id: number }): Promise<unknown> {
  const db = env.DB;
  if (route === 'GET /reviewer/exams/results') {
    const code = new URL(req.url).searchParams.get('code') ?? '';
    const own = await db.prepare('SELECT 1 FROM shared_exams WHERE code = ?1 AND reviewer = ?2').bind(code, me.id).first();
    if (!own) throw new ReportError(404, 'الاختبار غير موجود');
    const { results } = await db
      .prepare(
        `SELECT id, name, section, mcq_correct, mcq_total, written_correct, written_total, pending, created
         FROM exam_results WHERE exam = ?1 ORDER BY created DESC, id DESC`,
      )
      .bind(code)
      .all();
    return { results };
  }
  if (route === 'POST /reviewer/exams/results/move') {
    const { id, section }: any = (await req.json()) ?? {};
    if (!Number.isInteger(id) || typeof section !== 'string') throw new ReportError(400, 'النتيجة غير معروفة');
    const sections = await db
      .prepare('SELECT e.sections FROM exam_results x JOIN shared_exams e ON e.code = x.exam WHERE x.id = ?1 AND e.reviewer = ?2')
      .bind(id, me.id)
      .first<string>('sections');
    if (!sections) throw new ReportError(404, 'النتيجة غير موجودة');
    if (!JSON.parse(sections).includes(section)) throw new ReportError(400, 'هذه الشعبة ليست في الاختبار');
    await db.prepare('UPDATE exam_results SET section = ?1 WHERE id = ?2').bind(section, id).run();
    return { ok: true };
  }
  if (route === 'POST /reviewer/exams/results/delete') {
    const id = ((await req.json()) as any)?.id;
    if (!Number.isInteger(id)) throw new ReportError(400, 'النتيجة غير معروفة');
    await db
      .prepare('DELETE FROM exam_results WHERE id = ?1 AND exam IN (SELECT code FROM shared_exams WHERE reviewer = ?2)')
      .bind(id, me.id)
      .run();
    return { ok: true };
  }
  return null;
}
