import assert from 'node:assert/strict';
import { createServer } from 'node:http';
import { after, beforeEach, test } from 'node:test';

import { extract, extractTotals, fileContent, MAX_FILE_BYTES, toQuestions } from '../src/extract.ts';
import { setup } from './database.ts';

const bytes = (s: string) => new TextEncoder().encode(s);
const PDF = bytes('%PDF-1.7 pages');
const JPEG = new Uint8Array([0xff, 0xd8, 0xff, 0xe0, 1, 2]);
const MCQ = {
  type: 'mcq', text: ' كم؟ ', options: ['1', '2'], unit: 'التكامل', figure: false, from_file: true,
  explanation: 'ش', model_answer: '', answer: 2, doubt: '',
};
const ADMIN = 't'.repeat(30);

/** Speaks enough of the Messages API for the real SDK to talk to it. */
const model = {} as { input: number; output: number; thinksTooLong: boolean; reply: unknown; fail: number; hangUp: boolean; requests: any[] };
const server = createServer((req: any, res: any) => {
  let raw = '';
  req.on('data', (d: any) => (raw += d));
  req.on('end', () => {
    const body = JSON.parse(raw);
    if (req.url.includes('count_tokens')) {
      res.setHeader('Content-Type', 'application/json');
      return res.end(JSON.stringify({ input_tokens: model.input }));
    }
    model.requests.push(body);
    if (model.hangUp) return req.socket.destroy();
    if (model.fail) {
      res.writeHead(model.fail, { 'Content-Type': 'application/json' });
      return res.end(JSON.stringify({ type: 'error', error: { type: 'api_error', message: 'no' } }));
    }
    const cut = model.thinksTooLong && body.thinking.type !== 'disabled';
    res.setHeader('Content-Type', 'text/event-stream');
    const send = (e: any) => res.write(`event: ${e.type}\ndata: ${JSON.stringify(e)}\n\n`);
    const usage = { input_tokens: model.input, output_tokens: 1 };
    send({ type: 'message_start', message: { id: 'm', type: 'message', role: 'assistant', model: 'm', content: [], stop_reason: null, stop_sequence: null, usage } });
    send({ type: 'content_block_start', index: 0, content_block: { type: 'text', text: '' } });
    send({ type: 'content_block_delta', index: 0, delta: { type: 'text_delta', text: JSON.stringify(model.reply) } });
    send({ type: 'content_block_stop', index: 0 });
    send({ type: 'message_delta', delta: { stop_reason: cut ? 'max_tokens' : 'end_turn', stop_sequence: null }, usage: { output_tokens: cut ? body.max_tokens : model.output } });
    send({ type: 'message_stop' });
    res.end();
  });
});
await new Promise<void>((r) => server.listen(0, '127.0.0.1', r));
after(() => server.close());
const api = `http://127.0.0.1:${(server.address() as { port: number }).port}`;
const realFetch = globalThis.fetch;

beforeEach(() => {
  Object.assign(model, { input: 10_000, output: 4_000, thinksTooLong: false, reply: { questions: [MCQ], more: false }, fail: 0, hangUp: false, requests: [] });
});

async function start(t: any, vars = {}) {
  const { call, alerts, env } = setup(t);
  // The SDK reaches the server above; the admin check stays faked.
  const faked = globalThis.fetch;
  t.mock.method(globalThis, 'fetch', (u: any, i: any) => (String(u?.url ?? u).startsWith(api) ? realFetch(u, i) : faked(u, i)));
  Object.assign(env, {
    ANTHROPIC_API_KEY: 'k', ANTHROPIC_BASE_URL: api, EXTRACT_MODEL: 'claude-haiku-5-5', EXTRACT_EFFORT: 'medium', EXTRACT_PRICE_INPUT: '0.10',
    EXTRACT_PRICE_OUTPUT: '0.50', EXTRACT_MONTHLY_BUDGET_USD: '1', EXTRACT_MAX_PER_TEACHER_PER_DAY: '5', ...vars,
  });
  const { code } = await call(ADMIN, 'POST', '/admin/reviewers', { name: 'أحمد', subjects: ['math', 'physics'] });
  const read = ({ files = [PDF], token = code, ...fields }: any = {}) => {
    const form = new FormData();
    for (const [k, v] of Object.entries({ subject: 'math', name: 'الرياضيات', units: '["التكامل"]', ...fields })) form.set(k, String(v));
    for (const f of files) form.append('file', new Blob([f]), 'x');
    return extract(new Request('https://x.dev/reviewer/extract', { method: 'POST', headers: { Authorization: `Bearer ${token}` }, body: form }), env) as Promise<any>;
  };
  const totals = () => extractTotals(new Request('https://x.dev/', { headers: { Authorization: `Bearer ${ADMIN}` } }), env);
  return { call, alerts, code, read, totals };
}

test('questions come back ready for the form', () => {
  const [q, w, noAnswer, gap] = toQuestions(
    {
      questions: [
        MCQ,
        { ...MCQ, type: 'written', options: ['x'], unit: 'وحدة أخرى', model_answer: ' حل ', answer: 0, figure: true },
        { ...MCQ, answer: 5 },
        { ...MCQ, options: ['', '1', '2'] },
        { ...MCQ, text: ' ' },
      ],
    },
    ['التكامل'],
  );
  assert.deepEqual([q.text, q.answer, q.unit, q.from_file], ['كم؟', 1, 'التكامل', true]);
  assert.deepEqual([w.options, w.answer, w.model_answer, w.unit, w.figure], [[], 1, 'حل', '', true]);
  assert.equal(noAnswer.answer, null);
  assert.deepEqual([gap.options, gap.answer], [['1', '2'], null]);
  assert.equal(toQuestions(null, []).length, 0);
});

