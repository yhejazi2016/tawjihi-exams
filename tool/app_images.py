#!/usr/bin/env python3
"""Makes the small copies of the question pictures that ship inside the app.

data/images/ holds the full pictures, which installed apps download from
GitHub. data/app_images/ holds a WebP copy of each, about an eighth of the
size, so that questions show their pictures without internet.

    python3 tool/app_images.py        # only the pictures that have no copy yet
    python3 tool/app_images.py --all  # every picture (what the release build does)
"""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

from PIL import Image

DATA = Path(__file__).resolve().parent.parent / "data"
SOURCE, TARGET = DATA / "images", DATA / "app_images"


def convert(name):
    with Image.open(SOURCE / name) as image:
        mode = "RGBA" if "A" in image.getbands() or "transparency" in image.info else "RGB"
        image.convert(mode).save(TARGET / f"{name}.webp", "WEBP", quality=75, method=5)


def main():
    TARGET.mkdir(exist_ok=True)
    names = {p.name for p in SOURCE.iterdir() if p.is_file() and not p.name.startswith(".")}
    for copy in TARGET.glob("*.webp"):
        if copy.stem not in names:
            copy.unlink()
    todo = sorted(n for n in names if "--all" in sys.argv[1:] or not (TARGET / f"{n}.webp").exists())
    with ProcessPoolExecutor() as pool:
        list(pool.map(convert, todo, chunksize=8))
    size = sum(p.stat().st_size for p in TARGET.iterdir())
    print(f"{len(todo)} pictures converted, {len(names)} in the app, {size / 1048576:.1f} MB")


if __name__ == "__main__":
    main()
