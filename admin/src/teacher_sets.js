// Puts a question a teacher wrote into an ordinary exam file, so the app
// treats it like any other question. Files are filled in order, and questions
// are only ever added at the end: students' saved answers point to a
// question by its place in the file.

export const SET_SIZE = 20;
const SOURCE = 'أسئلة كتبها معلمون مشاركون في التطبيق وراجعناها قبل نشرها. ليست من امتحانات الوزارة، ولا تمثّل وزارة التربية والتعليم.';

/** Ids of a subject's teacher sets, oldest first. */
export function teacherSets(index, subject) {
  const re = new RegExp(`^${subject}-(\\d{4})-teachers-(\\d+)$`);
  const s = index.subjects.find((x) => x.id === subject);
  if (!s) throw new Error('المبحث غير موجود في التطبيق');
  return s.exams
    .map((e) => ({ id: e.id, m: re.exec(e.id) }))
    .filter((e) => e.m)
    .map(({ id, m }) => ({ id, year: Number(m[1]), n: Number(m[2]) }))
    .sort((a, b) => a.year - b.year || a.n - b.n);
}

/** Where a teacher's question was published already, or null. */
export function findPublished(exams, submission) {
  for (const exam of exams) {
    const q = exam.questions.find((x) => x.submission === submission);
    if (q) return { exam: exam.id, question: q.id };
  }
  return null;
}

/**
 * The files to commit. `exams` holds the subject's teacher sets by id, and
 * `image` is the base64 of a JPEG or null.
 */
export function addToSet({ index, exams, subject, submission, question, image, repo, year }) {
  const last = teacherSets(index, subject).filter((s) => s.year === year).at(-1);
  const open = last && exams.get(last.id).questions.length < SET_SIZE ? exams.get(last.id) : null;
  const n = open ? last.n : (last?.n ?? 0) + 1;
  const exam = open
    ? structuredClone(open)
    : {
        id: `${subject}-${year}-teachers-${n}`,
        subject,
        title: `أسئلة المعلمين - المجموعة ${n}`,
        year,
        session: '',
        type: 'trial',
        duration: 0,
        source: SOURCE,
        questions: [],
      };
  const id = Math.max(0, ...exam.questions.map((q) => q.id)) + 1;
  const files = [];
  const next = { id, ...question, submission };
  if (image) {
    const path = `data/images/${exam.id}-q${id}.jpg`;
    files.push({ path, base64: image });
    next.image = `https://raw.githubusercontent.com/${repo}/main/${path}`;
  }
  exam.questions.push(next);
  // Two minutes for a multiple-choice question, five for a written one.
  exam.duration = Math.max(5, exam.questions.reduce((t, q) => t + (q.type === 'written' ? 5 : 2), 0));

  const nextIndex = structuredClone(index);
  const list = nextIndex.subjects.find((s) => s.id === subject).exams;
  const summary = { id: exam.id, title: exam.title, year, session: '', type: 'trial', duration: exam.duration, count: exam.questions.length };
  const at = list.findIndex((e) => e.id === exam.id);
  if (at !== -1) list[at] = summary;
  else {
    // After the other exams of its year, as in exam.js.
    const older = list.findIndex((e) => e.year < year);
    list.splice(older === -1 ? list.length : older, 0, summary);
  }
  nextIndex.updated = new Date().toISOString().slice(0, 10);
  files.push(
    { path: `data/exams/${exam.id}.json`, text: JSON.stringify(exam, null, 2) + '\n' },
    { path: 'data/index.json', text: JSON.stringify(nextIndex, null, 2) + '\n' },
  );
  return { exam: exam.id, question: id, files };
}

/** A submitted row in the format of the exam files, without empty fields. */
export function toQuestion(row) {
  const q = {};
  if (row.unit) q.unit = row.unit;
  if (row.type === 'written') Object.assign(q, { type: 'written', text: row.text, model_answer: row.model_answer });
  else Object.assign(q, { text: row.text, options: row.options, answer: row.answer });
  if (row.explanation) q.explanation = row.explanation;
  return q;
}

/**
 * Redraws a picture as a JPEG. The repository is public, and a photo from a
 * phone may carry the place where it was taken; redrawing drops that.
 */
export async function cleanImage(dataUrl) {
  const img = new Image();
  img.src = dataUrl;
  try {
    await img.decode();
  } catch {
    throw new Error('تعذرت قراءة الصورة. أعد السؤال إلى المعلم ليرفقها من جديد.');
  }
  const scale = Math.min(1, 1600 / Math.max(img.naturalWidth, img.naturalHeight));
  const canvas = document.createElement('canvas');
  canvas.width = Math.round(img.naturalWidth * scale);
  canvas.height = Math.round(img.naturalHeight * scale);
  const g = canvas.getContext('2d');
  g.fillStyle = '#fff'; // behind transparent drawings
  g.fillRect(0, 0, canvas.width, canvas.height);
  g.drawImage(img, 0, 0, canvas.width, canvas.height);
  return canvas.toDataURL('image/jpeg', 0.88).split(',')[1];
}
