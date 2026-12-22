import assert from 'node:assert/strict';
import { test } from 'node:test';

import { MAX_REPLY, parseAiReport } from '../src/ai_reports.ts';
import { alertText } from '../src/telegram.ts';

const good = { device: 'abcdefgh1234', kind: 'offensive', question: ' س ', reply: ' رد ', note: '' };

test('a valid flag is trimmed', () => {
  assert.deepEqual(parseAiReport(good), { ...good, question: 'س', reply: 'رد' });
  assert.equal(parseAiReport({ ...good, reply: 'x'.repeat(20000) }).reply.length, MAX_REPLY);
});

test('bad flags are refused', () => {
  for (const bad of [null, { ...good, device: '' }, { ...good, kind: 'spam' }, { ...good, reply: ' ' }, { ...good, reply: 5 }]) {
    assert.throws(() => parseAiReport(bad), { status: 400 });
  }
});

test('the alert does not carry the conversation', () => {
  assert.equal(alertText({ type: 'ai', kind: 'offensive', note: 'ملاحظة' }, null), '🚩 بلاغ عن رد من المعلم الذكي\nالنوع: رد مسيء أو غير لائق\n\nملاحظة');
});
