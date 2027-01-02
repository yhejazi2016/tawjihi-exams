// Tawjihi AI tutor on Cloudflare Workers.
// Keeps the Claude API key off students' devices: the app sends the
// conversation here, the worker asks Claude (which can search the textbooks
// stored in D1) and returns the reply.
//
//   POST /chat   {device, subject?, question?, messages}  ->  {reply, sources}
//   GET  /books[?subject=physics]                          ->  {books}
//   POST /mindmap {device, subject?, text?, file?}         ->  {title, root}   (see mindmap.ts)
//   /reports  mistakes students report in questions        (see reports.ts)
//   /ai-reports  replies of the tutor students flag         (see ai_reports.ts)
//   /answers  anonymous totals of right and wrong answers  (see answers.ts)
//   /reviewers, /reviews, /reviewer/*, /admin/*  teachers who review questions  (see reviewers.ts)
//   /exams/*, /reviewer/exams, /admin/exams  exams teachers make for students  (see shared_exams.ts)
//   /exams/results, /reviewer/exams/results  the students' scores in them      (see exam_results.ts)
//   /reviewer/extract, /admin/extracts  questions read from a teacher's file  (see extract.ts)
//   /admin/telegram  alerts to the admin's phone            (see telegram.ts)
//   /status, /admin/tutor  the switch that hides the tutor  (see tutor_switch.ts)
//
// When Claude cannot be reached, outage.ts finds out why and alerts the admin.

import Anthropic from '@anthropic-ai/sdk';
import type {
  BetaContentBlock,
  BetaMessageParam,
  BetaTextBlockParam,
  BetaTool,
  BetaToolResultBlockParam,
} from '@anthropic-ai/sdk/resources/beta/messages/messages';

import { addAiReport, listAiReports, setAiReportStatus } from './ai_reports';
import { addAnswers, listAnswers } from './answers';
import { BUSY, extract, extractTotals, UNREADABLE, type ExtractEnv } from './extract';
import { buildTree, InputError, MINDMAP_INSTRUCTIONS, MINDMAP_SCHEMA, mindmapContent } from './mindmap';
import { normalizeAr } from './normalize';
import { diagnose, STOPPED_MESSAGE, TEMPORARY_MESSAGE, tutorDown, tutorUp } from './outage';
import { INSTRUCTIONS } from './prompt';
import { regionContext } from './region';
import { addReport, deleteDevice, listReports, ReportError, requireAdmin, setStatus } from './reports';
import { handleReviewers, isSignInCode } from './reviewers';
import { listSources, type Source } from './sources';
import { handleTelegram, sendAlert, type Alert } from './telegram';
import { handleTutorSwitch, tutorOn } from './tutor_switch';

export interface Env extends ExtractEnv {
  DB: D1Database;
  ANTHROPIC_API_KEY: string;
  /** Only for local tests against a mock server. */
  ANTHROPIC_BASE_URL?: string;
  MODEL: string;
  EFFORT: 'low' | 'medium' | 'high';
  MAX_PER_DEVICE_PER_DAY: string;
  MAX_PER_DAY_TOTAL: string;
  ALLOWED_ORIGINS: string;
  /** See ReportEnv in reports.ts. */
  GITHUB_REPO: string;
  GITHUB_API?: string;
  /** See TelegramEnv in telegram.ts. */
  TELEGRAM_BOT_TOKEN?: string;
  TELEGRAM_API?: string;
  ADMIN_URL: string;
}

const MAX_MESSAGE_CHARS = 2000;
const MAX_HISTORY = 12;
const LETTERS = ['أ', 'ب', 'ج', 'د', 'هـ', 'و'];

class HttpError extends Error {
  constructor(readonly status: number, message: string) {
    super(message);
  }
}

