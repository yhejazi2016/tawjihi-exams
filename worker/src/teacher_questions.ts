// Questions teachers write for their own subject, and their corrections to
// questions already in the app. Called from reviewers.ts,
// which has already checked who is asking.
//
//   POST /reviewer/questions {id?, subject, unit?, type, text, options?, answer?,
//                             model_answer?, explanation?, image?, edit?, from_file?}  ->  {id}  (teacher)
//   POST /reviewer/questions/delete {id}                            ->  {ok}      (teacher)
//
//   GET  /admin/questions?status=open|closed                        ->  {questions} (admin)
//   GET  /admin/questions/image?id=5                                ->  {image}   (admin)
//   POST /admin/questions/published {items: [{id, exam, question, version?}]}  ->  {ok}  (admin)
//   POST /admin/questions/return {id, note}                         ->  {ok}      (admin)
//
// `edit` is {exam, question, version} of the question being corrected.
// `from_file` marks a question read out of a file (extract.ts): many arrive
// together, so only the first of them alerts the admin.
// Students never read this table: the admin panel publishes a question by
// committing it to an exam file (admin/src/teacher_sets.js).

import { ReportError, target, type ReportEnv } from './reports.ts';
import type { Notify } from './telegram.ts';

export const MAX_TEXT = 3000;
export const MAX_SOLUTION = 5000;
export const MAX_OPTION = 500;
/** Base64 characters, about 1 MB of picture. A D1 row holds 2 MB at most. */
export const MAX_IMAGE = 1_400_000;
/** Per teacher, counting only what is not published yet. */
export const MAX_UNPUBLISHED = 200;
const MAX_LISTED = 200;
/** Questions from files within this time of the teacher's last one do not alert again. */
const QUIET_MS = 60 * 60_000;

const FIELDS = `q.id, q.subject, q.unit, q.type, q.text, q.options, q.answer, q.model_answer, q.explanation,
  q.image IS NOT NULL AS has_image, q.status, q.note, q.exam, q.question, q.created,
  q.edit_exam, q.edit_question, q.edit_version, q.image_removed`;

/** Trimmed, and refused rather than cut when too long: half a question is wrong. */
function field(value: unknown, max: number, name: string): string {
  const s = typeof value === 'string' ? value.trim() : '';
  if (s.length > max) throw new ReportError(400, `${name} أطول من ${max} حرف`);
  return s;
}

/** Type of a base64 picture from its first bytes, or null when it is not one. */
export function imageType(base64: string): string | null {
  if (!/^[A-Za-z0-9+/]+={0,2}$/.test(base64)) return null;
  if (base64.startsWith('/9j/')) return 'image/jpeg';
  if (base64.startsWith('iVBORw0KGgo')) return 'image/png';
  if (base64.startsWith('UklGR') && base64.length > 16 && atob(base64.slice(0, 16)).slice(8) === 'WEBP') return 'image/webp';
  return null;
}

export function parseId(value: unknown): number {
  if (!Number.isInteger(value) || (value as number) < 1) throw new ReportError(400, 'السؤال غير معروف');
  return value as number;
}

/** `image` is undefined to keep the earlier picture and null to remove it. */
export function parseQuestion(body: any) {
  const subject = body?.subject;
  if (typeof subject !== 'string' || !/^[a-z]{2,32}$/.test(subject)) throw new ReportError(400, 'اختر المبحث');
  if (body.type !== 'mcq' && body.type !== 'written') throw new ReportError(400, 'نوع السؤال غير صالح');
  const written = body.type === 'written';
  const text = field(body.text, MAX_TEXT, 'نص السؤال');
  if (!text) throw new ReportError(400, 'اكتب نص السؤال');

  let options: string[] = [];
  let answer = 1;
  if (!written) {
    if (!Array.isArray(body.options) || body.options.length < 2 || body.options.length > 6) {
      throw new ReportError(400, 'يحتاج السؤال من خيارين إلى ستة خيارات');
    }
    options = body.options.map((o: unknown) => field(o, MAX_OPTION, 'الخيار'));
    if (options.some((o) => !o)) throw new ReportError(400, 'يوجد خيار فارغ');
    if (new Set(options).size < options.length) throw new ReportError(400, 'يوجد خياران متطابقان');
    answer = body.answer;
    if (!Number.isInteger(answer) || answer < 0 || answer >= options.length) throw new ReportError(400, 'حدد الإجابة الصحيحة');
  }
  const model_answer = written ? field(body.model_answer, MAX_SOLUTION, 'الحل النموذجي') : '';
  if (written && !model_answer) throw new ReportError(400, 'اكتب الحل النموذجي');

  let image: string | null | undefined = body.image === undefined ? undefined : null;
  if (typeof body.image === 'string') {
    if (body.image.length > MAX_IMAGE) throw new ReportError(413, 'الصورة كبيرة. اختر صورة أصغر');
    if (!imageType(body.image)) throw new ReportError(400, 'الملف ليس صورة صالحة');
    image = body.image;
  }
  let edit = null;
  if (body.edit) {
    edit = { ...target(body.edit), version: body.edit.version as string };
    if (typeof edit.version !== 'string' || !/^[0-9a-f]{16}$/.test(edit.version)) throw new ReportError(400, 'نسخة السؤال غير صالحة');
    if (edit.exam.split('-')[0] !== subject) throw new ReportError(400, 'السؤال ليس من هذا المبحث');
  }
  return {
    subject,
    unit: field(body.unit, 80, 'اسم الوحدة').replace(/\s+/g, ' '),
    type: body.type as 'mcq' | 'written',
    text,
    options,
    answer,
    model_answer,
    explanation: field(body.explanation, MAX_SOLUTION, 'الشرح'),
    image,
    edit,
  };
}

