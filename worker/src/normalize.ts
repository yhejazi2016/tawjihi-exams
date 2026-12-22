const PREFIXES = ['وال', 'بال', 'فال', 'كال', 'لل', 'ال'];
const MAP: Record<string, string> = {
  'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ٱ': 'ا', 'ة': 'ه', 'ى': 'ي', 'ؤ': 'و', 'ئ': 'ي',
  '٠': '0', '١': '1', '٢': '2', '٣': '3', '٤': '4', '٥': '5', '٦': '6', '٧': '7', '٨': '8', '٩': '9',
};

/**
 * Light Arabic normaliser used for both indexing and searching.
 * Must stay identical to normalize() in tool/ingest_book.py.
 */
export function normalizeAr(text: string): string {
  const cleaned = text
    .replace(/[\u064B-\u065F\u0670\u0640]/g, '')
    .replace(/[أإآٱةىؤئ٠-٩]/g, (c) => MAP[c] ?? c)
    .toLowerCase();
  return cleaned
    .split(/[^\p{L}\p{N}]+/u)
    .filter(Boolean)
    .map((t) => {
      for (const p of PREFIXES) {
        if (t.startsWith(p) && [...t].length - [...p].length >= 2) return t.slice(p.length);
      }
      return t;
    })
    .join(' ');
}
