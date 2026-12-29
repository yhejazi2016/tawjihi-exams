import assert from 'node:assert/strict';
import { test } from 'node:test';

import { regionContext } from '../src/region.ts';

test('says nothing when the app did not give a known region', () => {
  for (const r of [undefined, null, 'jordan', 5, {}]) assert.equal(regionContext(r, ['x']), null);
});

test('the West Bank has no exempt topics, whatever is sent', () => {
  assert.doesNotMatch(regionContext('westbank', ['السيكلترون'])!, /السيكلترون/);
});

test('lists the exempt topics of a Gaza student, within limits', () => {
  assert.match(regionContext('gaza', ['السيكلترون', 7, ' '])!, /:\n- السيكلترون$/);
  const long = regionContext('gaza', Array(100).fill('أ\n'.repeat(500)))!.split('\n');
  assert.equal(long.length, 41);
  assert.ok(long.every((l) => l.length <= 152));
});

test('tells an empty list from a missing one', () => {
  assert.match(regionContext('gaza', [])!, /لا توجد في قائمة التطبيق/);
  assert.match(regionContext('gaza', undefined)!, /لم تُحدَّد المادة/);
});