test('students never get an English explanation, except in English and IT', () => {
  const english = "The file's key marks option ب, but the integral of جاس is something else, so the key looks wrong.";
  const raw = { questions: [{ ...MCQ, explanation: english, doubt: 'راجع الخيار ب' }, { ...MCQ, explanation: 'مشتقة $س^٢$ (x)' }, { ...MCQ, type: 'written', model_answer: english }] };
  const [bad, good, written] = toQuestions(raw, []);
  assert.deepEqual([bad.explanation, bad.unsure, bad.doubt], ['', true, 'راجع الخيار ب']);
  assert.deepEqual([good.explanation, good.unsure], ['مشتقة $س^٢$ (x)', false]);
  assert.match(written.doubt, /بالعربية/);
  assert.equal(toQuestions(raw, [], false)[0].explanation, english);
});

test('a part of a file may be empty, and one too long is divided instead of rushed', async (t) => {
  const { read } = await start(t);
  model.reply = { questions: [], more: false, pages: 6 };
  assert.deepEqual(await read({ parts: 1, from: 1, to: 2 }), { questions: [], more: false, pages: 6, long: false });
  model.thinksTooLong = true;
  assert.equal((await read({ parts: 1, from: 3, to: 4 })).long, true);
  assert.equal((await read({ parts: 1, files: [JPEG, JPEG] })).long, true);
  assert.equal(model.requests.length, 3);
  assert.equal((await read({ parts: 1, from: 3, to: 3 })).long, false); // read again without thinking
  assert.equal(model.requests.length, 5);
  assert.match(model.requests[0].system, /in Arabic only/);
});

test('one PDF or a few photos are accepted, by their content', () => {
  assert.equal(fileContent([PDF]).kind, 'pdf');
  assert.equal(fileContent([JPEG, JPEG]).content.length, 2);
  assert.throws(() => fileContent([]), { status: 400 });
  assert.throws(() => fileContent([PDF, JPEG]), { status: 415 });
  assert.throws(() => fileContent([bytes('hello')]), { status: 415 });
  assert.throws(() => fileContent(Array(6).fill(JPEG)), { status: 413 });
  assert.throws(() => fileContent([new Uint8Array(MAX_FILE_BYTES + 1)]), { status: 413 });
});

test('only a teacher of the subject can read a file, and its real cost is counted', async (t) => {
  const { read, totals } = await start(t);
  await assert.rejects(read({ token: 'AAAAA-AAAAA' }), { status: 401 });
  await assert.rejects(read({ subject: 'history' }), { status: 403 });
  assert.equal(model.requests.length, 0);
  const { questions, more } = await read({ from: 3, to: 5 });
  assert.deepEqual([questions.length, more], [1, false]);
  const [request] = model.requests;
  assert.match(request.system, /\\frac/);
  assert.match(request.messages[0].content[1].text, /- التكامل[^]*pages 3 to 5/);
  // 10K in at $0.10 and 4K out at $0.50 a million.
  const { spent_usd, files, questions: n } = await totals();
  assert.deepEqual([spent_usd, files, n], [0.003, 1, 1]);
  await read({ subject: 'physics' });
  assert.doesNotMatch(model.requests[1].system, /\\frac/);
});

test('the month never goes over the budget, even with requests at the same time', async (t) => {
  // Each may cost up to 0.01305, so two do not fit together.
  const { read, totals } = await start(t, { EXTRACT_MONTHLY_BUDGET_USD: '0.02' });
  const results = await Promise.allSettled([read(), read()]);
  assert.deepEqual(results.map((r) => r.status).sort(), ['fulfilled', 'rejected']);
  for (let i = 0; i < 4; i++) await read().catch(() => {});
  assert.ok((await totals()).spent_usd <= 0.02);
  await assert.rejects(read(), { status: 429, message: /رصيد/ });
});

test('a teacher has a daily limit; one that cost nothing does not count', async (t) => {
  const { read, totals } = await start(t);
  model.fail = 529;
  await assert.rejects(read(), { status: 529 });
  model.fail = 0;
  model.input = 95_000;
  await assert.rejects(read(), { status: 413 });
  model.input = 10_000;
  assert.equal((await totals()).spent_usd, 0);
  model.reply = { questions: [], more: false };
  await assert.rejects(read(), { status: 422 }); // paid
  model.reply = { questions: [MCQ], more: true };
  for (let i = 0; i < 4; i++) assert.equal((await read()).more, true);
  await assert.rejects(read(), { status: 429, message: /حد اليوم/ });
});

test('a lost answer stays counted at its highest cost', async (t) => {
  const { read, totals } = await start(t);
  model.hangUp = true;
  await assert.rejects(read());
  assert.equal((await totals()).spent_usd, 0.01305);
});

test('dense pages are read again without thinking', async (t) => {
  const { read } = await start(t);
  model.thinksTooLong = true;
  assert.equal((await read()).questions.length, 1);
  assert.deepEqual(model.requests.map((r) => r.thinking.type), ['adaptive', 'disabled']);
});

test('many questions from one file alert the admin once', async (t) => {
  const { call, alerts, code } = await start(t);
  const q = { subject: 'math', type: 'written', text: 'أثبت', model_answer: 'حل' };
  for (let i = 0; i < 3; i++) await call(code, 'POST', '/reviewer/questions', { ...q, from_file: true });
  assert.equal(alerts.length, 1);
  await call(code, 'POST', '/reviewer/questions', q);
  assert.equal(alerts.length, 2);
});
