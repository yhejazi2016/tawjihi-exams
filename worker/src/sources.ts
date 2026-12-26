// The books and pages listed under a reply.

export interface Source {
  title: string;
  page: number;
}

const toNumber = (digits: string) => Number(digits.replace(/[٠-٩]/g, (d) => String(d.charCodeAt(0) - 0x660)));

/** Page numbers the reply mentions: "ص 5", "ص ٤ و ٩", "ص 3، 4", "ص ٣-٥". */
export function citedPages(reply: string): Set<number> {
  const pages = new Set<number>();
  for (const [, list] of reply.matchAll(/(?<!\p{L})(?:ص|صفحة|الصفحة|صفحات|الصفحات)\.?\s*([0-9٠-٩]+(?:\s*(?:،|,|-|–|و|إلى)\s*[0-9٠-٩]+)*)/gu)) {
    for (const [, from, to] of list.matchAll(/([0-9٠-٩]+)(?:\s*(?:-|–|إلى)\s*([0-9٠-٩]+))?/g)) {
      const a = toNumber(from);
      const b = to ? toNumber(to) : a;
      for (let p = a; p <= Math.min(b, a + 30); p++) pages.add(p);
      pages.add(b);
    }
  }
  return pages;
}

/**
 * One entry per book, with only the pages the reply mentions out of all those
 * the search returned; when it mentions none of them, all are kept. `page` is
 * text, which the apps already on students' phones show as it is.
 */
export function listSources(found: Iterable<Source>, reply: string): { title: string; page: string }[] {
  const all = [...found];
  const cited = citedPages(reply);
  const used = all.filter((s) => cited.has(s.page));
  const byBook = new Map<string, Set<number>>();
  for (const s of used.length ? used : all) {
    byBook.set(s.title, (byBook.get(s.title) ?? new Set()).add(s.page));
  }
  return [...byBook].map(([title, pages]) => ({ title, page: [...pages].sort((a, b) => a - b).join('، ') }));
}