export default {
  async fetch(req: Request, env: Env, ctx: ExecutionContext): Promise<Response> {
    // Sent after the response, so nobody waits for Telegram.
    const notify = (alert: Alert) => ctx.waitUntil(sendAlert(alert, env));
    const started = Date.now();
    const cors = corsHeaders(req, env);
    if (req.method === 'OPTIONS') return new Response(null, { status: 204, headers: cors });
    const url = new URL(req.url);
    try {
      if (req.method === 'POST' && (url.pathname === '/chat' || url.pathname === '/mindmap') && !(await tutorOn(env))) {
        return json({ error: STOPPED_MESSAGE, hidden: true }, 503, cors);
      }
      if (url.pathname === '/chat' && req.method === 'POST') {
        const reply = await chat(await req.json(), env);
        ctx.waitUntil(tutorUp(started, env));
        return json(reply, 200, cors);
      }
      if (url.pathname === '/mindmap' && req.method === 'POST') {
        const reply = await mindmap(await req.json(), env);
        ctx.waitUntil(tutorUp(started, env));
        return json(reply, 200, cors);
      }
      if (url.pathname === '/books' && req.method === 'GET') {
        return json(await books(url.searchParams.get('subject'), env), 200, {
          ...cors,
          'Cache-Control': 'public, max-age=600',
        });
      }
      if (url.pathname === '/reports' && req.method === 'POST') {
        const body: any = await req.json();
        if (await isSignInCode(body?.note, env)) return json({ ok: true }, 200, cors);
        return json(await addReport(body, env, notify), 200, cors);
      }
      if (url.pathname === '/reports' && req.method === 'GET') {
        await requireAdmin(req, env);
        return json(await listReports(url.searchParams.get('status'), env), 200, cors);
      }
      if (url.pathname === '/reports/status' && req.method === 'POST') {
        await requireAdmin(req, env);
        return json(await setStatus(await req.json(), env), 200, cors);
      }
      if (url.pathname === '/admin/device/delete' && req.method === 'POST') {
        await requireAdmin(req, env);
        return json(await deleteDevice(await req.json(), env), 200, cors);
      }
      if (url.pathname === '/ai-reports' && req.method === 'POST') {
        const body: any = await req.json();
        if (await isSignInCode(body?.note, env)) return json({ ok: true }, 200, cors);
        return json(await addAiReport(body, env, notify), 200, cors);
      }
      if (url.pathname === '/ai-reports' && req.method === 'GET') {
        await requireAdmin(req, env);
        return json(await listAiReports(url.searchParams.get('status'), env), 200, cors);
      }
      if (url.pathname === '/ai-reports/status' && req.method === 'POST') {
        await requireAdmin(req, env);
        return json(await setAiReportStatus(await req.json(), env), 200, cors);
      }
      if (url.pathname === '/answers' && req.method === 'POST') {
        return json(await addAnswers(await req.json(), env), 200, cors);
      }
      if (url.pathname === '/answers' && req.method === 'GET') {
        await requireAdmin(req, env);
        return json(await listAnswers(env), 200, cors);
      }
      const tutorSwitch = await handleTutorSwitch(req, url, env);
      if (tutorSwitch) return json(tutorSwitch, 200, cors);
      const telegram = await handleTelegram(req, url, env);
      if (telegram) return json(telegram, 200, cors);
      if (url.pathname === '/reviewer/extract' && req.method === 'POST') {
        // Kept alive for a while if the teacher leaves, so that the cost is still counted.
        const work = extract(req, env);
        ctx.waitUntil(work.catch(() => {}));
        return json(await work, 200, cors);
      }
      if (url.pathname === '/admin/extracts' && req.method === 'GET') return json(await extractTotals(req, env), 200, cors);
      const reviewers = await handleReviewers(req, url, env, notify);
      if (reviewers) return json(reviewers, 200, cors);
      throw new HttpError(404, 'Not found');
    } catch (e) {
      if (e instanceof HttpError || e instanceof InputError || e instanceof ReportError) return json({ error: e.message }, e.status, cors);
      console.error('tutor', e);
      const failure = await diagnose(e, () => probe(env));
      if (failure) ctx.waitUntil(tutorDown(failure, env));
      if (url.pathname === '/reviewer/extract') {
        // A plain 400 from Claude is a file it cannot open.
        const unreadable = !failure && e instanceof Anthropic.APIError && e.status === 400;
        return json({ error: unreadable ? UNREADABLE : BUSY }, unreadable ? 422 : 503, cors);
      }
      if (failure && failure.cause !== 'temporary') return json({ error: STOPPED_MESSAGE }, 503, cors);
      return json({ error: TEMPORARY_MESSAGE }, 502, cors);
    }
  },
} satisfies ExportedHandler<Env>;

