// Question statistics dashboard. Reads data/index.json (counts per exam)
// and, on demand, every exam file for the unit breakdown. Works without any
// keys: the repository is public, so it reads raw.githubusercontent.com.

const SESSIONS = ['الدورة الأولى', 'الدورة الثانية', 'الدورة الاستكمالية'];
const TYPES = { final: 'وزاري', trial: 'تجريبي' };
const nf = new Intl.NumberFormat('ar-EG');

export const esc = (s) =>
  String(s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);

export function rawUrl(repo, path) {
  return `https://raw.githubusercontent.com/${repo}/main/${path}`;
}

/** Flattens index.json into one row per exam. */
export function examRows(index) {
  const rows = [];
  for (const s of index.subjects) {
    for (const e of s.exams) {
      rows.push({ ...e, subject: s.id, subjectName: s.name, branches: s.branches || [], count: e.count || 0 });
    }
  }
  return rows;
}

/** Sums question counts by key; a key function may return several keys. */
export function tally(rows, key) {
  const m = new Map();
  for (const r of rows) {
    const keys = [].concat(key(r));
    for (const k of keys) {
      const cur = m.get(k) || { questions: 0, exams: 0 };
      cur.questions += r.count;
      cur.exams += 1;
      m.set(k, cur);
    }
  }
  return m;
}

function barList(entries, { emptyNote = 'لا توجد أسئلة', showExams = true } = {}) {
  if (!entries.length) return `<p class="muted">${emptyNote}</p>`;
  const max = Math.max(1, ...entries.map((e) => e.questions));
  return `<div class="bars">${entries
    .map(
      (e) => `<div class="bar-row${e.questions ? '' : ' zero'}" title="${esc(e.label)}: ${nf.format(e.questions)} سؤال${showExams ? ` في ${nf.format(e.exams)} نموذج` : ''}">
        <span class="bar-label">${esc(e.label)}</span>
        <span class="bar-track"><span class="bar-fill" style="width:${(e.questions / max) * 100}%"></span></span>
        <span class="bar-value">${nf.format(e.questions)}${showExams ? `<small> · ${nf.format(e.exams)} نموذج</small>` : ''}</span>
      </div>`,
    )
    .join('')}</div>`;
}

function tile(value, label, sub = '') {
  return `<div class="tile"><b>${value}</b><span>${label}</span>${sub ? `<small>${sub}</small>` : ''}</div>`;
}

/** Subject × year table of question counts, cells shaded by size. */
function matrix(rows, subjects, years) {
  const cell = new Map();
  for (const r of rows) {
    const k = `${r.subject}|${r.year}`;
    const c = cell.get(k) || { q: 0, e: 0, s: new Set() };
    c.q += r.count;
    c.e += 1;
    c.s.add(r.session);
    cell.set(k, c);
  }
  const max = Math.max(1, ...[...cell.values()].map((c) => c.q));
  const head = years.map((y) => `<th>${y}</th>`).join('');
  const body = subjects
    .map((s) => {
      let total = 0;
      const tds = years
        .map((y) => {
          const c = cell.get(`${s.id}|${y}`);
          if (!c) return `<td class="gap" title="${esc(s.name)} ${y}: لا يوجد">—</td>`;
          total += c.q;
          const level = Math.ceil((c.q / max) * 4); // 1..4
          const missing = SESSIONS.filter((x) => !c.s.has(x));
          const tip = `${s.name} ${y}: ${c.q} سؤال في ${c.e} نموذج` + (missing.length ? `\nينقص: ${missing.join('، ')}` : '');
          return `<td class="l${level}" title="${esc(tip)}">${nf.format(c.q)}${missing.length ? '<i>*</i>' : ''}</td>`;
        })
        .join('');
      return `<tr><th>${esc(s.name)}</th>${tds}<td class="total">${nf.format(total)}</td></tr>`;
    })
    .join('');
  return `<div class="table-wrap"><table class="matrix">
    <thead><tr><th>المادة</th>${head}<th>المجموع</th></tr></thead>
    <tbody>${body}</tbody></table></div>
    <p class="hint">* ينقص دورة أو أكثر في تلك السنة (مرّر المؤشر على الخلية لمعرفتها). «—» لا يوجد أي نموذج.</p>`;
}

export class StatsView {
  constructor(root, { repo, readIndex }) {
    this.root = root;
    this.repo = repo;
    this.readIndex = readIndex; // optional async () => index (via token, freshest)
    this.index = null;
    this.filters = { branch: '', type: '' };
    this.units = null; // Map subjectId -> Map unit -> count
    this.extra = null; // { images, explained, total }
  }

