#!/usr/bin/env python3
"""Turn a textbook into an SQL file for the tutor's search index (Cloudflare D1).

Input is either a PDF with a real text layer, or a folder of per-page .txt files
named 1.txt, 2.txt, ... (for scanned books, or books whose text layer is garbled,
OCR'd first). Some textbooks (e.g. grade-12 math) store Arabic ligatures reversed,
so pdftotext gives "يف" for "في" and "عىل" for "على"; OCR those instead:

    pdftoppm -r 200 -gray -png book.pdf img/p
    for f in img/*.png; do n=$(basename $f .png | sed 's/p-0*//'); tesseract $f txt/$n -l ara+eng; done

    python3 tool/ingest_book.py book.pdf --id physics-12-1 --subject physics \
        --title "الفيزياء للصف الثاني عشر - الجزء الأول" --part "الجزء الأول" \
        --pdf-url https://github.com/yhejazi2016/tawjihi-exams/releases/download/books/physics-12-1.pdf \
    > worker/books/physics-12-1.sql

Commit the .sql file: on merge, GitHub Actions loads every file in worker/books/
into the database. Re-running replaces the book.
Needs `pdftotext` (poppler-utils) for PDFs.
"""

import argparse
import pathlib
import re
import subprocess
import sys

PREFIXES = ("وال", "بال", "فال", "كال", "لل", "ال")
_TRANS = str.maketrans({
    "أ": "ا", "إ": "ا", "آ": "ا", "ٱ": "ا",
    "ة": "ه", "ى": "ي", "ؤ": "و", "ئ": "ي",
    **{chr(0x0660 + i): str(i) for i in range(10)},
})
_DIACRITICS = re.compile("[\u064B-\u065F\u0670\u0640]")
_SPLIT = re.compile(r"[^\w]+|_")


def normalize(text: str) -> str:
    """Must stay identical to normalizeAr() in worker/src/normalize.ts."""
    text = _DIACRITICS.sub("", text).translate(_TRANS).lower()
    out = []
    for t in _SPLIT.split(text):
        if not t:
            continue
        for p in PREFIXES:
            if t.startswith(p) and len(t) - len(p) >= 2:
                t = t[len(p):]
                break
        out.append(t)
    return " ".join(out)


def clean(text: str) -> str:
    """Undo common pdftotext artefacts in the Palestinian textbooks."""
    text = re.sub("[\u202a-\u202e\u200e\u200f]", "", text)    # bidi controls
    text = re.sub("ال\ufffd([أإآ]) ", r"ال\1", text)             # "ال�إ شراف" -> "الإشراف"
    text = text.replace("\ufffd", "")
    # Diacritics come out detached ("ال ُّل َغ ُة"); drop them with the stray space.
    text = re.sub(" ?[\u064B-\u0652\u0670]+", "", text)
    return text.replace("\u0640", "")                             # tatweel


def pdf_pages(path: pathlib.Path) -> list[str]:
    raw = subprocess.run(["pdftotext", "-layout", "-enc", "UTF-8", str(path), "-"],
                         check=True, capture_output=True, text=True).stdout
    return raw.split("\f")


def txt_pages(folder: pathlib.Path) -> list[str]:
    files = sorted(folder.glob("*.txt"), key=lambda p: int(p.stem))
    pages = [""] * (int(files[-1].stem) if files else 0)
    for f in files:
        pages[int(f.stem) - 1] = f.read_text(encoding="utf-8")
    return pages


def chunks(page_text: str, size: int = 1500):
    """Split a page into paragraphs grouped up to ~size characters."""
    paras = [re.sub(r"[ \t]+", " ", p).strip() for p in re.split(r"\n\s*\n", page_text)]
    buf = ""
    for p in filter(None, paras):
        if buf and len(buf) + len(p) > size:
            yield buf
            buf = ""
        buf = f"{buf}\n{p}" if buf else p
    if buf:
        yield buf


def sql(value) -> str:
    if value is None:
        return "NULL"
    if isinstance(value, int):
        return str(value)
    return "'" + str(value).replace("'", "''") + "'"


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("source", type=pathlib.Path, help="PDF file or folder of N.txt pages")
    ap.add_argument("--id", required=True)
    ap.add_argument("--subject", required=True)
    ap.add_argument("--title", required=True)
    ap.add_argument("--grade", default="الثاني عشر")
    ap.add_argument("--part")
    ap.add_argument("--pdf-url")
    ap.add_argument("--page-offset", type=int, default=0,
                    help="subtract from the file page number to get the printed page number")
    a = ap.parse_args()

    pages = [clean(p) for p in (txt_pages(a.source) if a.source.is_dir() else pdf_pages(a.source))]
    print(f"DELETE FROM chunks_fts WHERE rowid IN (SELECT id FROM chunks WHERE book_id = {sql(a.id)});")
    print(f"DELETE FROM chunks WHERE book_id = {sql(a.id)};")
    print("INSERT OR REPLACE INTO books (id, subject, title, grade, part, pdf_url, pages) VALUES "
          f"({sql(a.id)}, {sql(a.subject)}, {sql(a.title)}, {sql(a.grade)}, {sql(a.part)}, "
          f"{sql(a.pdf_url)}, {len(pages)});")
    n = 0
    for i, text in enumerate(pages, start=1):
        for chunk in chunks(text):
            if len(normalize(chunk)) < 40:
                continue
            print("INSERT INTO chunks (book_id, page, text) VALUES "
                  f"({sql(a.id)}, {i - a.page_offset}, {sql(chunk)});")
            print(f"INSERT INTO chunks_fts (rowid, norm) VALUES (last_insert_rowid(), {sql(normalize(chunk))});")
            n += 1
    print(f"-- {n} chunks from {len(pages)} pages", file=sys.stderr)


if __name__ == "__main__":
    main()
