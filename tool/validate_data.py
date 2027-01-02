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


# The tables of the design exercise in lib/access.dart.
DESIGNS = {"clinic", "library", "courses", "weather"}


def access_errors(lab):
    """A query of the Access lab. test/access_test.dart also runs each one."""
    table = lab.get("table") or {}
    fields, rows = table.get("fields") or [], table.get("rows") or []
    if not str(table.get("name", "")).strip() or not fields or not rows:
        return ["the experiment needs a table with a name, fields and rows"]
    if any(len(r) != len(fields) for r in rows):
        return ["a row of the experiment's table does not fit its fields"]
    used = [*lab.get("show", []), *(f for k in ("sort", "criteria", "or", "to") for f in lab.get(k, {}))]
    unknown = [f for f in used if f not in fields]
    if unknown:
        return [f"the experiment's table has no field {', '.join(unknown)}"]
    if any(v not in ("asc", "desc") for v in lab.get("sort", {}).values()):
        return ["sort in the experiment must be asc or desc"]
    if (lab["kind"] == "access-update") != bool(lab.get("to")):
        return ["only an update query has, and needs, new values in \"to\""]
    return []


def mag_force_errors(lab):
    """A run of the magnetic force lab; with E it is the velocity selector."""
    if not all(isinstance(lab.get(k), (int, float)) for k in ("q", "m", "v", "B")) or not lab["q"]:
        return ["the experiment needs q (not zero), m, v and B"]
    if min(lab["m"], lab["v"], lab["B"], lab.get("E", 1)) <= 0:
        return ["m, v, B and E in the experiment must be above zero"]
    if "E" in lab:
        return [] if not {"v_dir", "B_dir"} & set(lab) else ["the velocity selector has fixed directions"]
    if lab.get("v_dir") not in ("right", "left", "up", "down"):
        return ["v_dir in the experiment must be right, left, up or down"]
    if lab.get("B_dir") not in ("right", "left", "up", "down", "in", "out"):
        return ["B_dir in the experiment must be right, left, up, down, in or out"]
    return []


def acid_base_errors(lab):
    """An acid-base set-up. test/acid_base_test.dart also runs each one."""
    solution, add = lab.get("solution") or {}, lab.get("add") or {}
    amounts = [solution.get("ml"), *([] if solution.get("type") == "water" else [solution.get("c")])]
    amounts += [add.get("mol")] if "mol" in add else [add.get("c"), add.get("ml")]
    if any(not isinstance(v, (int, float)) or v <= 0 for v in amounts):
        return ["the experiment needs amounts above zero in solution and add"]
    if solution.get("type") not in ("water", "strong-acid", "strong-base", "weak-acid", "weak-base"):
        return [f"unknown solution type {solution.get('type')}"]
    if add.get("type") not in ("strong-acid", "strong-base", "weak-acid-salt", "weak-base-salt", "neutral-salt"):
        return [f"unknown type {add.get('type')} in add"]
    if lab.get("indicator", "universal") not in ("universal", "phenolphthalein"):
        return [f"unknown indicator {lab['indicator']}"]
    return []


def secant_errors(lab, subject):
    """Two points of a curve. test/secant_test.dart also checks each solution."""
    curve = lab.get("curve") or {}
    parts = {"poly": range(1, 5), "over": (2,), "root": (3,)}
    if lab.get("subject") != subject or subject not in ("math", "mathlit"):
        return [f"the experiment's subject must be {subject}, and only math has it"]
    if not any(k in curve for k in parts):
        return ["the experiment needs a curve with poly, over or root"]
    for k, sizes in parts.items():
        if k in curve and (len(curve[k]) not in sizes or not all(isinstance(x, (int, float)) for x in curve[k])):
            return [f"wrong numbers in the experiment's {k}"]
    if not isinstance(lab.get("from"), (int, float)) or not isinstance(lab.get("to", 0), (int, float)):
        return ["the experiment needs numbers in from and to"]
    if lab["from"] == lab.get("to"):
        return ["the experiment's two points must be apart"]
    return []