function corsHeaders(req: Request, env: Env): Record<string, string> {
  const origin = req.headers.get('Origin') ?? '';
  const allowed = env.ALLOWED_ORIGINS.split(',').map((s) => s.trim());
  if (!origin || !allowed.includes(origin)) return {};
  return {
    'Access-Control-Allow-Origin': origin,
    Vary: 'Origin',
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Authorization, Content-Type',
    'Access-Control-Max-Age': '86400',
  };
}

function json(body: unknown, status: number, headers: Record<string, string> = {}): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store', ...headers },
  });
}

const claude = (env: Env) => new Anthropic({ apiKey: env.ANTHROPIC_API_KEY, baseURL: env.ANTHROPIC_BASE_URL || undefined });

/** Has another model answer what a safety check declined. Haiku has no such fallback, so it gets none. */
const fallback = (env: Env) =>
  env.MODEL.startsWith('claude-haiku')
    ? {}
    : { fallbacks: 'default' as const, betas: ['server-side-fallback-2026-07-01' as const] };

/** The smallest request the tutor's model accepts; see diagnose() in outage.ts. */
const probe = (env: Env) =>
  claude(env).messages.create(
    { model: env.MODEL, max_tokens: 1, messages: [{ role: 'user', content: 'hi' }] },
    { maxRetries: 0, timeout: 15_000 },
  );

const str = (v: unknown, max: number) => (typeof v === 'string' ? v.trim().slice(0, max) : '');

// ---------------------------------------------------------------- books

async function books(subject: string | null, env: Env) {
  if (subject !== null && !/^[a-z_-]{2,32}$/.test(subject)) throw new HttpError(400, 'مادة غير صالحة');
  const sql = `SELECT b.id, b.subject, b.title, b.grade, b.part, b.pdf_url, b.pages,
                      EXISTS(SELECT 1 FROM chunks c WHERE c.book_id = b.id) AS searchable
               FROM books b ${subject ? 'WHERE b.subject = ?1' : ''} ORDER BY b.subject, b.id`;
  const stmt = subject ? env.DB.prepare(sql).bind(subject) : env.DB.prepare(sql);
  const { results } = await stmt.all<Record<string, unknown>>();
  return { books: results.map((b) => ({ ...b, searchable: Boolean(b.searchable) })) };
}

interface Hit {
  book_id: string;
  title: string;
  page: number;
  unit: string | null;
  text: string;
}

export function ftsQuery(query: string): string | null {
  const words = [...new Set(normalizeAr(query).split(' ').filter((w) => w.length >= 2))].slice(0, 12);
  return words.length ? words.map((w) => `"${w.replaceAll('"', '')}"*`).join(' OR ') : null;
}

async function searchChunks(env: Env, query: string, subject: string | null, limit = 5): Promise<Hit[]> {
  const match = ftsQuery(query);
  if (!match) return [];
  const sql = `SELECT c.book_id, b.title, c.page, c.unit, c.text
               FROM chunks_fts f JOIN chunks c ON c.id = f.rowid JOIN books b ON b.id = c.book_id
               WHERE chunks_fts MATCH ?1 ${subject ? 'AND b.subject = ?2' : ''}
               ORDER BY bm25(chunks_fts) LIMIT ${limit}`;
  const stmt = env.DB.prepare(sql);
  const { results } = await (subject ? stmt.bind(match, subject) : stmt.bind(match)).all<Hit>();
  return results;
}

// ---------------------------------------------------------------- quota

const today = () => new Date().toISOString().slice(0, 10);

async function checkQuota(env: Env, device: string) {
  const row = await env.DB.prepare(
    `SELECT COALESCE(SUM(questions), 0) AS total,
            COALESCE(SUM(CASE WHEN device = ?1 THEN questions END), 0) AS mine
     FROM usage_daily WHERE day = ?2`,
  )
    .bind(device, today())
    .first<{ total: number; mine: number }>();
  if ((row?.mine ?? 0) >= Number(env.MAX_PER_DEVICE_PER_DAY)) {
    throw new HttpError(429, 'وصلت إلى الحد اليومي للأسئلة. عُد غداً إن شاء الله');
  }
  if ((row?.total ?? 0) >= Number(env.MAX_PER_DAY_TOTAL)) {
    throw new HttpError(429, 'المعلم مشغول جداً اليوم. حاول لاحقاً');
  }
}

