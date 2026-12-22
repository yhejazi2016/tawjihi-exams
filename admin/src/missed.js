// The questions and units students miss most. The worker only has totals per
// question (worker/src/answers.ts); units come from the exam files.
import { ServerView } from './server_view.js';
import { esc } from './stats.js';

const nf = new Intl.NumberFormat('ar-EG');
const PAGE = 20;
const MAX_UNITS = 15;

const withRate = (x) => ({ ...x, total: x.correct + x.wrong, rate: x.wrong / (x.correct + x.wrong) });
/** Highest share of wrong answers first; between equals, the most answered. */
const byRate = (a, b) => b.rate - a.rate || b.total - a.total;

/**
 * Joins the server's totals with the exam files. Questions no longer in the
 * app are left out. `min` hides those with too few answers to mean anything.
 */
export function rank(answers, exams, { subject = '', min = 1 } = {}) {
  const questions = [];
  const units = new Map();
  for (const a of answers) {
    const exam = exams.get(a.exam);
    const q = exam?.questions.find((x) => x.id === a.question);
    if (!q || (subject && exam.subject !== subject)) continue;
    const unit = (q.unit || '').trim() || 'بدون وحدة';
    questions.push(withRate({ ...a, unit, subject: exam.subject }));
    const key = `${exam.subject}|${unit}`;
    const u = units.get(key) || { subject: exam.subject, unit, correct: 0, wrong: 0 };
    u.correct += a.correct;
    u.wrong += a.wrong;
    units.set(key, u);
  }
  const worst = (list) => list.filter((x) => x.wrong > 0 && x.total >= min).sort(byRate);
  return { all: questions, questions: worst(questions), units: worst([...units.values()].map(withRate)) };
}

const pct = (rate) => `${nf.format(Math.round(rate * 100))}٪`;

export class MissedView extends ServerView {
  subject = '';
  min = 5;
  shown = PAGE;

  async load() {
    if (!this.ready('الإحصائيات')) return;
    this.root.innerHTML = '<p class="muted">جارٍ تحميل الإحصائيات...</p>';
    try {
      this.answers = (await this.call('answers')).answers;
      await this.loadExams(this.answers.map((a) => a.exam));
      this.render();
    } catch (e) {
      this.message(`تعذر تحميل الإحصائيات: ${e.message}`, 'إعادة المحاولة', () => this.load());
    }
  }

  render() {
    const everything = rank(this.answers, this.exams).all;
    if (!everything.length) {
      return this.message('لا توجد إجابات بعد. ستظهر هنا بعد أن يحل الطلاب أسئلة في النسخة الجديدة من التطبيق.', 'تحديث', () => this.load());
    }
    const { all, questions, units } = rank(this.answers, this.exams, { subject: this.subject, min: this.min });
    const names = new Map(this.index.subjects.map((s) => [s.id, s.name]));
    const present = new Set(everything.map((q) => q.subject));
    const wrong = all.reduce((n, q) => n + q.wrong, 0);
    const total = all.reduce((n, q) => n + q.total, 0);
    const few = `<p class="muted">لا يوجد ما بلغ ${nf.format(this.min)} إجابات وفيه أخطاء. قلّل الحد الأدنى أو انتظر إجابات أكثر.</p>`;

    this.root.innerHTML = `
      <div class="card filters row between">
        <div class="row">
          <label>المادة
            <select class="f-subject"><option value="">كل المواد</option>${this.index.subjects
              .filter((s) => present.has(s.id))
              .map((s) => `<option value="${esc(s.id)}">${esc(s.name)}</option>`)
              .join('')}</select>
          </label>
          <label>الحد الأدنى للإجابات
            <select class="f-min">${[1, 5, 10, 30, 100].map((n) => `<option value="${n}">${nf.format(n)}</option>`).join('')}</select>
          </label>
        </div>
        <button class="reload">تحديث</button>
      </div>
      <div class="tiles">
        <div class="tile"><b>${nf.format(total)}</b><span>إجابة</span></div>
        <div class="tile"><b>${pct(total ? wrong / total : 0)}</b><span>نسبة الخطأ</span></div>
        <div class="tile"><b>${nf.format(all.length)}</b><span>سؤال أجاب عنه الطلاب</span></div>
      </div>
      <div class="card">
        <h2>الوحدات الأكثر خطأً</h2>
        <p class="hint mt0">تُحسب أول إجابة فقط لكل طالب عن كل سؤال. الأسئلة المقالية يصححها الطالب بنفسه.</p>
        ${
          units.length
            ? `<div class="bars wide-labels">${units
                .slice(0, MAX_UNITS)
                .map((u) => {
                  const label = this.subject ? u.unit : `${names.get(u.subject) || u.subject}: ${u.unit}`;
                  return `<div class="bar-row" title="${esc(label)}">
                    <span class="bar-label">${esc(label)}</span>
                    <span class="bar-track"><span class="bar-fill" style="width:${u.rate * 100}%"></span></span>
                    <span class="bar-value">${pct(u.rate)}<small> · ${nf.format(u.wrong)} من ${nf.format(u.total)}</small></span>
                  </div>`;
                })
                .join('')}</div>`
            : few
        }
      </div>
      <div class="card"><h2>الأسئلة الأكثر خطأً</h2>
        ${questions.length ? `<p class="hint mt0">إن كانت نسبة الخطأ عالية جداً فقد تكون الإجابة المعتمدة نفسها خاطئة، فراجعها.</p>` : few}
      </div>
      ${questions.slice(0, this.shown).map((q) => this.card(q)).join('')}
      ${questions.length > this.shown ? '<button class="more">عرض المزيد</button>' : ''}`;

    const $ = (s) => this.root.querySelector(s);
    $('.f-subject').value = this.subject;
    $('.f-min').value = String(this.min);
    const set = (changes) => {
      Object.assign(this, changes);
      this.render();
    };
    $('.f-subject').onchange = (e) => set({ subject: e.target.value, shown: PAGE });
    $('.f-min').onchange = (e) => set({ min: Number(e.target.value), shown: PAGE });
    $('.reload').onclick = () => this.load();
    if ($('.more')) $('.more').onclick = () => set({ shown: this.shown + PAGE });
  }

  card(q) {
    return `<article class="card">
      <div class="row between">
        <b>${esc(this.names.get(q.exam))} · سؤال ${q.question}</b>
        <span class="badge low">أخطأ ${pct(q.rate)} · ${nf.format(q.wrong)} من ${nf.format(q.total)}</span>
      </div>
      <small class="muted">${esc(q.unit)}</small>
      ${this.questionHtml(q.exam, q.question)}
      <a href="https://github.com/${esc(this.repo)}/edit/main/data/exams/${esc(q.exam)}.json" target="_blank" rel="noopener">فتح ملف النموذج في GitHub</a>
    </article>`;
  }
}
