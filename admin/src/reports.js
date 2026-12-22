// Follow-up page for the mistakes students report from the app. The reports
// live in the worker's database (worker/src/reports.ts); the question itself
// is read from the repository, so it always shows the current version.
import { ServerView } from './server_view.js';
import { esc } from './stats.js';

const KINDS = {
  answer: 'الإجابة المعتمدة خاطئة',
  solution: 'خطأ في الحل أو الشرح',
  text: 'خطأ في نص السؤال أو الخيارات',
  image: 'الصورة ناقصة أو غير واضحة',
  other: 'خطأ آخر',
};
const STATUS = { fixed: 'أُصلح', dismissed: 'لا خطأ فيه' };

const when = (iso) => new Date(iso).toLocaleString('ar-EG', { dateStyle: 'medium', timeStyle: 'short' });

/** One entry per question, the most reported first, then the newest. */
export function groupReports(reports) {
  const m = new Map();
  for (const r of reports) {
    const key = `${r.exam}#${r.question}`;
    if (!m.has(key)) m.set(key, { exam: r.exam, question: r.question, reports: [] });
    m.get(key).reports.push(r);
  }
  return [...m.values()].sort(
    (a, b) => b.reports.length - a.reports.length || b.reports[0].created.localeCompare(a.reports[0].created),
  );
}

const AI_KINDS = { offensive: 'رد مسيء أو غير لائق', wrong: 'معلومة خاطئة', other: 'سبب آخر' };

export class ReportsView extends ServerView {
  closed = false;

  async load() {
    if (!this.ready('البلاغات')) return;
    this.root.innerHTML = '<p class="muted">جارٍ تحميل البلاغات...</p>';
    try {
      const status = this.closed ? 'closed' : 'open';
      const [{ reports }, ai] = await Promise.all([this.call(`reports?status=${status}`), this.call(`ai-reports?status=${status}`)]);
      this.ai = ai.reports;
      this.groups = groupReports(reports);
      this.total = reports.length;
      await this.loadExams(this.groups.map((g) => g.exam));
      this.render();
    } catch (e) {
      this.message(`تعذر تحميل البلاغات: ${e.message}`, 'إعادة المحاولة', () => this.load());
    }
  }

  render() {
    const n = this.groups.length;
    this.root.innerHTML = `
      <div class="card row between">
        <div class="row">
          <button class="f-open${this.closed ? '' : ' primary'}">مفتوحة</button>
          <button class="f-closed${this.closed ? ' primary' : ''}">مغلقة</button>
          <span class="muted">${n ? `عدد الأسئلة: ${n}، عدد البلاغات: ${this.total}` : ''}</span>
        </div>
        <button class="reload">تحديث</button>
      </div>
      ${n || this.ai.length ? '' : `<div class="card muted">${this.closed ? 'لا توجد بلاغات مغلقة.' : 'لا توجد بلاغات مفتوحة.'}</div>`}`;
    const pick = (closed) => () => {
      this.closed = closed;
      this.load();
    };
    this.root.querySelector('.f-open').onclick = pick(false);
    this.root.querySelector('.f-closed').onclick = pick(true);
    this.root.querySelector('.reload').onclick = () => this.load();
    for (const r of this.ai) this.root.append(this.aiCard(r));
    for (const g of this.groups) this.root.append(this.card(g));
  }

  /** A reply of the AI tutor that a student flagged. */
  aiCard(r) {
    const el = document.createElement('article');
    el.className = 'card report';
    el.innerHTML = `
      <div class="row between">
        <b>رد من المعلم الذكي</b>
        <span class="badge low">${esc(AI_KINDS[r.kind] || r.kind)}</span>
      </div>
      <small class="muted">${esc(when(r.created))}</small>
      ${r.note ? `<p>${esc(r.note)}</p>` : ''}
      ${r.question ? `<details><summary>سؤال الطالب</summary><p class="q-text">${esc(r.question)}</p></details>` : ''}
      <details open><summary>الرد</summary><p class="q-text">${esc(r.reply)}</p></details>
      <div class="row"><button>${this.closed ? 'إعادة فتح' : 'إغلاق'}</button></div>`;
    const b = el.querySelector('button');
    b.onclick = async () => {
      b.disabled = true;
      try {
        await this.call('ai-reports/status', { method: 'POST', body: JSON.stringify({ id: r.id, status: this.closed ? 'open' : 'closed' }) });
        this.ai = this.ai.filter((x) => x !== r);
        this.render();
      } catch (e) {
        b.disabled = false;
        this.toast(e.message, 'error');
      }
    };
    return el;
  }

  card(g) {
    const el = document.createElement('article');
    el.className = 'card report';
    const known = this.names.has(g.exam);
    el.innerHTML = `
      <div class="row between">
        <b>${esc(this.names.get(g.exam) || g.exam)} · سؤال ${g.question}</b>
        ${g.reports.length > 1 ? `<span class="badge low">البلاغات: ${g.reports.length}</span>` : ''}
      </div>
      ${this.questionHtml(g.exam, g.question)}
      <ul class="report-list">${g.reports
        .map(
          (r) => `<li><b>${esc(KINDS[r.kind] || r.kind)}</b>${this.closed ? ` <span class="badge">${esc(STATUS[r.status] || r.status)}</span>` : ''}
            <small class="muted">${esc(when(r.created))}</small>${r.note ? `<p>${esc(r.note)}</p>` : ''}</li>`,
        )
        .join('')}</ul>
      <div class="row">
        ${
          this.closed
            ? '<button data-status="open">إعادة فتح</button>'
            : '<button data-status="fixed" class="primary">تم الإصلاح</button><button data-status="dismissed">لا خطأ فيه</button>'
        }
        ${known ? `<a href="https://github.com/${esc(this.repo)}/edit/main/data/exams/${esc(g.exam)}.json" target="_blank" rel="noopener">فتح ملف النموذج في GitHub</a>` : ''}
      </div>`;
    el.querySelectorAll('[data-status]').forEach((b) => {
      b.onclick = async () => {
        b.disabled = true;
        try {
          await this.call('reports/status', {
            method: 'POST',
            body: JSON.stringify({ exam: g.exam, question: g.question, status: b.dataset.status }),
          });
          this.groups = this.groups.filter((x) => x !== g);
          this.total -= g.reports.length;
          this.render();
        } catch (e) {
          b.disabled = false;
          this.toast(e.message, 'error');
        }
      };
    });
    return el;
  }
}