  async load() {
    this.root.innerHTML = '<p class="muted">جارٍ تحميل البيانات...</p>';
    try {
      this.index = this.readIndex ? await this.readIndex() : null;
    } catch {
      this.index = null;
    }
    try {
      if (!this.index) {
        const res = await fetch(rawUrl(this.repo, 'data/index.json') + `?t=${Date.now()}`, { cache: 'no-store' });
        if (!res.ok) throw new Error(`GitHub ${res.status}`);
        this.index = await res.json();
      }
      this.units = null;
      this.extra = null;
      this.render();
    } catch (e) {
      this.root.innerHTML = `<div class="card"><p>تعذر تحميل البيانات: ${esc(e.message || e)}</p><button class="reload">إعادة المحاولة</button></div>`;
      this.root.querySelector('.reload').onclick = () => this.load();
    }
  }

  filtered() {
    const { branch, type } = this.filters;
    return examRows(this.index).filter((r) => (!branch || r.branches.includes(branch)) && (!type || r.type === type));
  }

  render() {
    const index = this.index;
    const rows = this.filtered();
    const { branch } = this.filters;
    const subjects = index.subjects.filter((s) => !branch || (s.branches || []).includes(branch));
    const totalQ = rows.reduce((n, r) => n + r.count, 0);
    const years = [...new Set(examRows(index).map((r) => r.year))].sort((a, b) => b - a);
    const subjectsWith = new Set(rows.map((r) => r.subject)).size;
    const finals = rows.filter((r) => r.type === 'final');
    const trials = rows.filter((r) => r.type === 'trial');

    const byBranch = tally(rows, (r) => r.branches);
    const branchEntries = index.branches
      .filter((b) => !branch || b.id === branch)
      .map((b) => ({ label: b.name, ...(byBranch.get(b.id) || { questions: 0, exams: 0 }) }));

    const bySubject = tally(rows, (r) => r.subject);
    const subjectEntries = subjects
      .map((s) => ({ label: s.name, ...(bySubject.get(s.id) || { questions: 0, exams: 0 }) }))
      .sort((a, b) => b.questions - a.questions);

    const byYear = tally(rows, (r) => r.year);
    const yearEntries = years.map((y) => ({ label: String(y), ...(byYear.get(y) || { questions: 0, exams: 0 }) }));

    const bySession = tally(rows, (r) => r.session);
    const sessionNames = [...SESSIONS, ...[...bySession.keys()].filter((k) => !SESSIONS.includes(k))];
    const sessionEntries = sessionNames.map((s) => ({ label: s || 'أسئلة المعلمين', ...(bySession.get(s) || { questions: 0, exams: 0 }) }));

    const byType = tally(rows, (r) => r.type);
    const typeEntries = Object.entries(TYPES).map(([k, v]) => ({ label: v, ...(byType.get(k) || { questions: 0, exams: 0 }) }));

    const empty = subjects.filter((s) => !bySubject.get(s.id)).map((s) => s.name);

    this.root.innerHTML = `
      <div class="card filters">
        <div class="row between">
          <div class="row">
            <label>الفرع
              <select class="f-branch"><option value="">كل الفروع</option>${index.branches
                .map((b) => `<option value="${b.id}">${esc(b.name)}</option>`)
                .join('')}</select>
            </label>
            <label>النوع
              <select class="f-type"><option value="">الكل</option>${Object.entries(TYPES)
                .map(([k, v]) => `<option value="${k}">${v}</option>`)
                .join('')}</select>
            </label>
          </div>
          <div class="row">
            <span class="muted small">آخر تحديث للبيانات: ${esc(index.updated || '—')}</span>
            <button class="reload">تحديث</button>
          </div>
        </div>
      </div>

      <div class="tiles">
        ${tile(nf.format(totalQ), 'سؤال')}
        ${tile(nf.format(rows.length), 'نموذج')}
        ${tile(`${nf.format(subjectsWith)} / ${nf.format(subjects.length)}`, 'مادة فيها أسئلة')}
        ${tile(nf.format(finals.reduce((n, r) => n + r.count, 0)), 'سؤال وزاري', `${nf.format(finals.length)} نموذج`)}
        ${tile(nf.format(trials.reduce((n, r) => n + r.count, 0)), 'سؤال تجريبي', `${nf.format(trials.length)} نموذج`)}
      </div>

      <div class="cols">
        <div class="card"><h2>حسب المادة</h2>${barList(subjectEntries)}
          ${empty.length ? `<p class="notes">مواد بلا أسئلة بعد: ${empty.map(esc).join('، ')}</p>` : ''}</div>
        <div class="card"><h2>حسب الفرع</h2>${barList(branchEntries)}
          <p class="hint">المواد المشتركة (العربية، الإنجليزية، الدين...) تُحسب في كل فرع تُدرَّس فيه، لذا مجموع الفروع أكبر من عدد الأسئلة.</p></div>
        <div class="card"><h2>حسب السنة</h2>${barList(yearEntries)}</div>
        <div class="card"><h2>حسب الدورة</h2>${barList(sessionEntries)}
          <h2 class="mt">حسب النوع</h2>${barList(typeEntries)}</div>
      </div>

      <div class="card"><h2>المادة × السنة</h2>${matrix(rows, subjects, years)}</div>

      <div class="card units">
        <div class="row between">
          <h2>حسب الوحدة</h2>
          <button class="load-units">${this.units ? 'إعادة الحساب' : 'تحميل تفاصيل الوحدات'}</button>
        </div>
        <div class="units-body">${this.unitsHtml(subjects, rows)}</div>
      </div>`;

    const $b = this.root.querySelector('.f-branch');
    const $t = this.root.querySelector('.f-type');
    $b.value = this.filters.branch;
    $t.value = this.filters.type;
    $b.onchange = () => {
      this.filters.branch = $b.value;
      this.render();
    };
    $t.onchange = () => {
      this.filters.type = $t.value;
      this.render();
    };
    this.root.querySelector('.reload').onclick = () => this.load();
    this.root.querySelector('.load-units').onclick = () => this.loadUnits();
  }

