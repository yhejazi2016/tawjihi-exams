// The admin's switch that turns the AI tutor and the concept maps off for
// every student. The app hides them, and the worker refuses the requests of
// app versions that cannot, so nothing is sent to Claude while it is off.
//
//   GET  /status              ->  {tutor}   (the app, when it opens)
//   POST /admin/tutor {on}    ->  {tutor}   (admin)

import { ReportError, requireAdmin, type ReportEnv } from './reports.ts';

const KEY = 'tutor_off';

/** On unless the admin turned it off. */
export async function tutorOn(env: ReportEnv): Promise<boolean> {
  return !(await env.DB.prepare('SELECT 1 AS off FROM settings WHERE key = ?1').bind(KEY).first());
}

export async function setTutor(body: any, env: ReportEnv) {
  if (typeof body?.on !== 'boolean') throw new ReportError(400, 'الطلب غير صالح');
  const sql = body.on ? 'DELETE FROM settings WHERE key = ?1' : `INSERT OR REPLACE INTO settings (key, value) VALUES (?1, '1')`;
  await env.DB.prepare(sql).bind(KEY).run();
  return { tutor: body.on as boolean };
}

/** The reply to the switch's own routes, or null for any other. */
export async function handleTutorSwitch(req: Request, url: URL, env: ReportEnv, fetcher: typeof fetch = fetch) {
  const route = `${req.method} ${url.pathname}`;
  if (route === 'GET /status') return { tutor: await tutorOn(env) };
  if (route === 'POST /admin/tutor') {
    await requireAdmin(req, env, fetcher);
    return setTutor(await req.json(), env);
  }
  return null;
}
