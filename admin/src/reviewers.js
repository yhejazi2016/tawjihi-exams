// Teachers who review the questions of their subject (worker/src/reviewers.ts):
// accept the teachers who ask to join, or add one, and send them a private code, then approve or decline the
// changes they ask for. Approving edits the question in the repository.
import { LETTERS, ServerView } from './server_view.js';
import { esc } from './stats.js';

const APP_URL = 'https://yhejazi2016.github.io/tawjihi-exams/app/';
const day = (iso) => new Date(iso).toLocaleDateString('ar-EG', { dateStyle: 'medium' });

export const inviteText = (name, code) =>
  `السلام عليكم ${name}،
شكراً لموافقتك على مراجعة أسئلة مبحثك في تطبيق مُرشِد.

1. افتح التطبيق: ${APP_URL}
2. اختر أي فرع، ثم اضغط علامة ✓ (المعلمون المراجعون) أعلى الشاشة.
3. اضغط «دخول المعلمين» وأدخل رمزك: ${code}

الرمز خاص بك، فلا تشاركه مع أحد. ولن يظهر اسمك للطلاب إلا إذا وافقت على ذلك من صفحتك.`;

/** Same value as questionVersion in lib/review_service.dart. */
export async function questionVersion(q) {
  const parts = [q.text, q.image || '', ...(q.options || []), String(q.answer ?? 1), q.model_answer || '', q.explanation || ''];
  const digest = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(parts.join('\u0001')));
  return [...new Uint8Array(digest)].map((b) => b.toString(16).padStart(2, '0')).join('').slice(0, 16);
}

/**
 * Math questions carry an "ar" copy in Arabic symbols, which the app shows
 * instead of these fields. An edit to them would stay invisible, so the copy
 * goes and the app shows the edited text. A new right answer alone keeps it.
 */
export function dropStaleArabic(before, next) {
  const texts = (q) => JSON.stringify([q.text, q.options, q.explanation, q.model_answer]);
  if (next.ar && texts(before) !== texts(next)) delete next.ar;
}

/** What stops an edited question from being published, as in tool/validate_data.py. */
export function questionError(q) {
  if (!q.text) return 'نص السؤال فارغ';
  if (q.type === 'written') return q.model_answer ? '' : 'الحل النموذجي فارغ';
  if (q.options.some((o) => !o)) return 'يوجد خيار فارغ';
  return q.answer >= 0 && q.answer < q.options.length ? '' : 'حدد الإجابة الصحيحة';
}

export class ReviewersView extends ServerView {
  constructor(root, options) {
    super(root, options);
    this.github = options.github;
    this.errorMessage = options.errorMessage;
    this.onRequests = options.onRequests;
    this.closed = false;
  }

  post(path, body) {
    return this.call(path, { method: 'POST', body: JSON.stringify(body) });
  }

  async load() {
    if (!this.ready('صفحة المعلمين')) return;
    this.root.innerHTML = '<p class="muted">جارٍ التحميل...</p>';
    try {
      const [{ reviewers }, { requests }, { reviews }] = await Promise.all([
        this.call('admin/reviewers'),
        this.call('admin/reviewers/requests'),
        this.call(`admin/reviews?status=${this.closed ? 'closed' : 'open'}`),
      ]);
      this.reviewers = reviewers;
      this.joining = requests;
      this.onRequests(requests.length);
      this.requests = reviews;
      await this.loadExams(reviews.map((r) => r.exam));
      this.index ??= await this.readRepo('data/index.json');
      this.subjects = this.subjectLabels(this.index);
      await Promise.all(
        reviews.map(async (r) => {
          const q = this.question(r);
          r.changed = q ? (await questionVersion(q)) !== r.version : false;
        }),
      );
      this.render();
    } catch (e) {
      this.message(`تعذر التحميل: ${e.message}`, 'إعادة المحاولة', () => this.load());
    }
  }

  /** Math and IT exist twice, so the streams tell them apart. */
  subjectLabels(index) {
    const branch = new Map(index.branches.map((b) => [b.id, b.name]));
    return new Map(
      index.subjects.map((s) => {
        const twin = index.subjects.some((x) => x !== s && x.name === s.name);
        return [s.id, twin ? `${s.name} (${s.branches.map((b) => branch.get(b)).join('، ')})` : s.name];
      }),
    );
  }

  question(r) {
    return this.exams.get(r.exam)?.questions.find((x) => x.id === r.question);
  }