function toJson(row: any) {
  return { ...row, options: JSON.parse(row.options), has_image: Boolean(row.has_image), image_removed: Boolean(row.image_removed) };
}

/** The teacher's own questions, newest first, for their page. */
export async function myQuestions(reviewer: number, env: Pick<ReportEnv, 'DB'>) {
  const { results } = await env.DB.prepare(`SELECT ${FIELDS} FROM teacher_questions q WHERE q.reviewer = ?1 ORDER BY q.created DESC`)
    .bind(reviewer)
    .all();
  return results.map(toJson);
}

/** Who wrote the questions of an exam, only for teachers who agreed to show their name. */
export async function authors(exam: string, env: Pick<ReportEnv, 'DB'>) {
  const { results } = await env.DB.prepare(
    `SELECT q.question, r.name FROM teacher_questions q JOIN reviewers r ON r.id = q.reviewer
     WHERE q.exam = ?1 AND q.status = 'published' AND q.edit_exam IS NULL AND r.consent_at IS NOT NULL ORDER BY q.question`,
  )
    .bind(exam)
    .all();
  return results;
}

export async function handleTeacher(
  route: string,
  req: Request,
  env: ReportEnv,
  me: { id: number; name: string; subjects: string },
  isSignInCode: (text: unknown) => Promise<boolean>,
  notify?: Notify,
): Promise<unknown> {
  const db = env.DB;
  if (route === 'POST /reviewer/questions') {
    const body: any = await req.json();
    const q = parseQuestion(body);
    if (!me.subjects.split(',').includes(q.subject)) throw new ReportError(403, 'هذا المبحث ليس من مباحثك');
    // Google Play's automatic review types the sign-in code into every field.
    if (await isSignInCode(q.text)) throw new ReportError(400, 'اكتب نص السؤال');
    const now = new Date().toISOString();
    const values = [q.subject, q.unit, q.type, q.text, JSON.stringify(q.options), q.answer, q.model_answer, q.explanation, now];
    const removed = q.image === null ? 1 : 0;
    const alert = () => notify?.({ type: 'question', name: me.name, subject: q.subject, text: q.text, edit: q.edit !== null });

    // Correcting the same question again replaces the correction still waiting,
    // with its picture: the teacher started again from the question in the app.
    const waitingEdit =
      body.id === undefined && q.edit
        ? await db
            .prepare(
              "SELECT id FROM teacher_questions WHERE reviewer = ?1 AND edit_exam = ?2 AND edit_question = ?3 AND status <> 'published'",
            )
            .bind(me.id, q.edit.exam, q.edit.question)
            .first<number>('id')
        : null;
    if (body.id !== undefined || waitingEdit) {
      const id = parseId(waitingEdit ?? body.id);
      const before = await db
        .prepare('SELECT status FROM teacher_questions WHERE id = ?1 AND reviewer = ?2')
        .bind(id, me.id)
        .first<string>('status');
      const res = await db
        .prepare(
          `UPDATE teacher_questions SET subject = ?1, unit = ?2, type = ?3, text = ?4, options = ?5, answer = ?6,
             model_answer = ?7, explanation = ?8, created = ?9, image = CASE WHEN ?10 THEN image ELSE ?11 END,
             image_removed = CASE WHEN ?10 THEN image_removed ELSE ?14 END,
             edit_version = COALESCE(?15, edit_version),
             status = 'open', note = ''
           WHERE id = ?12 AND reviewer = ?13 AND status <> 'published'`,
        )
        .bind(...values, q.image === undefined && !waitingEdit ? 1 : 0, q.image ?? null, id, me.id, removed, q.edit?.version ?? null)
        .run();
      if (!res.meta.changes) throw new ReportError(409, 'نُشر هذا السؤال أو حُذف، فلا يمكن تعديله من هنا');
      if (before === 'returned') alert();
      return { id };
    }
    const waiting = await db
      .prepare("SELECT COUNT(*) AS n FROM teacher_questions WHERE reviewer = ?1 AND status <> 'published'")
      .bind(me.id)
      .first<number>('n');
    if (waiting! >= MAX_UNPUBLISHED) {
      throw new ReportError(429, `لديك ${MAX_UNPUBLISHED} سؤالاً لم تُنشر بعد. انتظر مراجعتها ثم أضف غيرها`);
    }
    const quiet =
      body.from_file === true &&
      (await db
        .prepare('SELECT 1 FROM teacher_questions WHERE reviewer = ?1 AND created >= ?2')
        .bind(me.id, new Date(Date.now() - QUIET_MS).toISOString())
        .first()) !== null;
    const id = await db
      .prepare(
        `INSERT INTO teacher_questions (subject, unit, type, text, options, answer, model_answer, explanation, created, image, reviewer,
           image_removed, edit_exam, edit_question, edit_version)
         VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?12, ?13, ?14, ?15) RETURNING id`,
      )
      .bind(...values, q.image ?? null, me.id, removed, q.edit?.exam ?? null, q.edit?.question ?? null, q.edit?.version ?? null)
      .first<number>('id');
    if (!quiet) alert();
    return { id };
  }
  if (route === 'POST /reviewer/questions/delete') {
    const id = parseId(((await req.json()) as any)?.id);
    const res = await db
      .prepare("DELETE FROM teacher_questions WHERE id = ?1 AND reviewer = ?2 AND status <> 'published'")
      .bind(id, me.id)
      .run();
    if (!res.meta.changes) throw new ReportError(409, 'نُشر هذا السؤال أو حُذف من قبل');
    return { ok: true };
  }
  return null;
}

