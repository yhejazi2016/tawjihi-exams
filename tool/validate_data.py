"""Checks data/index.json and every exam file before the app is built,
so a typo in a new exam fails the build instead of the app."""
import json
import pathlib
import re
import sys

root = pathlib.Path(__file__).resolve().parent.parent / "data"
errors = []
# Wording that sends the student to a picture, not to a table typed in the text.
FIGURE = re.compile("(الشكل|الرسم|الصورة) (المجاور|المجاورة|المرفق|المرفقة|الآتي الذي|في الورقة)|كما في الشكل")
index = json.loads((root / "index.json").read_text(encoding="utf-8"))
branches = {b["id"] for b in index["branches"]}

for subject in index["subjects"]:
    for b in subject["branches"]:
        if b not in branches:
            errors.append(f"{subject['id']}: unknown branch {b}")
    for summary in subject["exams"]:
        path = root / "exams" / f"{summary['id']}.json"
        if not path.exists():
            errors.append(f"{summary['id']}: missing file {path.name}")
            continue
        exam = json.loads(path.read_text(encoding="utf-8"))
        if exam["subject"] != subject["id"]:
            errors.append(f"{summary['id']}: subject is {exam['subject']}, expected {subject['id']}")
        if summary["type"] not in ("trial", "final"):
            errors.append(f"{summary['id']}: type must be trial or final")
        qs = exam["questions"]
        if summary.get("count") != len(qs):
            errors.append(f"{summary['id']}: index says {summary.get('count')} questions, file has {len(qs)}")
        for n, q in enumerate(qs, 1):
            image = q.get("image")
            if image and "/data/images/" in image and not (root / "images" / image.rsplit("/", 1)[1]).exists():
                errors.append(f"{summary['id']} Q{n}: missing image {image}")
            if not image and FIGURE.search(q["text"]):
                print(f"Warning: {summary['id']} Q{n} refers to a figure but has no image")
            kind = q.get("type", "mcq")
            if kind == "written":
                if not str(q.get("model_answer", "")).strip():
                    errors.append(f"{summary['id']} Q{n}: written question needs model_answer")
                if q.get("options"):
                    errors.append(f"{summary['id']} Q{n}: written question must not have options")
                continue
            if kind != "mcq":
                errors.append(f"{summary['id']} Q{n}: unknown type {kind}")
                continue
            if len(q["options"]) < 2:
                errors.append(f"{summary['id']} Q{n}: needs at least 2 options")
            if not 0 <= q["answer"] < len(q["options"]):
                errors.append(f"{summary['id']} Q{n}: answer index {q['answer']} out of range")

if errors:
    print("\n".join(errors))
    sys.exit(1)
print("Exam data OK")
