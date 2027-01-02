// Telegram alerts to the admin: a teacher asks to join, a student reports a
// mistake or flags a reply of the AI tutor, a teacher asks for a change in a
// question, writes a new one or offers an exam to all students, or the AI tutor stops or comes back (see outage.ts).
//
//   GET  /admin/telegram                  ->  {configured, bot?, linked?}
//   POST /admin/telegram/link {code}      ->  {ok}   (after the admin sent the code to the bot)
//   POST /admin/telegram/test             ->  {ok}
//   POST /admin/telegram/unlink           ->  {ok}
//
// The bot's token is the secret TELEGRAM_BOT_TOKEN. Anyone can write to a bot,
// so the chat is linked only when it sent the random code the panel shows.
// Teachers' phone numbers are never sent to Telegram.

import { ReportError, requireAdmin, type ReportEnv } from './reports.ts';

export interface TelegramEnv extends ReportEnv {
  /** Empty until the owner adds it to the GitHub secrets. */
  TELEGRAM_BOT_TOKEN?: string;
  /** Only for local tests against a mock server. */
  TELEGRAM_API?: string;
  ADMIN_URL: string;
}

export type Alert =
  | { type: 'report'; exam: string; question: number; kind: string; note: string }
  | { type: 'ai'; kind: string; note: string }
  | { type: 'join'; name: string; school: string; subjects: string }
  | { type: 'review'; name: string; exam: string; question: number; note: string }
  | { type: 'question'; name: string; subject: string; text: string; edit: boolean }
  | { type: 'exam'; name: string; subject: string; title: string; count: number }
  | { type: 'tutor'; state: 'down'; cause: keyof typeof CAUSES; detail: string; since: string; reminder: boolean }
  | { type: 'tutor'; state: 'up'; since: string };

export type Notify = (alert: Alert) => void;

export const MAX_ALERTS_PER_DAY = 50; // of each type
const TABS = { report: 'reports', ai: 'reports', join: 'reviewers', review: 'reviewers', question: 'reviewers', exam: 'reviewers', tutor: 'settings' } as const;
const KINDS: Record<string, string> = {
  answer: 'الإجابة المعتمدة خاطئة',
  solution: 'خطأ في الحل أو الشرح',
  text: 'خطأ في نص السؤال أو الخيارات',
  image: 'الصورة ناقصة أو غير واضحة',
  other: 'خطأ آخر',
};

const AI_KINDS: Record<string, string> = {
  offensive: 'رد مسيء أو غير لائق',
  wrong: 'معلومة خاطئة',
  other: 'سبب آخر',
};

/** Why the tutor stopped, what to do about it, and where. */
const CAUSES = {
  billing: {
    why: 'نفد رصيد Claude API أو بلغتَ حد الإنفاق.',
    fix: 'اشحن الرصيد أو ارفع الحد، ويعود المعلم وحده.',
    button: { text: 'فتح صفحة الفوترة', url: 'https://platform.claude.com/settings/billing' },
  },
  key: {
    why: 'مفتاح Claude API مرفوض: أُلغي أو انتهى، أو الحساب موقوف.',
    fix: 'أنشئ مفتاحاً جديداً، وضعه في أسرار GitHub باسم ANTHROPIC_API_KEY، ثم شغّل Deploy AI tutor.',
    button: { text: 'فتح صفحة المفاتيح', url: 'https://platform.claude.com/settings/keys' },
  },
  model: {
    why: 'نموذج Claude المستخدم لم يعد متاحاً للحساب.',
    fix: 'غيّر MODEL في worker/wrangler.toml إلى نموذج متاح.',
    button: { text: 'فتح قائمة النماذج', url: 'https://platform.claude.com/docs/en/about-claude/models/overview' },
  },
  temporary: {
    why: 'عطل مؤقت أو ضغط على خدمة Claude، مستمر منذ 10 دقائق على الأقل.',
    fix: 'لا يلزمك شيء الآن، ويعود المعلم وحده عند انتهاء العطل.',
    button: { text: 'حالة خدمة Claude', url: 'https://status.anthropic.com' },
  },
};

const time = (iso: string) =>
  new Date(iso).toLocaleString('ar', { timeZone: 'Asia/Hebron', numberingSystem: 'latn', dateStyle: 'medium', timeStyle: 'short' });

interface Index {
  subjects: { id: string; name: string; exams: { id: string; title: string }[] }[];
}