export async function handleAdmin(route: string, req: Request, url: URL, env: ReportEnv): Promise<unknown> {
  const db = env.DB;
  if (route === 'GET /admin/questions') {
    const closed = url.searchParams.get('status') === 'closed';
    const { results } = await db
      .prepare(
        `SELECT ${FIELDS}, r.name FROM teacher_questions q JOIN reviewers r ON r.id = q.reviewer
         WHERE (q.status = 'open') = ?1 ORDER BY q.created ${closed ? 'DESC' : ''} LIMIT ${MAX_LISTED}`,
      )
      .bind(closed ? 0 : 1)
      .all();
    return { questions: results.map(toJson) };
  }
  if (route === 'GET /admin/questions/image') {
    const image = await db
      .prepare('SELECT image FROM teacher_questions WHERE id = ?1')
      .bind(parseId(Number(url.searchParams.get('id'))))
      .first<string>('image');
    if (!image) throw new ReportError(404, 'لا توجد صورة لهذا السؤال');
    return { image: `data:${imageType(image)};base64,${image}` };
  }
  if (route === 'POST /admin/questions/published') {
    const body: any = await req.json();
    if (!Array.isArray(body?.items) || !body.items.length || body.items.length > MAX_LISTED) throw new ReportError(400, 'طلب غير صالح');
    const now = new Date().toISOString();
    await db.batch(
      body.items.flatMap((item: any) => {
        const t = target(item);
        const id = parseId(item.id);
        const publish = db
          .prepare("UPDATE teacher_questions SET status = 'published', exam = ?1, question = ?2, note = '', image = NULL WHERE id = ?3")
          .bind(t.exam, t.question, id);
        if (typeof item.version !== 'string' || !/^[0-9a-f]{16}$/.test(item.version)) return [publish];
        // The teacher wrote the corrected text, so it does not come back to them for review.
        const review = db
          .prepare(
            `INSERT INTO reviews (reviewer, exam, question, version, verdict, note, created)
             SELECT reviewer, ?1, ?2, ?3, 'ok', '', ?4 FROM teacher_questions WHERE id = ?5 AND edit_exam = ?1 AND edit_question = ?2
             ON CONFLICT (reviewer, exam, question) DO UPDATE SET version = excluded.version, verdict = 'ok',
               note = '', created = excluded.created, status = 'open'`,
          )
          .bind(t.exam, t.question, item.version, now, id);
        const count = db
          .prepare(
            `UPDATE reviewers SET reviewed = (SELECT COUNT(*) FROM reviews WHERE reviewer = reviewers.id)
             WHERE id = (SELECT reviewer FROM teacher_questions WHERE id = ?1)`,
          )
          .bind(id);
        return [publish, review, count];
      }),
    );
    return { ok: true };
  }
  if (route === 'POST /admin/questions/return') {
    const body: any = await req.json();
    const note = field(body?.note, 1000, 'السبب');
    if (!note) throw new ReportError(400, 'اكتب السبب ليعرف المعلم ما المطلوب');
    const res = await db
      .prepare("UPDATE teacher_questions SET status = 'returned', note = ?1 WHERE id = ?2 AND status = 'open'")
      .bind(note, parseId(body.id))
      .run();
    if (!res.meta.changes) throw new ReportError(404, 'السؤال غير موجود. اضغط تحديث');
    return { ok: true };
  }
  return null;
}
