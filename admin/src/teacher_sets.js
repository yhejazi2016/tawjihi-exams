// Puts the questions teachers wrote into ordinary exam files, so the app
// treats them like any other question, and applies their corrections. Files are filled in order, and questions
// are only ever added at the end: students' saved answers point to a
// question by its place in the file.

export const SET_SIZE = 20;
const SOURCE = 'أسئلة وحلول كتبها معلمون مشاركون في التطبيق. ليست من امتحانات الوزارة، ولا تمثّل وزارة التربية والتعليم.';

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

/** Exam files needed to publish these rows. Corrections to a removed exam are left out. */
export function neededExams(index, rows) {
  const known = new Set(index.subjects.flatMap((s) => s.exams.map((e) => e.id)));
  const ids = rows.flatMap((r) => (r.edit_exam ? [r.edit_exam] : teacherSets(index, r.subject).map((s) => s.id)));
  return [...new Set(ids)].filter((id) => known.has(id));
}

/**
 * One commit for many questions. `exams` holds the files of neededExams by
 * id; each item is {row, question, image}, with the base64 of a JPEG or null.
 * Returns the files, where each question went, and the rows left out because
 * the question they correct has changed since.
 */
export async function buildCommit({ index, exams, items, repo, year, version }) {
  const next = structuredClone(index);
  const files = new Map([...exams].map(([id, exam]) => [id, structuredClone(exam)]));
  const changed = new Set();
  const images = [];
  const places = [];
  const stale = [];
  const addImage = (name, base64) => {
    const path = `data/images/${name}.jpg`;
    return { file: { path, base64 }, url: `https://raw.githubusercontent.com/${repo}/main/${path}` };
  };

  for (const { row, question, image } of items) {
    if (row.edit_exam) {
      const list = files.get(row.edit_exam)?.questions;
      const at = list?.findIndex((q) => q.id === row.edit_question) ?? -1;
      if (at === -1) {
        stale.push(row);
        continue;
      }
      const old = list[at];
      const corrected = { id: old.id, ...question };
      if (old.submission) corrected.submission = old.submission;
      const picture = image && addImage(`${row.edit_exam}-q${old.id}-t${row.id}`, image);
      if (picture) corrected.image = picture.url;
      else if (old.image && !row.image_removed) corrected.image = old.image;
      const [now, after] = await Promise.all([version(old), version(corrected)]);
      if (now === row.edit_version) {
        // Replaces an "ar" copy too: the teacher corrected the text students see.
        list[at] = corrected;
        changed.add(row.edit_exam);
        if (picture) images.push(picture.file);
      } else if (now !== after) {
        stale.push(row);
        continue;
      }
      places.push({ id: row.id, exam: row.edit_exam, question: old.id, version: after });
      continue;
    }

    const sets = teacherSets(next, row.subject);
    // Published before, but the server was not told: do not add it twice.
    const place = findPublished(sets.map((s) => files.get(s.id)), row.id);
    if (place) {
      places.push({ id: row.id, ...place });
      continue;
    }
    const last = sets.filter((s) => s.year === year).at(-1);
    let exam = last && files.get(last.id);
    if (!exam || exam.questions.length >= SET_SIZE) {
      const n = (last?.n ?? 0) + 1;
      exam = {
        id: `${row.subject}-${year}-teachers-${n}`,
        subject: row.subject,
        title: `أسئلة المعلمين - المجموعة ${n}`,
        year,
        session: '',
        type: 'trial',
        duration: 0,
        source: SOURCE,
        questions: [],
      };
      files.set(exam.id, exam);
    }
    const id = Math.max(0, ...exam.questions.map((q) => q.id)) + 1;
    const added = { id, ...question, submission: row.id };
    if (image) {
      const picture = addImage(`${exam.id}-q${id}`, image);
      added.image = picture.url;
      images.push(picture.file);
    }
    exam.questions.push(added);
    // Two minutes for a multiple-choice question, five for a written one.
    exam.duration = Math.max(5, exam.questions.reduce((t, q) => t + (q.type === 'written' ? 5 : 2), 0));
    changed.add(exam.id);
    putSummary(next, exam);
    places.push({ id: row.id, exam: exam.id, question: id });
  }

  const out = [...images];
  for (const id of changed) out.push({ path: `data/exams/${id}.json`, text: JSON.stringify(files.get(id), null, 2) + '\n' });
  if (changed.size) {
    next.updated = new Date().toISOString().slice(0, 10);
    out.push({ path: 'data/index.json', text: JSON.stringify(next, null, 2) + '\n' });
  }
  return { files: out, places, stale };
}

function putSummary(index, exam) {
  const list = index.subjects.find((s) => s.id === exam.subject).exams;
  const { id, title, year, session, type, duration } = exam;
  const summary = { id, title, year, session, type, duration, count: exam.questions.length };
  const at = list.findIndex((e) => e.id === id);
  if (at !== -1) {
    list[at] = summary;
    return;
  }
  // After the other exams of its year, as in exam.js.
  const older = list.findIndex((e) => e.year < year);
  list.splice(older === -1 ? list.length : older, 0, summary);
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