def circuit_errors(lab):
    """Three branches between two nodes. test/circuit_test.dart also checks each solution."""
    branches = lab.get("branches")
    if not isinstance(branches, list) or len(branches) != 3 or not all(isinstance(b, dict) for b in branches):
        return ["the circuit needs three branches"]
    if any(set(b) - {"e", "r", "R", "open"} for b in branches):
        return ["a branch of the circuit has only e, r, R and open"]
    if not all(isinstance(b.get(k, 0), (int, float)) for b in branches for k in ("e", "r", "R")):
        return ["e, r and R of the circuit must be numbers"]
    if any(b.get("r", 0) < 0 or b.get("R", 0) < 0 for b in branches):
        return ["resistances of the circuit must not be negative"]
    closed = [b for b in branches if not b.get("open")]
    if not closed or not any(b.get("e") for b in branches):
        return ["the circuit needs a battery and a closed branch"]
    if sum(b.get("r", 0) + b.get("R", 0) == 0 for b in closed) > 1:
        return ["two branches of the circuit have no resistance"]
    return []


def diptote_errors(lab):
    """A noun in a sentence. test/diptote_test.dart also checks that the lab has the word."""
    if not lab.get("word") or lab.get("case") not in ("raf", "nasb", "jarr"):
        return ["the experiment needs a word, and case raf, nasb or jarr"]
    if lab.get("form", "bare") not in ("bare", "al", "idafa"):
        return ["form must be bare, al or idafa"]
    return []


def tense_errors(lab, question):
    """An English sentence in a tense. test/tenses_test.dart also checks that the lab has it."""
    tenses = ("present-simple", "present-continuous", "perfect-simple", "perfect-continuous",
              "past-simple", "past-continuous", "past-perfect")
    if not lab.get("verb") or lab.get("tense") not in tenses:
        return [f"the experiment needs a verb, and a tense out of {', '.join(tenses)}"]
    if lab.get("who", "she") not in ("i", "she", "they"):
        return ["who must be i, she or they"]
    if lab.get("from", "") not in question["text"]:
        return ["from must be copied from the text of the question"]
    return []


def timeline_errors(lab):
    """An event on a timeline. test/timeline_test.dart also checks that the lab has it."""
    if not lab.get("line") or not lab.get("event"):
        return ["the experiment needs a line and an event"]
    return []


def genetics_errors(lab):
    """A cross. test/genetics_test.dart also opens each one and checks its solution."""
    traits = lab.get("traits") or []
    if lab.get("who") not in ("plant", "animal", "human"):
        return ["who is crossed: plant, animal or human"]
    if not 1 <= len(traits) <= 3 or any(len(lab.get(k, [])) != len(traits) for k in ("father", "mother")):
        return ["the cross needs one to three traits, and both parents for each"]
    sizes = {"complete": (2, 2), "influenced": (2, 2), "incomplete": (2, 3), "codominant": (2, 3), "multiple": (3, 4)}
    for t in traits:
        if t.get("rule") == "blood":
            continue
        if sizes.get(t.get("rule")) != (len(t.get("alleles", [])), len(t.get("looks", []))) or not t.get("name"):
            return [f"trait {t.get('name')}: the rule does not fit its alleles and looks"]
        if t.get("on") not in (None, "Z" if lab.get("zw") else "X"):
            return [f"trait {t['name']}: on must be X, or Z with zw"]
    if not 0 <= lab.get("crossing", 0) < 50:
        return ["crossing is a percentage below 50"]
    return []


