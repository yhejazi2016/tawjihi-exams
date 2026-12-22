// Turns a reviewed draft into the files the app reads, with the same checks
// as tool/validate_data.py so a bad exam never reaches the build.

const SESSION_NO = { 'الدورة الأولى': 1, 'الدورة الثانية': 2, 'الدورة الاستكمالية': 3 };

/** Same ids as the existing exams: <subject>-<year>-s<session>[-p<paper>]; trials get -trial-<n>. */
export function examId(index, subject, year, type, session) {
  const taken = new Set(index.subjects.flatMap((s) => s.exams.map((e) => e.id)));
  if (type === 'final' && SESSION_NO[session]) {
    const base = `${subject}-${year}-s${SESSION_NO[session]}`;
    if (!taken.has(base)) return base;
    for (let n = 2; ; n++) if (!taken.has(`${base}-p${n}`)) return `${base}-p${n}`;
  }
  for (let n = 1; ; n++) if (!taken.has(`${subject}-${year}-trial-${n}`)) return `${subject}-${year}-trial-${n}`;
}

export function validate(draft) {
  const errors = [];
  const m = draft.meta;
  if (!m.subject) errors.push('اختر المادة');
  if (!m.title?.trim()) errors.push('اكتب عنوان النموذج');
  if (!(m.year >= 2000 && m.year <= 2100)) errors.push('السنة غير صحيحة');
  if (!(m.duration > 0)) errors.push('المدة غير صحيحة');
  if (!draft.questions.length) errors.push('لا توجد أسئلة');
  draft.questions.forEach((q, i) => {
    const n = i + 1;
    if (!q.text.trim() && !q.image) errors.push(`السؤال ${n}: النص فارغ`);
    const opts = q.options.map((o) => o.trim());
    if (opts.length < 2) errors.push(`السؤال ${n}: يحتاج خيارين على الأقل`);
    if (opts.some((o) => !o)) errors.push(`السؤال ${n}: يوجد خيار فارغ`);
    if (!(q.answer >= 0 && q.answer < opts.length)) errors.push(`السؤال ${n}: حدد الإجابة الصحيحة`);
  });
  return errors;
}

const AI_NOTE = 'الإجابات والحلول من إعداد الذكاء الاصطناعي وليست مفتاح الإجابات الرسمي، ولا تتحمل وزارة التربية والتعليم أي مسؤولية عنها.';

// Same wording the existing exams use when answers were not from the ministry key.
function sourceText(source, questions) {
  let s = source.trim();
  if (questions.some((q) => q.source === 'solved') && !s.includes('الذكاء الاصطناعي')) s = s ? `${s} ${AI_NOTE}` : AI_NOTE;
  return s || undefined;
}

/** Builds the exam file, the updated index and any question images. */
export function buildFiles(draft, index, repo, branch = 'main') {
  const m = draft.meta;
  const id = examId(index, m.subject, m.year, m.type, m.session);
  const images = [];
  const questions = draft.questions.map((q, i) => {
    const out = { id: i + 1 };
    if (q.unit.trim()) out.unit = q.unit.trim();
    out.text = q.text.trim();
    if (q.image) {
      const ext = q.image.mime.split('/')[1].replace('jpeg', 'jpg');
      const path = `data/images/${id}-q${i + 1}.${ext}`;
      images.push({ path, base64: q.image.base64 });
      out.image = `https://raw.githubusercontent.com/${repo}/${branch}/${path}`;
    }
    out.options = q.options.map((o) => o.trim());
    out.answer = q.answer;
    if (q.explanation.trim()) out.explanation = q.explanation.trim();
    return out;
  });
  const exam = {
    id,
    subject: m.subject,
    title: m.title.trim(),
    year: m.year,
    session: m.session,
    type: m.type,
    duration: m.duration,
    source: sourceText(m.source, draft.questions),
    questions,
  };
  const summary = { id, title: exam.title, year: m.year, session: m.session, type: m.type, duration: m.duration, count: questions.length };
  const next = structuredClone(index);
  const subject = next.subjects.find((s) => s.id === m.subject);
  // Newest years first; keep the existing order and put the new exam after others of its year.
  const at = subject.exams.findIndex((e) => e.year < m.year);
  subject.exams.splice(at === -1 ? subject.exams.length : at, 0, summary);
  next.updated = new Date().toISOString().slice(0, 10);
  return {
    id,
    files: [
      { path: `data/exams/${id}.json`, text: JSON.stringify(exam, null, 2) + '\n' },
      { path: 'data/index.json', text: formatIndex(next) },
      ...images,
    ],
  };
}

/** Same layout as data/index.json: two-space JSON, all keys kept. */
export function formatIndex(index) {
  return JSON.stringify(index, null, 2) + '\n';
}