async function recordUsage(env: Env, device: string, inTokens: number, outTokens: number) {
  await env.DB.prepare(
    `INSERT INTO usage_daily (day, device, questions, in_tokens, out_tokens) VALUES (?1, ?2, 1, ?3, ?4)
     ON CONFLICT (day, device) DO UPDATE SET questions = questions + 1,
       in_tokens = in_tokens + excluded.in_tokens, out_tokens = out_tokens + excluded.out_tokens`,
  )
    .bind(today(), device, inTokens, outTokens)
    .run();
}

// ---------------------------------------------------------------- mind map

function checkDevice(body: any): string {
  const device = String(body?.device ?? '');
  if (!/^[A-Za-z0-9-]{8,64}$/.test(device)) throw new HttpError(400, 'معرّف الجهاز غير صالح');
  return device;
}

async function mindmap(body: any, env: Env) {
  const device = checkDevice(body);
  const content = mindmapContent(body);
  const subjectName = str(body?.subject?.name, 60);
  await checkQuota(env, device);

  const system: BetaTextBlockParam[] = [
    { type: 'text', text: MINDMAP_INSTRUCTIONS, cache_control: { type: 'ephemeral' } },
  ];
  if (subjectName) system.push({ type: 'text', text: `المادة: ${subjectName}` });

  const client = claude(env);
  const response = await client.beta.messages.create({
    model: env.MODEL,
    max_tokens: 16000,
    system,
    messages: [{ role: 'user', content }],
    // Medium is enough for a map, and leaves room for a long one.
    output_config: { effort: 'medium', format: { type: 'json_schema', schema: MINDMAP_SCHEMA } },
    ...fallback(env),
  });
  const u = response.usage;
  await recordUsage(
    env,
    device,
    u.input_tokens + (u.cache_read_input_tokens ?? 0) + (u.cache_creation_input_tokens ?? 0),
    u.output_tokens,
  );

  if (response.stop_reason === 'refusal') throw new HttpError(422, 'عذراً، لا أستطيع تحويل هذه المادة');
  if (response.stop_reason === 'max_tokens') throw new HttpError(422, 'المادة طويلة جداً. جرّب درساً واحداً أو صفحات أقل');
  const text = response.content.flatMap((b) => (b.type === 'text' ? [b.text] : [])).join('');
  let map = null;
  try {
    map = buildTree(JSON.parse(text));
  } catch {}
  if (!map) throw new HttpError(422, 'لم أجد مادة دراسية واضحة. جرّب صورة أوضح أو نصاً أطول');
  return map;
}

// ---------------------------------------------------------------- chat

const TOOLS: BetaTool[] = [
  {
    name: 'search_textbook',
    description:
      'Full-text search in the official Palestinian grade-12 textbooks. Returns passages with book title and page number. The search matches Arabic words, so pass the key terms (not a full sentence).',
    input_schema: {
      type: 'object',
      properties: {
        query: { type: 'string', description: 'Two to five Arabic key terms, e.g. "الحث الكهرومغناطيسي قانون فارادي"' },
        subject: { type: 'string', description: 'Subject id to restrict the search, e.g. physics. Omit to search all books.' },
      },
      required: ['query'],
      additionalProperties: false,
    },
  },
];

