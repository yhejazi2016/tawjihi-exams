import 'models.dart';
import 'regions.dart';

/// A unit of the textbook, or of the Gaza packet, as its contents page names it.
class BookUnit {
  final String title;

  /// Its number in the book or packet; null for lists that are not units,
  /// such as unseen texts.
  final int? number;

  /// The lessons in it, for the student to recognise it by.
  final String? contents;

  /// Ids found in the "lesson" field of the questions.
  final Set<String> lessons;
  const BookUnit(this.title, this.lessons, {this.number, this.contents});

  String get label => switch (number) {
    null => title,
    final n when title.startsWith(RegExp('[A-Za-z]')) => 'Unit $n: $title',
    final n => 'الوحدة $n: $title',
  };
}

/// Units that stand together: a book, or what belongs to no unit.
typedef UnitSection = ({String title, String? note, List<BookUnit> units});

/// What `data/book_units.json` says. Arabic and English questions are sorted
/// by skill in "unit", as their books mix skills in every unit; their
/// "lesson" puts them in the unit the student studies them in, which is not
/// the same in the West Bank's book and the Gaza packet.
class BookUnits {
  final Map<String, Map<Region, List<UnitSection>>> _subjects;
  const BookUnits(this._subjects);

  static const none = BookUnits({});

  factory BookUnits.fromJson(Map<String, dynamic> j) => BookUnits({
    for (final MapEntry(key: subject, value: regions) in (j['subjects'] as Map<String, dynamic>).entries)
      subject: {
        for (final r in Region.values)
          r: [
            for (final s in regions[r.name] as List)
              (
                title: s['title'],
                note: s['note'],
                units: [
                  for (final u in s['units'] as List)
                    BookUnit(
                      u['title'],
                      {...List<String>.from(u['lessons'])},
                      number: u['n'],
                      contents: u['contents'],
                    ),
                ],
              ),
          ],
      },
  });

  /// Empty for a subject whose questions are already sorted by the book's units.
  List<UnitSection> of(String subjectId, Region? region) =>
      _subjects[subjectId]?[region == Region.gaza ? Region.gaza : Region.westbank] ?? const [];
}

/// Holds the questions no unit claims yet, such as new ones without a lesson.
const unsortedUnit = BookUnit('أسئلة أخرى', {});

/// The sections with the questions of each unit, in the book's order and
/// without the units that have none.
List<({UnitSection section, Map<BookUnit, List<PracticeItem>> units})> sortByBook(
  List<UnitSection> sections,
  List<PracticeItem> items,
) {
  final unitOf = {
    for (final s in sections)
      for (final u in s.units)
        for (final l in u.lessons) l: u,
  };
  final found = <BookUnit, List<PracticeItem>>{};
  for (final i in items) {
    found.putIfAbsent(unitOf[i.question.lesson] ?? unsortedUnit, () => []).add(i);
  }
  return [
    for (final s in sections)
      if (s.units.any(found.containsKey))
        (section: s, units: {for (final u in s.units) u: ?found[u]}),
    if (found[unsortedUnit] case final rest?)
      (section: (title: 'لم تُوزَّع بعد', note: null, units: const [unsortedUnit]), units: {unsortedUnit: rest}),
  ];
}