/** Plain text, so nothing a student or teacher writes is read as formatting. */
export function alertText(a: Alert, index: Index | null, last = false): string {
  const lines: string[] = [];
  if (a.type === 'tutor') {
    if (a.state === 'up') {
      lines.push('✅ عاد المعلم الذكي إلى العمل', `كان متوقفاً منذ: ${time(a.since)}`);
    } else {
      const { why, fix } = CAUSES[a.cause];
      lines.push(a.reminder ? '🔴 المعلم الذكي ما زال متوقفاً' : '🔴 توقف المعلم الذكي', `السبب: ${why}`, `منذ: ${time(a.since)}`);
      lines.push('', fix, '', `رد Claude: ${a.detail}`);
    }
  } else if (a.type === 'join') {
    const names = a.subjects.split(',').map((id) => index?.subjects.find((s) => s.id === id)?.name ?? id);
    lines.push('👤 طلب انضمام معلم', `الاسم: ${a.name}`);
    if (a.school) lines.push(`المدرسة: ${a.school}`);
    lines.push(`المبحث: ${[...new Set(names)].join('، ')}`);
  } else if (a.type === 'ai') {
    lines.push('🚩 بلاغ عن رد من المعلم الذكي', `النوع: ${AI_KINDS[a.kind] ?? a.kind}`);
    if (a.note) lines.push('', a.note);
  } else if (a.type === 'question') {
    const subject = index?.subjects.find((s) => s.id === a.subject)?.name ?? a.subject;
    lines.push(a.edit ? `✏️ سؤال صححه المعلم ${a.name}` : `➕ سؤال جديد من المعلم ${a.name}`, `المبحث: ${subject}`, '');
    lines.push(a.text.length > 300 ? `${a.text.slice(0, 300)}…` : a.text);
  } else if (a.type === 'exam') {
    const subject = index?.subjects.find((s) => s.id === a.subject)?.name ?? a.subject;
    lines.push(`📝 اختبار لكل الطلاب من المعلم ${a.name}`, `المبحث: ${subject}`, `الاسم: ${a.title}`, `عدد الأسئلة: ${a.count}`);
    lines.push('', 'لا يراه الطلاب حتى تنشره من لوحة الإدارة.');
  } else {
    lines.push(a.type === 'report' ? '⚠️ بلاغ عن خطأ في سؤال' : `✏️ تعديل يطلبه المعلم ${a.name}`);
    const subject = index?.subjects.find((s) => s.exams.some((e) => e.id === a.exam));
    const exam = subject?.exams.find((e) => e.id === a.exam);
    lines.push(`${subject && exam ? `${subject.name} · ${exam.title}` : a.exam} · سؤال ${a.question}`);
    if (a.type === 'report') lines.push(`النوع: ${KINDS[a.kind] ?? a.kind}`);
    if (a.note) lines.push('', a.note);
  }
  if (last) lines.push('', 'وصلت الرسائل من هذا النوع إلى حدها اليومي. ما يصل بعدها اليوم يظهر في لوحة الإدارة فقط.');
  return lines.join('\n');
}

