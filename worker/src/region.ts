const MAX_TOPICS = 40;
const MAX_TITLE_CHARS = 150;

/** Tells the tutor where the student studies, and which topics of the subject
 * they are exempt from. Null when the app did not say. */
export function regionContext(region: unknown, exempt: unknown): string | null {
  if (region === 'westbank') return 'منطقة الطالب: الضفة الغربية، والمنهاج كاملاً مطلوب منه.';
  if (region !== 'gaza') return null;
  const where = 'منطقة الطالب: غزة، ويدرس الرزم التعليمية.';
  if (!Array.isArray(exempt)) return `${where} لم تُحدَّد المادة، فلا توجد قائمة بالموضوعات غير المطلوبة.`;
  const titles = exempt
    .filter((t): t is string => typeof t === 'string')
    .map((t) => t.replace(/\s+/g, ' ').trim().slice(0, MAX_TITLE_CHARS))
    .filter(Boolean)
    .slice(0, MAX_TOPICS);
  if (!titles.length) return `${where} لا توجد في قائمة التطبيق موضوعات غير مطلوبة منه في هذه المادة.`;
  return [`${where} الموضوعات غير المطلوبة منه في هذه المادة:`, ...titles.map((t) => `- ${t}`)].join('\n');
}
