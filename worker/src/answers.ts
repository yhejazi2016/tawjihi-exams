// Anonymous totals of right and wrong answers, for the admin's page of the
// questions and units students miss most.
//
//   POST /answers {answers: [[exam, question, 1|0], ...]}  ->  {ok}        (students)
//   GET  /answers                                          ->  {answers}   (admin)
//
// The app sends each question once per device, in batches, with no device id.
// Only the totals are stored.

import { ReportError, target, type ReportEnv } from './reports.ts';

export const MAX_BATCH = 300;
/** The free plan allows 100,000 row writes a day, shared with the tutor. */
export const MAX_ANSWERS_PER_DAY = 60000;

export function parseAnswers(body: any): [string, number, 0 | 1][] {
  const list = body?.answers;
  if (!Array.isArray(list) || !list.length || list.length > MAX_BATCH) throw new ReportError(400, 'الإجابات غير صالحة');
  return list.map((a) => {
    const { exam, question } = target({ exam: a?.[0], question: a?.[1] });
    if (a[2] !== 0 && a[2] !== 1) throw new ReportError(400, 'الإجابات غير صالحة');
    return [exam, question, a[2]];
  });
}

export async function addAnswers(body: any, env: ReportEnv) {
  const answers = parseAnswers(body);
  const day = new Date().toISOString().slice(0, 10);
  const row = await env.DB.prepare('SELECT answers FROM answer_days WHERE day = ?1').bind(day).first<{ answers: number }>();
  if ((row?.answers ?? 0) + answers.length > MAX_ANSWERS_PER_DAY) throw new ReportError(429, 'الخادم مشغول اليوم');
  await env.DB.batch([
    env.DB.prepare(
      `INSERT INTO answer_stats (exam, question, correct, wrong)
       SELECT json_extract(value, '$[0]'), json_extract(value, '$[1]'),
              json_extract(value, '$[2]'), 1 - json_extract(value, '$[2]')
       FROM json_each(?1) WHERE true
       ON CONFLICT (exam, question) DO UPDATE SET
         correct = correct + excluded.correct, wrong = wrong + excluded.wrong`,
    ).bind(JSON.stringify(answers)),
    env.DB.prepare(
      `INSERT INTO answer_days (day, answers) VALUES (?1, ?2)
       ON CONFLICT (day) DO UPDATE SET answers = answers + excluded.answers`,
    ).bind(day, answers.length),
  ]);
  return { ok: true };
}

export async function listAnswers(env: ReportEnv) {
  const { results } = await env.DB.prepare('SELECT exam, question, correct, wrong FROM answer_stats').all();
  return { answers: results };
}
