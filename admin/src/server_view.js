// Shared by the pages that show data from the worker (reports, most missed):
// calls with the saved GitHub token, and the questions from the repository.
import { esc, examRows, rawUrl } from './stats.js';

export const LETTERS = 'أبجدهو';

export class ServerView {
  exams = new Map(); // exam id -> exam file
  names = new Map(); // exam id -> subject and title

  constructor(root, { server, repo, token, openSettings, toast }) {
    Object.assign(this, { root, server, repo, token, openSettings, toast });
  }

  /** False, with a message on the page, when the server or token is missing. */
  ready(what) {
    if (!this.server) this.message('خادم التطبيق غير مفعّل بعد.', 'إعادة المحاولة', () => this.load());
    else if (!this.token) this.message(`أدخل رمز GitHub في الإعدادات لتظهر لك ${what}.`, 'فتح الإعدادات', this.openSettings);
    else return true;
    return false;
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

  /** Reads the index and the given exams. Unreadable exams are left out. */
  async loadExams(examIds) {
    this.exams = new Map();
    this.names = new Map();
    if (!examIds.length) return;
    this.index = await this.readRepo('data/index.json');
    for (const r of examRows(this.index)) this.names.set(r.id, `${r.subjectName} · ${r.title}`);
    const ids = [...new Set(examIds)].filter((id) => this.names.has(id));
    const next = async () => {
      for (let id = ids.shift(); id; id = ids.shift()) {
        try {
          this.exams.set(id, await this.readRepo(`data/exams/${id}.json`));
        } catch {
          // The question's card then says it could not be read.
        }
      }
    };
    await Promise.all(Array.from({ length: 6 }, next));
  }

  questionHtml(exam, question) {
    const q = this.exams.get(exam)?.questions.find((x) => x.id === question);
    if (!q) return '<p class="muted">تعذرت قراءة السؤال، وقد يكون حُذف من النموذج.</p>';
    return this.bodyHtml(q);
  }

  /** A question in the format of the exam files; open shows the solution at once. */
  bodyHtml(q, { open = false } = {}) {
    const options = (q.options || [])
      .map((o, i) => `<li class="${i === q.answer ? 'right' : ''}">${LETTERS[i] || i + 1}) ${esc(o)}${i === q.answer ? ' ✓' : ''}</li>`)
      .join('');
    const solution = [q.model_answer, q.explanation].filter(Boolean).join('\n');
    return `<p class="q-text">${esc(q.text)}</p>
      ${q.image ? `<img class="preview" src="${esc(q.image)}" alt="صورة السؤال">` : ''}
      ${options ? `<ul class="q-options">${options}</ul>` : ''}
      ${solution ? `<details${open ? ' open' : ''}><summary>${open ? 'الحل' : 'الحل في التطبيق'}</summary><p class="q-text">${esc(solution)}</p></details>` : ''}`;
  }
}