  render() {
    this.root.innerHTML = `
      ${this.joining.length ? '<div class="card joining"><h2>طلبات الانضمام</h2></div>' : ''}
      <div class="card">
        <div class="row between"><h2>المعلمون المراجعون</h2><button class="add primary">إضافة معلم</button></div>
        ${this.reviewers.length ? '' : '<p class="muted">لا يوجد معلمون بعد. أضف معلماً ثم أرسل له رمزه.</p>'}
        <div class="teachers"></div>
      </div>
      <div class="card row between">
        <div class="row">
          <b>التعديلات المطلوبة</b>
          <button class="f-open${this.closed ? '' : ' primary'}">مفتوحة</button>
          <button class="f-closed${this.closed ? ' primary' : ''}">مغلقة</button>
        </div>
        <button class="reload">تحديث</button>
      </div>
      <div class="requests">${
        this.requests.length ? '' : `<div class="card muted">${this.closed ? 'لا توجد طلبات مغلقة.' : 'لا توجد طلبات مفتوحة.'}</div>`
      }</div>`;
    const pick = (closed) => () => {
      this.closed = closed;
      this.load();
    };
    this.root.querySelector('.f-open').onclick = pick(false);
    this.root.querySelector('.f-closed').onclick = pick(true);
    this.root.querySelector('.reload').onclick = () => this.load();
    const teachers = this.root.querySelector('.teachers');
    this.root.querySelector('.add').onclick = () => {
      if (!teachers.querySelector('.new-teacher')) teachers.prepend(this.teacherForm());
    };
    for (const j of this.joining) this.root.querySelector('.joining').append(this.joinRow(j));
    for (const t of this.reviewers) teachers.append(this.teacherRow(t));
    for (const r of this.requests) this.root.querySelector('.requests').append(this.requestCard(r));
  }

  // ----------------------------------------------------- asking to join

  joinRow(j) {
    const el = document.createElement('div');
    el.className = 'teacher';
    el.innerHTML = `
      <div class="row"><b>${esc(j.name)}</b> <small class="muted">${esc(day(j.created))}</small></div>
      <p class="muted">${esc(this.subjectNames(j))}${j.school ? ` · ${esc(j.school)}` : ''}</p>
      <div class="row">
        <button class="accept primary">قبول</button>
        <button class="reject danger-ghost">رفض</button>
        ${this.chatLink(j.phone)}
      </div>`;
    const accept = el.querySelector('.accept');
    accept.onclick = () =>
      this.busy(accept, async () => {
        const { code } = await this.post('admin/reviewers/requests/accept', { id: j.id });
        await this.load();
        this.showInvite(j.name, code, j.phone);
      });
    const reject = el.querySelector('.reject');
    reject.onclick = () =>
      this.busy(reject, async () => {
        if (!confirm(`رفض طلب ${j.name}؟ سيُحذف الطلب ورقمه نهائياً.`)) return;
        await this.post('admin/reviewers/requests/reject', { id: j.id });
        await this.load();
      });
    return el;
  }

  subjectNames(t) {
    return t.subjects.map((s) => this.subjects.get(s) || s).join('، ');
  }

  chatLink(phone) {
    return phone
      ? `<a href="https://wa.me/${esc(phone)}" target="_blank" rel="noopener">واتساب <bdi dir="ltr">+${esc(phone)}</bdi></a>`
      : '';
  }

  // ------------------------------------------------------------ teachers

  teacherRow(t) {
    const el = document.createElement('div');
    el.className = 'teacher';
    const consent = t.consent_at
      ? `<span class="badge">اسمه ظاهر للطلاب، وافق في ${esc(day(t.consent_at))}</span>`
      : '<span class="badge low">اسمه مخفي حتى يوافق من صفحته</span>';
    el.innerHTML = `
      <div class="row"><b>${esc(t.name)}</b> ${consent} ${t.active ? '' : '<span class="badge low">دخوله موقوف</span>'}</div>
      <p class="muted">${esc(this.subjectNames(t))}${t.school ? ` · ${esc(t.school)}` : ''} · الأسئلة التي راجعها: ${t.reviewed}</p>
      <div class="row">
        <button class="edit">تعديل</button>
        <button class="code-new">رمز جديد</button>
        <button class="toggle">${t.active ? 'إيقاف الدخول' : 'السماح بالدخول'}</button>
        <button class="delete danger-ghost">حذف</button>
        ${this.chatLink(t.phone)}
      </div>`;
    const on = (cls, fn) => {
      const b = el.querySelector(cls);
      b.onclick = () => this.busy(b, fn);
    };
    el.querySelector('.edit').onclick = () => el.replaceWith(this.teacherForm(t));
    on('.code-new', async () => {
      if (!confirm(`إصدار رمز جديد لـ ${t.name}؟ سيتوقف الرمز القديم.`)) return;
      const { code } = await this.post('admin/reviewers/code', { id: t.id });
      await this.load();
      this.showInvite(t.name, code, t.phone);
    });
    on('.toggle', async () => {
      await this.post('admin/reviewers', { ...t, active: !t.active });
      await this.load();
    });
    on('.delete', async () => {
      if (!confirm(`حذف ${t.name} وكل مراجعاته نهائياً؟ سيختفي اسمه من التطبيق ومن الأسئلة التي راجعها.`)) return;
      await this.post('admin/reviewers/delete', { id: t.id });
      await this.load();
    });
    return el;
  }

