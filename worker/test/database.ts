import { readdirSync, readFileSync } from 'node:fs';
// @ts-expect-error: the Workers types do not have it.
import { DatabaseSync } from 'node:sqlite';

import { handleReviewers } from '../src/reviewers.ts';

/** The D1 calls these routes make, on a real SQLite with every migration. */
function database() {
  const db = new DatabaseSync(':memory:');
  const dir = new URL('../migrations/', import.meta.url);
  for (const f of readdirSync(dir).sort()) {
    const sql = readFileSync(new URL(f, dir), 'utf8');
    if (!sql.includes('fts5')) db.exec(sql);
  }
  const statement = (sql: string, values: unknown[] = []): any => {
    const args = [Object.fromEntries(values.map((v, i) => [`?${i + 1}`, v]))];
    const first = async (column?: string) => {
      const row: any = db.prepare(sql).get(...args);
      return row ? (column ? row[column] : { ...row }) : null;
    };
    return {
      bind: (...v: unknown[]) => statement(sql, v),
      first,
      all: async () => ({ results: db.prepare(sql).all(...args).map((r: any) => ({ ...r })) }),
      run: async () => ({ meta: { changes: db.prepare(sql).run(...args).changes } }),
    };
  };
  return { prepare: statement, batch: (s: any[]) => Promise.all(s.map((x) => x.run())) };
}

export function setup(t: any) {
  const env = { DB: database(), GITHUB_REPO: 'a/b' } as any;
  t.mock.method(globalThis, 'fetch', async () => Response.json({ permissions: { push: true } }));
  const alerts: any[] = [];
  const call = (token: string, method: string, path: string, body?: unknown): Promise<any> => {
    const url = new URL(`https://x.dev${path}`);
    const req = new Request(url, { method, headers: { Authorization: `Bearer ${token}` }, body: body ? JSON.stringify(body) : undefined });
    return handleReviewers(req, url, env, (a) => alerts.push(a));
  };
  return { call, alerts, env };
}