  unitsHtml(subjects, rows) {
    if (!this.units) {
      return `<p class="muted">يقرأ كل ملفات النماذج (${nf.format(examRows(this.index).length)} ملف) ليعدّ الأسئلة في كل وحدة، والمقالي مقابل الاختيار من متعدد، والأسئلة التي فيها صورة أو شرح.</p>`;
    }
    const ids = new Set(rows.map((r) => r.id));
    const extra = { images: 0, explained: 0, written: 0, total: 0, failed: this.failed || [] };
    const perSubject = subjects
      .map((s) => {
        const m = new Map();
        let written = 0;
        for (const [examId, list] of this.units) {
          if (!ids.has(examId) || list.subject !== s.id) continue;
          for (const q of list.questions) {
            const u = (q.unit || '').trim() || 'بدون وحدة';
            m.set(u, (m.get(u) || 0) + 1);
            extra.total += 1;
            if (q.image) extra.images += 1;
            if (q.type === 'written') {
              written += 1;
              extra.written += 1;
            }
            if ((q.explanation || q.model_answer || '').trim()) extra.explained += 1;
          }
        }
        return { s, m, written };
      })
      .filter((x) => x.m.size);
    const pct = (n) => (extra.total ? Math.round((n / extra.total) * 100) : 0);
    return `
      <div class="tiles small-tiles">
        ${tile(nf.format(extra.total), 'سؤال مقروء')}
        ${tile(nf.format(extra.total - extra.written), 'اختيار من متعدد')}
        ${tile(nf.format(extra.written), 'سؤال مقالي')}
        ${tile(`${nf.format(pct(extra.explained))}٪`, 'لها شرح أو إجابة نموذجية', `${nf.format(extra.explained)} سؤال`)}
        ${tile(nf.format(extra.images), 'سؤال بصورة')}
      </div>
      ${extra.failed.length ? `<p class="notes">تعذرت قراءة: ${extra.failed.map(esc).join('، ')}</p>` : ''}
      ${perSubject
        .map(
          ({ s, m, written }) => `<details><summary><b>${esc(s.name)}</b> <span class="muted">(${nf.format(m.size)} وحدة${written ? `، ${nf.format(written)} مقالي` : ''})</span></summary>
          ${barList(
            [...m.entries()].sort((a, b) => b[1] - a[1]).map(([label, q]) => ({ label, questions: q, exams: 0 })),
            { showExams: false },
          )}</details>`,
        )
        .join('')}`;
  }

  async loadUnits() {
    const btn = this.root.querySelector('.load-units');
    const body = this.root.querySelector('.units-body');
    btn.disabled = true;
    const all = examRows(this.index);
    const units = new Map();
    const failed = [];
    let done = 0;
    const queue = [...all];
    const worker = async () => {
      while (queue.length) {
        const r = queue.shift();
        try {
          const res = await fetch(rawUrl(this.repo, `data/exams/${r.id}.json`), { cache: 'no-store' });
          if (!res.ok) throw new Error(res.status);
          const exam = await res.json();
          units.set(r.id, { subject: r.subject, questions: exam.questions || [] });
        } catch {
          failed.push(r.id);
        }
        done += 1;
        body.innerHTML = `<p class="muted">جارٍ القراءة... ${nf.format(done)} / ${nf.format(all.length)}</p>`;
      }
    };
    await Promise.all(Array.from({ length: 6 }, worker));
    this.units = units;
    this.failed = failed;
    this.render();
  }
}