  async busy(button, fn) {
    button.disabled = true;
    try {
      await fn();
    } catch (e) {
      this.toast(e.message, 'error');
    }
    button.disabled = false;
  }

  teacherForm(t) {
    const el = document.createElement('form');
    el.className = `teacher${t ? '' : ' new-teacher'}`;
    el.innerHTML = `
      <div class="grid">
        <label>الاسم كما سيظهر للطلاب <input name="name" maxlength="60" required></label>
        <label>المدرسة (اختياري) <input name="school" maxlength="80"></label>
        <label>واتساب مع رمز الدولة (اختياري) <input name="phone" inputmode="tel" dir="ltr" maxlength="20" placeholder="970599123456"></label>
      </div>
      <b>المبحث</b>
      <div class="checks">${[...this.subjects]
        .map(([id, name]) => `<label><input type="checkbox" value="${esc(id)}">${esc(name)}</label>`)
        .join('')}</div>
      ${t?.consent_at ? '<p class="muted">إذا غيّرت الاسم أو المدرسة فسيختفي اسمه حتى يوافق من جديد.</p>' : ''}
      <div class="row"><button class="primary">${t ? 'حفظ' : 'إضافة وإصدار الرمز'}</button><button type="button" class="cancel">إلغاء</button></div>`;
    el.elements.name.value = t?.name || '';
    el.elements.school.value = t?.school || '';
    el.elements.phone.value = t?.phone || '';
    const boxes = [...el.querySelectorAll('[type=checkbox]')];
    for (const b of boxes) b.checked = Boolean(t?.subjects.includes(b.value));
    el.querySelector('.cancel').onclick = () => this.render();
    el.onsubmit = (e) => {
      e.preventDefault();
      this.busy(el.querySelector('.primary'), async () => {
        const name = el.elements.name.value.trim();
        const phone = el.elements.phone.value.replace(/\D/g, '').replace(/^00/, '');
        const { code } = await this.post('admin/reviewers', {
          id: t?.id,
          name,
          school: el.elements.school.value,
          phone,
          subjects: boxes.filter((b) => b.checked).map((b) => b.value),
          active: t ? t.active : true,
        });
        await this.load();
        if (code) this.showInvite(name, code, phone);
      });
    };
    return el;
  }

  /** The code is shown once: the server keeps only its fingerprint. */
  showInvite(name, code, phone) {
    const el = document.createElement('div');
    el.className = 'card invite';
    el.innerHTML = `
      <p>رمز ${esc(name)}، ويظهر هذه المرة فقط:</p>
      <p class="code">${esc(code)}</p>
      <div class="row">
        ${phone ? `<a class="file-btn primary" href="https://wa.me/${esc(phone)}?text=${encodeURIComponent(inviteText(name, code))}" target="_blank" rel="noopener">إرسال عبر واتساب</a>` : ''}
        <button class="copy${phone ? '' : ' primary'}">نسخ رسالة الدعوة</button><button class="hide">إخفاء</button></div>`;
    el.querySelector('.copy').onclick = async () => {
      try {
        await navigator.clipboard.writeText(inviteText(name, code));
        this.toast('نُسخت الرسالة. ألصقها في واتساب.', 'ok');
      } catch {
        this.toast('لم يسمح المتصفح بالنسخ. انسخ الرمز يدوياً.', 'error');
      }
    };
    el.querySelector('.hide').onclick = () => el.remove();
    this.root.prepend(el);
    el.scrollIntoView({ block: 'center' });
  }

  // ---------------------------------------------------- requested changes

