// What the pages fed by the worker share: calls signed with the GitHub token,
// exam files from the repository, and how a question is shown.
import { esc, rawUrl } from './stats.js';

export const LETTERS = 'أبجدهو';

export class ServerView {
  constructor(root, { server, repo, token, openSettings, toast }) {
    Object.assign(this, { root, server, repo, token, openSettings, toast });
    this.exams = new Map(); // exam id -> file from the repository
  }

  async call(path, options = {}) {
    let res;
    try {
      res = await fetch(this.server + path, {
        ...options,
        headers: { Authorization: `Bearer ${this.token}`, ...(options.body ? { 'Content-Type': 'application/json' } : {}) },
        cache: 'no-store',
      });
    } catch {
      throw new Error('تعذر الاتصال بالخادم. تحقق من الإنترنت.');
    }
    const body = await res.json().catch(() => ({}));
    if (!res.ok) throw new Error(body.error || `خطأ من الخادم (${res.status})`);
    return body;
  }

  async readRepo(path) {
    const res = await fetch(`${rawUrl(this.repo, path)}?t=${Date.now()}`, { cache: 'no-store' });
    if (!res.ok) throw new Error(`GitHub ${res.status}`);
    return res.json();
  }

  message(text, button, onClick) {
    this.root.innerHTML = `<div class="card"><p></p><button></button></div>`;
    this.root.querySelector('p').textContent = text;
    const b = this.root.querySelector('button');
    b.textContent = button;
    b.onclick = onClick;
  }

  /** Reads the exam files not read yet, a few at a time. */
  async loadExams(list) {
    const ids = [...new Set(list)].filter((id) => !this.exams.has(id));
    const next = async () => {
      for (let id = ids.shift(); id; id = ids.shift()) {
        try {
          this.exams.set(id, await this.readRepo(`data/exams/${id}.json`));
        } catch {
          // The card then says the question could not be read.
        }
      }
    };
    await Promise.all(Array.from({ length: 6 }, next));
  }

  questionHtml(g) {
    const q = this.exams.get(g.exam)?.questions.find((x) => x.id === g.question);
    if (!q) return '<p class="muted">تعذرت قراءة السؤال، وقد يكون حُذف من النموذج.</p>';
    const options = (q.options || [])
      .map((o, i) => `<li class="${i === q.answer ? 'right' : ''}">${LETTERS[i] || i + 1}) ${esc(o)}${i === q.answer ? ' ✓' : ''}</li>`)
      .join('');
    const solution = [q.model_answer, q.explanation].filter(Boolean).join('\n');
    return `<p class="q-text">${esc(q.text)}</p>
      ${q.image ? `<img class="preview" src="${esc(q.image)}" alt="صورة السؤال">` : ''}
      ${options ? `<ul class="q-options">${options}</ul>` : ''}
      ${solution ? `<details><summary>الحل في التطبيق</summary><p class="q-text">${esc(solution)}</p></details>` : ''}`;
  }
}