def lab_errors(lab, subject, question):
    """The experiment a question opens (see README)."""
    if lab.get("kind") == "circuit":
        return circuit_errors(lab)
    if lab.get("kind") == "diptote":
        return diptote_errors(lab)
    if lab.get("kind") == "tense":
        return tense_errors(lab, question)
    if lab.get("kind") == "timeline":
        return timeline_errors(lab)
    if lab.get("kind") == "genetics":
        return genetics_errors(lab)
    if lab.get("kind") == "secant":
        return secant_errors(lab, subject)
    if lab.get("kind") == "mag-force":
        return mag_force_errors(lab)
    if lab.get("kind") == "acid-base":
        return acid_base_errors(lab)
    if lab.get("kind") in ("access-select", "access-update"):
        return access_errors(lab)
    if lab.get("kind") == "access-table":
        return [] if lab.get("design") in DESIGNS else [f"no table design {lab.get('design')}"]
    if lab.get("kind") != "collision":
        return [f"unknown experiment {lab.get('kind')}"]
    numbers = ["m1", "v1", "m2", "v2"] + (["v1f"] if lab.get("type") == "inelastic" else [])
    if not all(isinstance(lab.get(k), (int, float)) for k in numbers):
        return [f"the experiment needs {', '.join(numbers)}"]
    if lab.get("type") not in ("elastic", "inelastic", "sticky"):
        return ["the experiment's type must be elastic, inelastic or sticky"]
    m1, v1, m2, v2 = (lab[k] for k in numbers[:4])
    # What the sliders of the experiment can show.
    if not (0.5 <= m1 <= 5 and 0.5 <= m2 <= 5):
        return ["masses in the experiment must be between 0.5 and 5 kg"]
    if v1 <= v2:
        return ["v1 must be greater than v2, or the bodies never meet"]
    if lab["type"] == "inelastic":
        v2f = v2 + m1 * (v1 - lab["v1f"]) / m2
        if not 0 < (v2f - lab["v1f"]) / (v1 - v2) < 1:
            return ["v1f does not give an inelastic collision"]
    return []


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
            if "lab" in q:
                errors += [f"{summary['id']} Q{n}: {e}" for e in lab_errors(q["lab"], subject["id"], q)]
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

# Topics Gaza students are exempt from (see README).
regions = json.loads((root / "regions.json").read_text(encoding="utf-8"))
subjects = {s["id"] for s in index["subjects"]}
published = {e["id"]: (s["id"], e.get("count", 0)) for s in index["subjects"] for e in s["exams"]}
topics = {}
for s in regions.get("hidden_subjects", []):
    if s not in subjects:
        errors.append(f"regions: hidden_subjects: unknown subject {s}")
for t in regions["topics"]:
    if t["id"] in topics:
        errors.append(f"regions: topic {t['id']} appears twice")
    topics[t["id"]] = t
    if t["subject"] not in subjects:
        errors.append(f"regions: {t['id']}: unknown subject {t['subject']}")
    if not str(t.get("title", "")).strip():
        errors.append(f"regions: {t['id']}: needs a title")
    if t.get("basis") not in ("circular", "packet"):
        errors.append(f"regions: {t['id']}: basis must be circular or packet")
    if not isinstance(t.get("confirmed"), bool):
        errors.append(f"regions: {t['id']}: confirmed must be true or false")
    for b in t.get("except_branches", []):
        if b not in branches:
            errors.append(f"regions: {t['id']}: unknown branch {b}")
for key, topic in regions["questions"].items():
    exam_id, _, n = key.partition("#")
    if topic not in topics:
        errors.append(f"regions: {key}: unknown topic {topic}")
    elif exam_id not in published:
        errors.append(f"regions: {key}: no such exam")
    elif published[exam_id][0] != topics[topic]["subject"]:
        errors.append(f"regions: {key}: not a question of {topics[topic]['subject']}")
    elif not n.isdigit() or int(n) >= published[exam_id][1]:
        errors.append(f"regions: {key}: no such question")

# Topics only the packets' worksheets cover, and notes (see README).
extra = {t["id"]: t for t in regions.get("extra_topics", [])}
for t in extra.values():
    if t["subject"] not in subjects:
        errors.append(f"regions: {t['id']}: unknown subject {t['subject']}")
    if not str(t.get("title", "")).strip():
        errors.append(f"regions: {t['id']}: needs a title")
