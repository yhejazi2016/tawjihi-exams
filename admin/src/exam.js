// Turns a reviewed draft into the files the app reads, with the same checks
// as tool/validate_data.py so a bad exam never reaches the build.

export function examId(index, subject, year, type) {
  const taken = new Set(index.subjects.flatMap((s) => s.exams.map((e) => e.id)));
  const base = `${subject}-${year}-${type}`;
  for (let n = 1; ; n++) {
    const id = `${base}-${n}`;
    if (!taken.has(id)) return id;
  }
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

/** Builds the exam file, the updated index and any question images. */
export function buildFiles(draft, index, repo, branch = 'main') {
  const m = draft.meta;
  const id = examId(index, m.subject, m.year, m.type);
  const images = [];
  const questions = draft.questions.map((q, i) => {
    const out = { id: i + 1 };
    if (q.unit.trim()) out.unit = q.unit.trim();
    out.text = q.text.trim();
    if (q.image) {
      const ext = q.image.mime.split('/')[1].replace('jpeg', 'jpg');
      const path = `data/images/${id}/q${i + 1}.${ext}`;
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
    source: m.source.trim() || undefined,
    questions,
  };
  const summary = { id, title: exam.title, year: m.year, session: m.session, type: m.type, duration: m.duration, count: questions.length };
  const next = structuredClone(index);
  const subject = next.subjects.find((s) => s.id === m.subject);
  subject.exams.push(summary);
  subject.exams.sort((a, b) => b.year - a.year || a.title.localeCompare(b.title, 'ar'));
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

/** Same layout as the hand-written index.json: one line per exam. */
export function formatIndex(index) {
  const line = (o) => JSON.stringify(o).replace(/,"/g, ', "').replace(/":/g, '": ').replace(/^\{/, '{ ').replace(/\}$/, ' }');
  const subject = (s) => {
    const { exams, ...rest } = s;
    if (!exams.length) return `    ${line({ ...rest, exams: [] }).replace('"exams": []', '"exams": []')}`;
    const head = Object.entries(rest).map(([k, v]) => `      ${JSON.stringify(k)}: ${JSON.stringify(v).replace(/","/g, '", "')}`);
    return `    {\n${head.join(',\n')},\n      "exams": [\n${exams.map((e) => `        ${line(e)}`).join(',\n')}\n      ]\n    }`;
  };
  return `{
  "version": ${index.version},
  "updated": ${JSON.stringify(index.updated)},
  "branches": [
${index.branches.map((b) => `    ${line(b)}`).join(',\n')}
  ],
  "subjects": [
${index.subjects.map(subject).join(',\n')}
  ]
}
`;
}