async function chat(body: any, env: Env) {
  if (!body || typeof body !== 'object') throw new HttpError(400, 'طلب غير صالح');

  const device = checkDevice(body);

  // Plain-text turns only, trimmed to the last few, starting and ending with the student.
  const messages: BetaMessageParam[] = [];
  for (const m of (Array.isArray(body.messages) ? body.messages : []).slice(-MAX_HISTORY)) {
    const role = m?.role;
    const text = typeof m?.content === 'string' ? m.content.trim() : '';
    if ((role !== 'user' && role !== 'assistant') || !text) continue;
    if (text.length > MAX_MESSAGE_CHARS) throw new HttpError(413, 'الرسالة طويلة جداً');
    messages.push({ role, content: text });
  }
  while (messages.length && messages[0].role !== 'user') messages.shift();
  if (!messages.length || messages.at(-1)!.role !== 'user') throw new HttpError(400, 'لا يوجد سؤال');

  const subjectId = /^[a-z_-]{2,32}$/.test(body.subject?.id ?? '') ? (body.subject.id as string) : null;
  const subjectName = str(body.subject?.name, 60);

  await checkQuota(env, device);

  const context: string[] = [];
  if (subjectName) context.push(`المادة الحالية: ${subjectName}${subjectId ? ` (المعرف: ${subjectId})` : ''}`);
  const region = regionContext(body.region, body.exempt);
  if (region) context.push(region);
  const q = body.question;
  if (q && typeof q.text === 'string') {
    const lines = [`السؤال الذي يسأل عنه الطالب${q.exam ? ` من ${str(q.exam, 120)}` : ''}:`, str(q.text, 3000)];
    (Array.isArray(q.options) ? q.options.slice(0, 6) : []).forEach((o: unknown, i: number) =>
      lines.push(`${LETTERS[i]}) ${str(o, 500)}`),
    );
    if (Number.isInteger(q.answer) && LETTERS[q.answer]) lines.push(`الإجابة الصحيحة حسب التطبيق: ${LETTERS[q.answer]}`);
    if ('chosen' in q) {
      lines.push(Number.isInteger(q.chosen) && LETTERS[q.chosen] ? `إجابة الطالب: ${LETTERS[q.chosen]}` : 'الطالب لم يُجب عن السؤال');
    }
    if (q.explanation) lines.push(`الحل المختصر في التطبيق: ${str(q.explanation, 4000)}`);
    context.push(lines.join('\n'));
  }

  // Stable instructions first and cached; the per-request context after them.
  const system: BetaTextBlockParam[] = [{ type: 'text', text: INSTRUCTIONS, cache_control: { type: 'ephemeral' } }];
  if (context.length) system.push({ type: 'text', text: context.join('\n\n') });

  const client = claude(env);
  const sources = new Map<string, Source>();
  let inTokens = 0;
  let outTokens = 0;
  let content: BetaContentBlock[] = [];
  let stopReason: string | null = null;

  for (let round = 0; round < 5; round++) {
    const response = await client.beta.messages.create({
      model: env.MODEL,
      max_tokens: 16000, // thinking counts too
      system,
      messages,
      tools: TOOLS,
      output_config: { effort: env.EFFORT },
      ...fallback(env),
    });
    const u = response.usage;
    inTokens += u.input_tokens + (u.cache_read_input_tokens ?? 0) + (u.cache_creation_input_tokens ?? 0);
    outTokens += u.output_tokens;
    content = response.content;
    stopReason = response.stop_reason;
    if (stopReason !== 'tool_use') break;

    const results: BetaToolResultBlockParam[] = [];
    for (const block of content) {
      if (block.type !== 'tool_use') continue;
      const input = block.input as { query?: unknown; subject?: unknown };
      if (block.name !== 'search_textbook' || typeof input.query !== 'string') {
        results.push({ type: 'tool_result', tool_use_id: block.id, content: 'Unknown tool or bad input', is_error: true });
        continue;
      }
      const subject = typeof input.subject === 'string' ? input.subject : subjectId;
      let hits = await searchChunks(env, input.query, subject);
      if (!hits.length && subject) hits = await searchChunks(env, input.query, null);
      for (const h of hits) sources.set(`${h.book_id}:${h.page}`, { title: h.title, page: h.page });
      results.push({
        type: 'tool_result',
        tool_use_id: block.id,
        content: hits.length
          ? hits.map((h) => `[${h.title}، ص ${h.page}${h.unit ? `، ${h.unit}` : ''}]\n${h.text}`).join('\n\n---\n\n')
          : 'No matching passages found.',
      });
    }
    messages.push({ role: 'assistant', content });
    messages.push({ role: 'user', content: results });
  }

  await recordUsage(env, device, inTokens, outTokens);

  if (stopReason === 'refusal') {
    return { reply: 'عذراً، لا أستطيع المساعدة في هذا الطلب. اسألني عن دروسك وسأكون سعيداً بالمساعدة.', sources: [] };
  }
  const reply = content
    .flatMap((b) => (b.type === 'text' ? [b.text] : []))
    .join('')
    .trim();
  return {
    reply: reply || 'عذراً، لم أتمكن من إكمال الإجابة. أعد صياغة سؤالك من فضلك.',
    sources: listSources(sources.values(), reply),
  };
}