  requestCard(r) {
    const el = document.createElement('article');
    el.className = 'card report';
    const q = this.question(r);
    const status = { fixed: 'عُدّل', dismissed: 'لم يُؤخذ به' }[r.status];
    el.innerHTML = `
      <div class="row between">
        <b>${esc(this.names.get(r.exam) || r.exam)} · سؤال ${r.question}</b>
        ${status ? `<span class="badge">${status}</span>` : ''}
      </div>
      ${this.questionHtml(r.exam, r.question)}
      <ul class="report-list"><li><b>${esc(r.name)}</b> <small class="muted">${esc(day(r.created))}</small><p>${esc(r.note)}</p></li></ul>
      ${r.changed ? '<p class="muted">عُدّل السؤال بعد هذه الملاحظة، والمعروض أعلاه هو النص الحالي.</p>' : ''}
      <div class="row actions">${
        this.closed
          ? '<button data-status="open">إعادة فتح</button>'
          : `${q ? '<button class="edit primary">تعديل السؤال</button>' : ''}
             <button data-status="fixed">عُدّل سابقاً</button><button data-status="dismissed">لا يحتاج تعديلاً</button>`
      }</div>`;
    el.querySelectorAll('[data-status]').forEach((b) => {
      b.onclick = () => this.busy(b, () => this.close(r, b.dataset.status));
    });
    const edit = el.querySelector('.edit');
    if (edit) {
      edit.onclick = () => {
        el.querySelector('.actions').hidden = true;
        el.append(this.questionForm(r, q, () => this.render()));
      };
    }
    return el;
  }

  async close(r, status) {
    await this.post('admin/reviews/status', { reviewer: r.reviewer, exam: r.exam, question: r.question, status });
    this.requests = this.requests.filter((x) => x !== r);
    this.render();
  }

  questionForm(r, q, cancel) {
    const written = q.type === 'written';
    const el = document.createElement('form');
    el.className = 'edit-question';
    el.innerHTML = `
      <label>نص السؤال <textarea name="text" rows="4"></textarea></label>
      ${
        written
          ? '<label>الحل النموذجي <textarea name="model_answer" rows="7"></textarea></label>'
          : `<b>الخيارات (حدد الصحيح)</b><div class="options">${q.options
              .map((_, i) => `<div class="opt"><input type="radio" name="answer" value="${i}"><span>${LETTERS[i] || i + 1})</span><input type="text" name="option"></div>`)
              .join('')}</div>`
      }
      <label>الشرح (اختياري) <textarea name="explanation" rows="4"></textarea></label>
      <div class="row"><button class="primary">حفظ ونشر</button><button type="button" class="cancel">إلغاء</button></div>
      ${q.ar ? '<p class="muted">يظهر هذا السؤال في التطبيق بالرموز العربية. إذا عدّلت نصه فسيظهر بالصيغة المكتوبة هنا إلى أن تُجهَّز صيغته العربية من جديد.</p>' : ''}
      <p class="muted">بعد النشر يعود السؤال إلى المعلم ليعتمد نصه الجديد. ويظهر التعديل في التطبيق خلال 10 دقائق تقريباً.</p>`;
    const options = [...el.querySelectorAll('[name=option]')];
    const answers = [...el.querySelectorAll('[name=answer]')];
    el.elements.text.value = q.text;
    el.elements.explanation.value = q.explanation || '';
    if (written) el.elements.model_answer.value = q.model_answer;
    options.forEach((o, i) => (o.value = q.options[i]));
    answers.forEach((a, i) => (a.checked = i === q.answer));
    el.querySelector('.cancel').onclick = cancel;
    el.onsubmit = (e) => {
      e.preventDefault();
      const next = { ...q, text: el.elements.text.value.trim() };
      if (written) next.model_answer = el.elements.model_answer.value.trim();
      else {
        next.options = options.map((o) => o.value.trim());
        next.answer = answers.findIndex((a) => a.checked);
      }
      next.explanation = el.elements.explanation.value.trim();
      if (!next.explanation) delete next.explanation;
      const error = questionError(next);
      if (error) return this.toast(error, 'error');
      if (JSON.stringify(next) === JSON.stringify(q)) return this.toast('لم تغيّر شيئاً في السؤال', 'error');
      dropStaleArabic(q, next);
      this.busy(el.querySelector('.primary'), () => this.publish(r, q, next));
    };
    return el;
  }

  async publish(r, before, next) {
    const path = `data/exams/${r.exam}.json`;
    try {
      const gh = this.github();
      const { sha, json } = await gh.readJson(path);
      const i = json.questions.findIndex((x) => x.id === r.question);
      // The form was filled from a copy that may be a few minutes old.
      if (JSON.stringify(json.questions[i]) !== JSON.stringify(before)) {
        throw new Error('تغيّر السؤال في المستودع منذ فتح الصفحة. اضغط تحديث ثم أعد التعديل.');
      }
      json.questions[i] = next;
      await gh.commit(sha, [{ path, text: JSON.stringify(json, null, 2) + '\n' }], `تصحيح سؤال ${r.question} في ${r.exam} بعد مراجعة معلم`);
      this.exams.set(r.exam, json);
    } catch (e) {
      throw new Error(`فشل النشر: ${this.errorMessage(e)}`);
    }
    await this.close(r, 'fixed');
    this.toast('نُشر التعديل. يظهر في التطبيق خلال 10 دقائق تقريباً.', 'ok');
  }
}