for key, topic in regions.get("extra_questions", {}).items():
    exam_id, _, n = key.partition("#")
    if topic not in extra:
        errors.append(f"regions: {key}: unknown extra topic {topic}")
    elif exam_id not in published or published[exam_id][0] != extra[topic]["subject"]:
        errors.append(f"regions: {key}: no such exam in {extra[topic]['subject']}")
    elif not n.isdigit() or int(n) >= published[exam_id][1]:
        errors.append(f"regions: {key}: no such question")
    if key in regions["questions"]:
        errors.append(f"regions: {key}: both exempt and extra")
for note in regions.get("notes", []):
    if note["subject"] not in subjects or not note["branches"] or not set(note["branches"]) <= set(branches):
        errors.append(f"regions: note: unknown subject or branch: {note['subject']} {note['branches']}")
    if not str(note.get("text", "")).strip():
        errors.append("regions: note without text")

# The ideas past papers are sorted by (see README).
ideas = {}
for t in json.loads((root / "topics.json").read_text(encoding="utf-8"))["topics"]:
    if t["id"] in ideas:
        errors.append(f"topics: {t['id']} appears twice")
    ideas[t["id"]] = t
    if t["subject"] not in subjects:
        errors.append(f"topics: {t['id']}: unknown subject {t['subject']}")
    if not str(t.get("title", "")).strip():
        errors.append(f"topics: {t['id']}: needs a title")
    if "exempt" in t and t["exempt"] not in topics:
        errors.append(f"topics: {t['id']}: no topic {t['exempt']} in regions.json")
for exam_id, (subject_id, _) in published.items():
    path = root / "exams" / f"{exam_id}.json"
    if not path.exists():
        continue
    for n, q in enumerate(json.loads(path.read_text(encoding="utf-8"))["questions"], 1):
        if "topic" in q and ideas.get(q["topic"], {}).get("subject") != subject_id:
            errors.append(f"{exam_id} Q{n}: {q['topic']} is not a topic of {subject_id}")

# The units of the book and the Gaza packet, for subjects sorted by skill (see README).
books = json.loads((root / "book_units.json").read_text(encoding="utf-8"))["subjects"]
unsorted = []
for subject_id, regions_of in books.items():
    if subject_id not in subjects:
        errors.append(f"book_units: unknown subject {subject_id}")
    asked = {}
    for exam_id, (s, _) in published.items():
        path = root / "exams" / f"{exam_id}.json"
        if s == subject_id and path.exists():
            for n, q in enumerate(json.loads(path.read_text(encoding="utf-8"))["questions"], 1):
                if "lesson" in q:
                    asked.setdefault(q["lesson"], f"{exam_id} Q{n}")
                else:
                    unsorted.append(f"{exam_id} Q{n}")
    if set(regions_of) != {"gaza", "westbank"}:
        errors.append(f"book_units: {subject_id}: needs gaza and westbank")
    for region, sections in regions_of.items():
        units = [u for s in sections for u in s["units"]]
        lessons = [x for u in units for x in u["lessons"]]
        labels = [(u.get("n"), u["title"]) for u in units]
        if not all(str(x.get("title", "")).strip() for x in [*sections, *units]) or len(set(labels)) != len(labels):
            errors.append(f"book_units: {subject_id}, {region}: every section and unit needs a title of its own")
        for x in sorted({x for x in lessons if lessons.count(x) > 1}):
            errors.append(f"book_units: {subject_id}, {region}: {x} is in two units")
        for x in sorted(set(asked) - set(lessons)):
            errors.append(f"{asked[x]}: {x} is in no unit of {subject_id}, {region}")

if errors:
    print("\n".join(errors))
    sys.exit(1)
if unsorted:
    # Listed in the app as "أسئلة أخرى", so an exam from the upload panel still gets published.
    print(f"Without a lesson of book_units.json: {len(unsorted)}, from {unsorted[0]}")
print("Exam data OK")
