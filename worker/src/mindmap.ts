// Mind maps: turn a photo of a lesson, a PDF, or a pasted explanation into a
// concept map (خارطة مفاهيمية) the app draws as a tree.
//
//   POST /mindmap {device, subject?, text?, file?: {media_type, data}}  ->  {title, root}
//
// Claude answers with a flat list of nodes (id + parent id) through structured
// outputs; the worker checks it and turns it into a nested tree.

import type {
  BetaContentBlockParam,
  BetaTextBlockParam,
} from '@anthropic-ai/sdk/resources/beta/messages/messages';

export const MAX_TEXT_CHARS = 20000;
/** Base64 characters, about 4.5 MB of image or PDF. */
export const MAX_FILE_CHARS = 6_000_000;
export const MAX_NODES = 60;
const MAX_LABEL = 80;
const MAX_NOTE = 240;

const IMAGE_TYPES = ['image/jpeg', 'image/png', 'image/webp', 'image/gif'] as const;
type ImageType = (typeof IMAGE_TYPES)[number];

export const MINDMAP_INSTRUCTIONS = `You turn study material for Palestinian Tawjihi (grade 12, Palestinian curriculum of the Palestinian Ministry of Education) students into a concept map (خارطة مفاهيمية), like the mind maps students draw to revise.

The material is a photo of a textbook page, notebook or board, a PDF, or a pasted explanation. Read all of it, including handwriting, tables, diagrams and formulas.

Build the map:
- Node 1 is the central topic (the lesson or unit title) and has parent 0. Every other node has the id of its parent. Ids are 1, 2, 3, ... in reading order, and a parent always comes before its children.
- Give the centre 3 to 7 main branches (the main ideas or sections), then sub-branches for the key concepts, types, laws, causes and results, steps, examples. Go at most 4 levels deep below the centre and use at most ${MAX_NODES} nodes in total. Cover everything important in the material, and nothing that is not in it.
- label: the concept itself in 1 to 6 words, as a student would write on a mind map, never a full sentence.
- note: optional, one short line that helps revision: a definition, a formula, a unit, or a short example. Leave it empty when the label says enough.
- Write in clear Modern Standard Arabic, using the terms of the Palestinian textbooks, even if the material is in English (keep English only for English-language lessons). Write physics and chemistry in Latin notation (F = m a, H2O). Write math in the Arabic symbols of the Palestinian math textbooks with the digits ٠-٩ (ق(س) = س^٢، ق′(س)، ∫ ق(س) دس، نها، جا، جتا، لو هـ س), never in Latin letters. Plain text only, no Markdown.
- title: a short title for the whole map, usually the central topic.

If the material is not study material at all, or is unreadable, return an empty title and no nodes.`;

export const MINDMAP_SCHEMA = {
  type: 'object',
  properties: {
    title: { type: 'string' },
    nodes: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          id: { type: 'integer' },
          parent: { type: 'integer' },
          label: { type: 'string' },
          note: { type: 'string' },
        },
        required: ['id', 'parent', 'label', 'note'],
        additionalProperties: false,
      },
    },
  },
  required: ['title', 'nodes'],
  additionalProperties: false,
} as const;

export interface MindNode {
  label: string;
  note?: string;
  children: MindNode[];
}

export interface MindMap {
  title: string;
  root: MindNode;
}

// No constructor parameter properties: tests run this file with node's type stripping.
export class InputError extends Error {
  readonly status: number;
  constructor(status: number, message: string) {
    super(message);
    this.status = status;
  }
}

/** Builds the user turn from the request body: the file (if any) then the text. */
export function mindmapContent(body: any): BetaContentBlockParam[] {
  const text = typeof body?.text === 'string' ? body.text.trim() : '';
  if (text.length > MAX_TEXT_CHARS) throw new InputError(413, 'النص طويل جداً. قسّمه إلى دروس أقصر');

  const content: BetaContentBlockParam[] = [];
  const file = body?.file;
  if (file != null) {
    const type = String(file.media_type ?? '');
    const data = typeof file.data === 'string' ? file.data.replace(/\s/g, '') : '';
    if (!data || !/^[A-Za-z0-9+/]+=*$/.test(data)) throw new InputError(400, 'الملف غير صالح');
    if (data.length > MAX_FILE_CHARS) throw new InputError(413, 'الملف كبير جداً. اختر صورة أصغر أو صفحات أقل');
    if ((IMAGE_TYPES as readonly string[]).includes(type)) {
      content.push({ type: 'image', source: { type: 'base64', media_type: type as ImageType, data } });
    } else if (type === 'application/pdf') {
      content.push({ type: 'document', source: { type: 'base64', media_type: 'application/pdf', data } });
    } else {
      throw new InputError(415, 'نوع الملف غير مدعوم. استخدم صورة أو PDF أو نصاً');
    }
  }
  if (!content.length && text.length < 20) throw new InputError(400, 'أرسل صورة أو ملفاً أو نصاً أطول قليلاً');

  const ask = content.length
    ? 'حوّل هذه المادة إلى خارطة مفاهيمية.' + (text ? `\n\nملاحظة من الطالب أو نص إضافي:\n${text}` : '')
    : `حوّل هذا الشرح إلى خارطة مفاهيمية:\n\n${text}`;
  content.push({ type: 'text', text: ask } satisfies BetaTextBlockParam);
  return content;
}

const clean = (v: unknown, max: number) =>
  typeof v === 'string' ? v.replace(/\*\*|__|^#+\s*/g, '').replace(/\s+/g, ' ').trim().slice(0, max) : '';

/**
 * Turns Claude's flat node list into a tree. Nodes whose parent is missing or
 * comes later (which would allow cycles) hang from the root; extra nodes and
 * empty labels are dropped. Returns null when there is no usable map.
 */
export function buildTree(raw: any): MindMap | null {
  const list: any[] = Array.isArray(raw?.nodes) ? raw.nodes : [];
  const byId = new Map<number, MindNode>();
  let root: MindNode | null = null;
  for (const n of list) {
    if (byId.size >= MAX_NODES) break;
    const label = clean(n?.label, MAX_LABEL);
    const id = Number(n?.id);
    if (!label || !Number.isInteger(id) || byId.has(id)) continue;
    const note = clean(n?.note, MAX_NOTE);
    const node: MindNode = { label, ...(note && note !== label ? { note } : {}), children: [] };
    if (!root) {
      root = node;
    } else {
      (byId.get(Number(n?.parent)) ?? root).children.push(node);
    }
    byId.set(id, node);
  }
  if (!root || !root.children.length) return null;
  const title = clean(raw?.title, MAX_LABEL) || root.label;
  return { title, root };
}
