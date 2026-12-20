import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { test } from 'node:test';

import { normalizeAr } from '../src/normalize.ts';

const samples = [
  'وَالكِتابُ بالمدرسةِ للطالبِ أَنَّ إِسلام ٢٠٢٤ مستشفى مسؤول قائمة الحثّ H2O f(x)',
  'قانونُ فارادي في الحثّ الكهرومغناطيسيّ',
  'الـمـتـجـهـات  و_القوى',
];

test('Arabic normaliser matches the Python ingest tool', () => {
  const py = execFileSync('python3', ['-I', '-c', `
import json, sys
sys.path.insert(0, "../tool")
from ingest_book import normalize
print(json.dumps([normalize(s) for s in json.load(sys.stdin)], ensure_ascii=False))
`], { input: JSON.stringify(samples), cwd: new URL('..', import.meta.url).pathname }).toString();
  assert.deepEqual(samples.map(normalizeAr), JSON.parse(py));
});

test('normaliser strips diacritics, hamza forms and the article', () => {
  assert.equal(normalizeAr('وَالكِتابُ أَنَّ مسؤول'), 'كتاب ان مسوول');
});
