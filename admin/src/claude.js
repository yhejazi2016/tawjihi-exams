// Sends the uploaded exam files to Claude and gets back questions in the
// app's format. Runs in the admin's browser with their own API key.
import Anthropic from '@anthropic-ai/sdk';

export const MODEL = 'claude-opus-5-5';

const QUESTION_SCHEMA = {
  type: 'object',
  additionalProperties: false,
  required: ['questions', 'notes'],
  properties: {
    questions: {
      type: 'array',
      items: {
        type: 'object',
        additionalProperties: false,
        required: ['number', 'unit', 'text', 'options', 'answer', 'answer_source', 'confidence', 'explanation', 'has_figure', 'figure_description'],
        properties: {
          number: { type: 'integer', description: 'Question number as printed on the paper' },
          unit: { type: 'string', description: 'Unit title in Arabic exactly as in the contents page of the Palestinian textbook, e.g. التكامل المحدود وتطبيقاته' },
          text: { type: 'string', description: 'Question stem, exactly as printed' },
          options: { type: 'array', items: { type: 'string' }, description: 'Answer choices in printed order, without the letter labels' },
          answer: { type: 'integer', description: 'Zero-based index of the correct option' },
          answer_source: { type: 'string', enum: ['key', 'solved'], description: 'key = taken from an answer key in the files; solved = you solved it' },
          confidence: { type: 'string', enum: ['high', 'low'], description: 'low if the scan is unclear, the question depends on a figure you cannot read, or you are unsure of the answer' },
          explanation: { type: 'string', description: 'Short worked solution in Arabic (one to three sentences)' },
          has_figure: { type: 'boolean', description: 'true if the question relies on a diagram, graph, table or picture' },
          figure_description: { type: 'string', description: 'Where the figure is (page) and what it shows; empty if none' },
        },
      },
    },
    notes: { type: 'string', description: 'Anything the reviewer must know, in Arabic: skipped questions, unreadable parts, doubts. Empty if none.' },
  },
};

const SYSTEM = `You convert scanned Palestinian Tawjihi papers (الثانوية العامة / الإنجاز, Palestinian Ministry of Education curriculum) into structured multiple-choice questions for a student practice app. The curriculum and papers are Palestinian; never describe them as Jordanian and never use Jordanian curriculum terms or unit names.

Rules:
- Palestinian papers usually group several multiple-choice items (فقرات الاختيار من متعدد) inside larger numbered questions. Extract every multiple-choice item from every question, in order. Keep the Arabic wording exactly as printed; fix only obvious OCR noise.
- Remove the option labels (أ، ب، ج، د or a, b, c, d) from the option text, and keep the printed order.
- Write math and science notation as plain Unicode text the way a student reads it, e.g. f′(x) = 3x² − 2, ∫₀² 2x dx, √3, π, H₂SO₄, 10⁻³. Never use LaTeX or Markdown.
- If the files include an answer key, take the answer from it and set answer_source to "key". Otherwise solve the question carefully and set answer_source to "solved".
- Write a short explanation of the solution in Arabic for every question.
- Questions that are not multiple choice (essay, fill-in, multi-part): leave them out and list their numbers in notes.
- If a question relies on a figure, set has_figure and describe where it is so the reviewer can attach a picture of it.
- Set confidence to "low" whenever anything is uncertain. The reviewer checks low-confidence questions first.`;

export async function extractQuestions({ apiKey, files, meta, subjectName, notes, onProgress, signal }) {
  const client = new Anthropic({ apiKey, dangerouslyAllowBrowser: true });

  const content = [];
  for (const f of files) {
    const data = await fileToBase64(f);
    if (f.type === 'application/pdf') {
      content.push({ type: 'document', source: { type: 'base64', media_type: 'application/pdf', data }, title: f.name });
    } else {
      content.push({ type: 'image', source: { type: 'base64', media_type: f.type, data } });
    }
  }
  const typeLabel = meta.type === 'final' ? 'وزاري (نهائي)' : 'تجريبي';
  content.push({
    type: 'text',
    text: `المادة: ${subjectName}\nالسنة: ${meta.year}\nالدورة: ${meta.session}\nنوع النموذج: ${typeLabel}\n` +
      (notes ? `ملاحظات من المشرف: ${notes}\n` : '') +
      '\nExtract the questions from the files above.',
  });

  const stream = client.beta.messages.stream(
    {
      model: MODEL,
      max_tokens: 64000,
      betas: ['server-side-fallback-2026-07-01'],
      fallbacks: 'default',
      thinking: { type: 'adaptive' },
      output_config: { effort: 'high', format: { type: 'json_schema', schema: QUESTION_SCHEMA } },
      system: SYSTEM,
      messages: [{ role: 'user', content }],
    },
    { signal },
  );

  let chars = 0;
  stream.on('text', (delta) => {
    chars += delta.length;
    onProgress?.(chars);
  });

  const message = await stream.finalMessage();
  if (message.stop_reason === 'refusal') {
    throw new Error('رفض Claude معالجة هذه الملفات. جرّب ملفات أخرى أو قسّمها.');
  }
  if (message.stop_reason === 'max_tokens') {
    throw new Error('النموذج طويل جداً ولم يكتمل الاستخراج. قسّم الملف إلى أجزاء وارفع كل جزء على حدة.');
  }
  const text = message.content.filter((b) => b.type === 'text').map((b) => b.text).join('');
  let parsed;
  try {
    parsed = JSON.parse(text);
  } catch {
    throw new Error('وصل رد غير مكتمل من Claude. أعد المحاولة.');
  }
  return { ...parsed, usage: message.usage };
}

export async function checkKey(apiKey) {
  const client = new Anthropic({ apiKey, dangerouslyAllowBrowser: true });
  await client.models.retrieve(MODEL);
}

export function fileToBase64(file) {
  return new Promise((resolve, reject) => {
    const r = new FileReader();
    r.onload = () => resolve(String(r.result).split(',')[1]);
    r.onerror = () => reject(r.error);
    r.readAsDataURL(file);
  });
}
