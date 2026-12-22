import assert from 'node:assert/strict';
import { test } from 'node:test';

import { alertText, findChat, sendAlert } from '../src/telegram.ts';

const index = {
  subjects: [
    { id: 'math', name: 'الرياضيات', exams: [] },
    { id: 'physics', name: 'الفيزياء', exams: [{ id: 'physics-2025-s1', title: 'الامتحان الوزاري 2025' }] },
  ],
};

test('alerts name the exam, and fall back to its id', () => {
  const report = { type: 'report', exam: 'physics-2025-s1', question: 3, kind: 'answer', note: 'الصحيح ب' } as const;
  const text = alertText(report, index);
  assert.match(text, /الفيزياء · الامتحان الوزاري 2025 · سؤال 3/);
  assert.match(text, /الإجابة المعتمدة خاطئة\n\nالصحيح ب$/);
  assert.match(alertText(report, null), /physics-2025-s1 · سؤال 3/);
  assert.match(alertText({ type: 'join', name: 'أحمد', school: '', subjects: 'math,physics' }, index), /المبحث: الرياضيات، الفيزياء$/);
});

test('only the private chat that sent the code is linked', () => {
  const m = (text: string, id: number, type = 'private') => ({ message: { text, chat: { id, type } } });
  const code = 'abc123abc123';
  assert.equal(findChat([m('/start', 1), m('hi', 2), m(`/start ${code}`, 3)], code), '3');
  assert.equal(findChat([m(` ${code} `, 4)], code), '4');
  assert.equal(findChat([m(`/start ${code}`, -5, 'group'), { edited_message: {} }], code), null);
});

test('a failing alert never throws', async () => {
  const broken = { prepare: () => { throw new Error('db'); } } as any;
  const alert = { type: 'join', name: 'أحمد', school: '', subjects: 'math' } as const;
  await sendAlert(alert, { DB: broken, GITHUB_REPO: 'a/b', ADMIN_URL: '', TELEGRAM_BOT_TOKEN: 'x' });
  await sendAlert(alert, { DB: broken, GITHUB_REPO: 'a/b', ADMIN_URL: '' });
});
