#!/usr/bin/env node
// Measures how often the tutor's book search returns the right textbook page.
//
//   node --experimental-transform-types tool/search_eval/run.mjs [--misses] [--json out.json]
//
// Runs offline: it loads worker/books/*.sql into a database in memory and calls
// the search code of worker/src/index.ts as it is, so the live tutor and its
// database are never touched. Needs Node 22.15+ and nothing from npm.

import { readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { registerHooks } from 'node:module';
import { DatabaseSync } from 'node:sqlite';
import { parseArgs } from 'node:util';

const { values: args } = parseArgs({ options: { misses: { type: 'boolean' }, json: { type: 'string' } } });
const root = new URL('../../', import.meta.url);
const entry = new URL('worker/src/index.ts', root).href;

// The worker is written for a bundler: resolve its extensionless imports, stub
// the Claude SDK (not used by the search) and expose the private search function.
registerHooks({
  resolve(specifier, context, next) {
    if (specifier === '@anthropic-ai/sdk') return { url: 'data:text/javascript,export default class {}', shortCircuit: true };
    const local = context.parentURL?.startsWith(new URL('worker/src/', root).href) && /^\.\/\w+$/.test(specifier);
    return next(local ? `${specifier}.ts` : specifier, context);
  },
  load(url, context, next) {
    if (url !== entry) return next(url, context);
    const source = `${readFileSync(new URL(url), 'utf8')}\nexport { searchChunks };\n`;
    return { format: 'module-typescript', source, shortCircuit: true };
  },
});
const { searchChunks } = await import(entry);

const db = new DatabaseSync(':memory:');
db.exec(readFileSync(new URL('worker/migrations/0001_init.sql', root), 'utf8'));
const books = new URL('worker/books/', root);
for (const f of readdirSync(books).filter((f) => f.endsWith('.sql')).sort()) db.exec(readFileSync(new URL(f, books), 'utf8'));

// The part of the D1 interface that the search uses.
const env = {
  DB: {
    prepare(sql) {
      const stmt = db.prepare(sql);
      return { bind: (...params) => ({ all: async () => ({ results: stmt.all(...params) }) }) };
    },
  },
};

const TOP = 5; // passages the tutor gives Claude for each search
const DEPTH = 50; // how far to look for the right page when it is not among them

/** Same steps as the tutor: search the subject, then every book if nothing matched. */
async function search(query, subject) {
  let hits = await searchChunks(env, query, subject, DEPTH);
  if (!hits.length && subject) hits = await searchChunks(env, query, null, DEPTH);
  return hits;
}

const questions = JSON.parse(readFileSync(new URL('questions.json', import.meta.url), 'utf8'));
const MODES = {
  terms: { label: 'Key terms, subject known', query: (q) => q.terms, subject: (q) => q.subject },
  termsAllBooks: { label: 'Key terms, all books', query: (q) => q.terms, subject: () => null },
  question: { label: "Student's own words, subject known", query: (q) => q.question, subject: (q) => q.subject },
};

const results = {};
for (const [mode, { query, subject }] of Object.entries(MODES)) {
  results[mode] = [];
  for (const q of questions) {
    const hits = await search(query(q), subject(q));
    const rank = hits.findIndex((h) => q.pages[h.book_id]?.includes(h.page)) + 1; // 0 = not found
    results[mode].push({ id: q.id, subject: q.subject, kind: q.kind, rank, top: hits.slice(0, TOP).map((h) => `${h.book_id}:${h.page}`) });
  }
}

const share = (rows, ok) => `${rows.filter(ok).length}/${rows.length}`;
const pct = (rows, ok) => `${Math.round((100 * rows.filter(ok).length) / rows.length)}%`;
const within = (k) => (r) => r.rank > 0 && r.rank <= k;

for (const [mode, { label }] of Object.entries(MODES)) {
  const rows = results[mode];
  const mrr = rows.reduce((s, r) => s + (within(TOP)(r) ? 1 / r.rank : 0), 0) / rows.length;
  console.log(`\n${label}`);
  console.log(`  right page in top ${TOP}: ${share(rows, within(TOP))} (${pct(rows, within(TOP))})`);
  console.log(`  right page first:    ${share(rows, within(1))} (${pct(rows, within(1))})   MRR@${TOP}: ${mrr.toFixed(2)}`);
  for (const key of ['kind', 'subject']) {
    const groups = Object.entries(Object.groupBy(rows, (r) => r[key]));
    console.log(`  by ${key}: ${groups.map(([k, g]) => `${k} ${share(g, within(TOP))}`).join(', ')}`);
  }
  if (args.misses) {
    for (const r of rows.filter((r) => !within(TOP)(r))) {
      console.log(`  MISS ${r.id}: rank ${r.rank || `>${DEPTH}`}, got ${r.top.join(' ') || 'nothing'}`);
    }
  }
}
// How much the score leans on any single key term: drop each one in turn.
const dropped = [];
for (const q of questions) {
  const words = q.terms.split(' ');
  for (let i = 0; i < words.length && words.length > 1; i++) {
    const hits = await search(words.filter((_, j) => j !== i).join(' '), q.subject);
    dropped.push({ id: q.id, without: words[i], rank: hits.findIndex((h) => q.pages[h.book_id]?.includes(h.page)) + 1 });
  }
}
console.log(`\nKey terms with any one word left out: ${share(dropped, within(TOP))} (${pct(dropped, within(TOP))}) in top ${TOP}`);
if (args.misses) {
  for (const r of dropped.filter((r) => !within(TOP)(r))) console.log(`  MISS ${r.id} without "${r.without}": rank ${r.rank || `>${DEPTH}`}`);
}

if (args.json) writeFileSync(args.json, `${JSON.stringify(results, null, 1)}\n`);
