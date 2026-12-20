import assert from 'node:assert/strict';
import { test } from 'node:test';

import { buildTree, InputError, MAX_NODES, mindmapContent } from '../src/mindmap.ts';

test('flat node list becomes a tree', () => {
  const map = buildTree({
    title: 'الحث الكهرومغناطيسي',
    nodes: [
      { id: 1, parent: 0, label: 'الحث الكهرومغناطيسي', note: '' },
      { id: 2, parent: 1, label: 'قانون فارادي', note: 'ε = -N ΔΦ/Δt' },
      { id: 3, parent: 1, label: '**قانون لنز**', note: 'قانون لنز' },
      { id: 4, parent: 2, label: 'التدفق المغناطيسي', note: '' },
      { id: 5, parent: 99, label: 'يتيم', note: '' },
      { id: 6, parent: 7, label: 'أب لاحق', note: '' },
      { id: 7, parent: 6, label: 'دورة', note: '' },
      { id: 8, parent: 1, label: '  ', note: 'بلا عنوان' },
    ],
  });
  assert.ok(map);
  assert.equal(map.title, 'الحث الكهرومغناطيسي');
  const labels = map.root.children.map((c) => c.label);
  assert.deepEqual(labels, ['قانون فارادي', 'قانون لنز', 'يتيم', 'أب لاحق']);
  assert.equal(map.root.children[0].note, 'ε = -N ΔΦ/Δt');
  assert.equal(map.root.children[1].note, undefined, 'note equal to the label is dropped');
  assert.equal(map.root.children[0].children[0].label, 'التدفق المغناطيسي');
  assert.equal(map.root.children[3].children[0].label, 'دورة');
});

test('no usable map gives null', () => {
  assert.equal(buildTree({ title: '', nodes: [] }), null);
  assert.equal(buildTree({ title: 'x', nodes: [{ id: 1, parent: 0, label: 'وحده', note: '' }] }), null);
  assert.equal(buildTree(null), null);
});

test('node count is capped', () => {
  const nodes = Array.from({ length: 200 }, (_, i) => ({ id: i + 1, parent: i ? 1 : 0, label: `n${i}`, note: '' }));
  const map = buildTree({ title: 't', nodes })!;
  assert.equal(map.root.children.length, MAX_NODES - 1);
});

test('request content: image, pdf, text and errors', () => {
  const img = mindmapContent({ file: { media_type: 'image/jpeg', data: 'QUJD' } });
  assert.equal(img[0].type, 'image');
  assert.equal(img.at(-1)!.type, 'text');
  const pdf = mindmapContent({ file: { media_type: 'application/pdf', data: 'QUJD' }, text: 'الوحدة الثانية' });
  assert.equal(pdf[0].type, 'document');
  assert.match((pdf[1] as any).text, /الوحدة الثانية/);
  const txt = mindmapContent({ text: 'الخلية هي الوحدة الأساسية في بناء جسم الكائن الحي' });
  assert.equal(txt.length, 1);
  const err = (body: unknown, status: number) =>
    assert.throws(() => mindmapContent(body), (e) => e instanceof InputError && e.status === status);
  err({}, 400);
  err({ text: 'قصير' }, 400);
  err({ file: { media_type: 'text/html', data: 'QUJD' } }, 415);
  err({ file: { media_type: 'image/png', data: '<script>' } }, 400);
  err({ text: 'x'.repeat(30000) }, 413);
});
