import assert from 'node:assert/strict';
import { test } from 'node:test';

import { citedPages, listSources } from '../src/sources.ts';

test('finds the pages a reply mentions, in either digits', () => {
  assert.deepEqual([...citedPages('(كتاب الفيزياء، ص 5) ثم (ص ٤ و ٩) و(ص ٤٢ و ص ٤٥)')], [5, 4, 9, 42, 45]);
  assert.deepEqual([...citedPages('الصفحات 3، 4 وكذلك ص ١٠-١٢')], [3, 4, 10, 11, 12]);
  assert.deepEqual([...citedPages('الناتج ص = ٣ والخاص 7 لا علاقة له')], []);
});

test('lists each book once, with only the pages used', () => {
  const math = [3, 0, 87, 182, 51, 9, 4].map((page) => ({ title: 'الرياضيات', page }));
  assert.deepEqual(listSources(math, 'متوسط التغير (ص ٤) والقواعد (ص ٩ و ص ٥١)'), [{ title: 'الرياضيات', page: '4، 9، 51' }]);
  assert.deepEqual(listSources([...math.slice(0, 2), { title: 'الفيزياء', page: 8 }], 'بلا صفحات'), [
    { title: 'الرياضيات', page: '0، 3' },
    { title: 'الفيزياء', page: '8' },
  ]);
  assert.deepEqual(listSources([], 'ص 5'), []);
});