async function call(env: TelegramEnv, method: string, body: object, fetcher: typeof fetch): Promise<any> {
  let data: any;
  try {
    const res = await fetcher(`${env.TELEGRAM_API ?? 'https://api.telegram.org'}/bot${env.TELEGRAM_BOT_TOKEN}/${method}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
      signal: AbortSignal.timeout(10_000),
    });
    data = await res.json();
  } catch {
    // The original error may contain the address, and so the token.
    throw new ReportError(502, 'تعذّر الاتصال بتيليجرام الآن. حاول بعد قليل');
  }
  if (data?.ok) return data.result;
  if (data?.error_code === 401 || data?.error_code === 404) {
    throw new ReportError(502, 'رمز البوت غير صحيح. راجع TELEGRAM_BOT_TOKEN في أسرار GitHub');
  }
  if (data?.error_code === 403) throw new ReportError(502, 'أوقفتَ البوت في تيليجرام. افتحه واضغط Start ثم أعد المحاولة');
  throw new ReportError(502, `رفض تيليجرام الطلب: ${data?.description ?? 'سبب غير معروف'}`);
}

const chatId = (env: TelegramEnv) =>
  env.DB.prepare("SELECT value FROM settings WHERE key = 'telegram_chat'").first<string>('value');

function send(
  env: TelegramEnv,
  chat: string,
  text: string,
  tab: string,
  fetcher: typeof fetch,
  button = { text: 'فتح لوحة الإدارة', url: `${env.ADMIN_URL}#${tab}` },
) {
  return call(
    env,
    'sendMessage',
    {
      chat_id: chat,
      text,
      link_preview_options: { is_disabled: true },
      reply_markup: { inline_keyboard: [[button]] },
    },
    fetcher,
  );
}

/** Whether it was sent. Never throws: an alert that fails must not affect the student or teacher. */
export async function sendAlert(alert: Alert, env: TelegramEnv, fetcher: typeof fetch = fetch): Promise<boolean> {
  try {
    if (!env.TELEGRAM_BOT_TOKEN) return false;
    const chat = await chatId(env);
    if (!chat) return false;
    const n = await env.DB.prepare(
      `INSERT INTO alerts_daily (day, kind, n) VALUES (?1, ?2, 1)
       ON CONFLICT (day, kind) DO UPDATE SET n = n + 1 RETURNING n`,
    )
      .bind(new Date().toISOString().slice(0, 10), alert.type)
      .first<number>('n');
    if (n! > MAX_ALERTS_PER_DAY) return false;
    // Only for the names of the subject and exam; without it the ids are shown.
    const index = await fetcher(`https://raw.githubusercontent.com/${env.GITHUB_REPO}/main/data/index.json`, {
      signal: AbortSignal.timeout(5_000),
    })
      .then((r) => (r.ok ? (r.json() as Promise<Index>) : null))
      .catch(() => null);
    const button = alert.type === 'tutor' && alert.state === 'down' ? CAUSES[alert.cause].button : undefined;
    await send(env, chat, alertText(alert, index, n === MAX_ALERTS_PER_DAY), TABS[alert.type], fetcher, button);
    return true;
  } catch (e) {
    console.error('telegram', e instanceof Error ? e.message : e);
    return false;
  }
}

/** The private chat that sent the code, or null. */
export function findChat(updates: any[], code: string): string | null {
  for (const u of updates) {
    const m = u?.message;
    const text = typeof m?.text === 'string' ? m.text.trim().replace(/^\/start\s+/, '') : '';
    if (text === code && m.chat?.type === 'private') return String(m.chat.id);
  }
  return null;
}

/** The body to send, or null when the path belongs to another part of the worker. */
export async function handleTelegram(req: Request, url: URL, env: TelegramEnv, fetcher: typeof fetch = fetch): Promise<unknown> {
  if (url.pathname !== '/admin/telegram' && !url.pathname.startsWith('/admin/telegram/')) return null;
  await requireAdmin(req, env, fetcher);
  const route = `${req.method} ${url.pathname}`;

  if (route === 'GET /admin/telegram') {
    if (!env.TELEGRAM_BOT_TOKEN) return { configured: false };
    const me = await call(env, 'getMe', {}, fetcher);
    return { configured: true, bot: me.username, linked: Boolean(await chatId(env)) };
  }
  if (route === 'POST /admin/telegram/unlink') {
    await env.DB.prepare("DELETE FROM settings WHERE key = 'telegram_chat'").run();
    return { ok: true };
  }
  if (route !== 'POST /admin/telegram/link' && route !== 'POST /admin/telegram/test') return null;
  if (!env.TELEGRAM_BOT_TOKEN) throw new ReportError(400, 'أضف رمز البوت إلى أسرار GitHub أولاً');

  if (route === 'POST /admin/telegram/link') {
    const code = ((await req.json()) as any)?.code;
    if (typeof code !== 'string' || !/^[a-z0-9]{12,64}$/.test(code)) throw new ReportError(400, 'طلب غير صالح');
    // A negative offset reads the latest messages, however many came before.
    const updates = await call(env, 'getUpdates', { offset: -100, limit: 100, allowed_updates: ['message'] }, fetcher);
    const chat = findChat(updates, code);
    if (!chat) throw new ReportError(404, 'لم تصل رسالتك إلى البوت بعد. افتح البوت واضغط Start ثم أعد المحاولة');
    await send(env, chat, '✅ تم الربط. ستصلك هنا طلبات انضمام المعلمين وبلاغات الأخطاء والتعديلات والأسئلة والاختبارات الجديدة التي يرسلها المعلمون، وتنبيه إن توقف المعلم الذكي.', 'settings', fetcher);
    await env.DB.prepare(
      "INSERT INTO settings (key, value) VALUES ('telegram_chat', ?1) ON CONFLICT (key) DO UPDATE SET value = excluded.value",
    )
      .bind(chat)
      .run();
    return { ok: true };
  }

  const chat = await chatId(env);
  if (!chat) throw new ReportError(400, 'اربط البوت أولاً');
  await send(env, chat, '🔔 رسالة تجريبية من لوحة الإدارة. الإشعارات تعمل.', 'settings', fetcher);
  return { ok: true };
}
