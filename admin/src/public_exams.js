// Exams teachers offer to all students (worker/src/shared_exams.ts), on the
// teachers' page. Students find one inside its subject once it is published
// here; nothing is committed to the repository. ReviewersView calls these.
import { esc } from './stats.js';

const REGIONS = { gaza: 'غزة', westbank: 'الضفة الغربية', '': 'غزة والضفة' };
const STATUS = { published: 'منشور', returned: 'أُعيد إلى المعلم' };
const day = (iso) => new Date(iso).toLocaleDateString('ar-EG', { dateStyle: 'medium' });

/** Who will see the exam, in words. */
export function audienceText(exam, index) {
  const name = (id) => index.branches.find((b) => b.id === id)?.name ?? id;
  return `${exam.branches.map(name).join('، ')} · ${REGIONS[exam.region]}`;
}

export function examCard(view, exam) {
  const el = document.createElement('article');
  el.className = 'card report';
  const status = STATUS[exam.status];
  el.innerHTML = `
    <div class="row between">
      <b>${esc(exam.title)}</b>
      ${status ? `<span class="badge${exam.status === 'returned' ? ' low' : ''}">${status}</span>` : ''}
    </div>
    <p class="muted">${esc(view.subjects.get(exam.subject) || exam.subject)} · عدد الأسئلة: ${exam.questions.length} · ${exam.duration} دقيقة${exam.bubble ? ' · بورقة الدوائر' : ''}</p>
    <p>يراه: <b>${esc(audienceText(exam, view.index))}</b></p>
    <p class="muted">كوّنه ${esc(exam.name)} · ${esc(day(exam.created))}</p>
    ${view.isTest(exam) ? '<p class="notes">حساب فحص جوجل بلاي: لا يُنشر مع «نشر الكل».</p>' : ''}
    <details class="exam-questions"><summary>أسئلة الاختبار</summary><div></div></details>
    ${exam.note ? `<ul class="report-list"><li><b>ملاحظتك للمعلم</b><p>${esc(exam.note)}</p></li></ul>` : ''}
    <div class="row actions">
      ${exam.status === 'published' ? '' : '<button class="approve">نشر</button>'}
      ${exam.status === 'returned' ? '' : `<button class="return">${exam.status === 'published' ? 'إيقاف النشر وإعادته إلى المعلم' : 'إعادة إلى المعلم'}</button>`}
    </div>`;
  const details = el.querySelector('.exam-questions');
  details.ontoggle = () => {
    if (details.open) showQuestions(view, exam, details.querySelector('div'));
  };
  const approve = el.querySelector('.approve');
  if (approve) {
    approve.onclick = () =>
      view.busy(approve, async () => {
        const { published } = await view.post('admin/exams/publish', { codes: [exam.code] });
        await view.load();
        if (!published) throw new Error('لم يُنشر الاختبار. ربما حذفه المعلم.');
        view.toast('نُشر الاختبار، ويظهر الآن للطلاب في مادته تحت «من المعلمين».', 'ok');
      });
  }
  const back = el.querySelector('.return');
  if (back) {
    back.onclick = () => {
      el.querySelector('.actions').hidden = true;
      el.append(
        view.returnForm({
          hint: 'لا يراه الطلاب بعد ذلك. ويرى المعلم ملاحظتك، ويستطيع حذفه وتكوين غيره.',
          submit: (note) => view.post('admin/exams/return', { code: exam.code, note }),
          done: 'أُعيد الاختبار إلى المعلم مع ملاحظتك.',
        }),
      );
    };
  }
  return el;
}

/** Reads the questions only when asked: an exam may draw on ten files. */
async function showQuestions(view, exam, box) {
  if (box.childElementCount) return;
  box.innerHTML = '<p class="muted">جارٍ التحميل...</p>';
  const files = new Map();
  await Promise.all(
    [...new Set(exam.questions.map((k) => k.split('#')[0]))].map(async (id) => {
      files.set(id, await view.readRepo(`data/exams/${id}.json`).catch(() => null));
    }),
  );
  box.innerHTML = exam.questions
    .map((key, i) => {
      const [id, at] = key.split('#');
      const q = files.get(id)?.questions[Number(at)];
      return `<div class="exam-question"><b>سؤال ${i + 1}</b>${q ? view.bodyHtml(q) : '<p class="muted">تعذرت قراءة السؤال.</p>'}</div>`;
    })
    .join('');
}
