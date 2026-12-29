import 'models.dart';

/// An idea ministry papers ask about, finer than a unit: `data/topics.json`.
class Topic {
  final String id, subjectId, title;

  /// The topic of `data/regions.json` that covers the whole idea, if any.
  final String? exempt;
  const Topic(this.id, this.subjectId, this.title, {this.exempt});

  factory Topic.fromJson(Map<String, dynamic> j) =>
      Topic(j['id'], j['subject'], j['title'], exempt: j['exempt']);
}

/// How often an idea or a unit came up in past ministry papers.
class Repeated {
  final String title;

  /// The unit an idea belongs to; null for a unit.
  final String? unit;
  final List<PracticeItem> items;
  final Set<String> sessions;
  final Set<int> years;
  Repeated(this.title, this.items, {this.unit})
    : sessions = {for (final i in items) _session(i.exam)},
      years = {for (final i in items) i.exam.year};
}

/// Papers of one session count once: some subjects have two papers with
/// different units, and some streams had their own.
String _session(ExamSummary e) => '${e.year} ${e.session}';

/// What came up in a subject's past papers, most repeated first.
class MostRepeated {
  /// Sessions and years the counts are taken from.
  final int sessions;
  final List<int> years;
  final int questions;
  final List<Repeated> units, topics;

  /// Units none of whose questions has an idea.
  final List<String> unsorted;
  const MostRepeated._(this.sessions, this.years, this.questions, this.units, this.topics, this.unsorted);

  /// [items] are the subject's questions this student is examined in, and
  /// [isExempt] says which topics of `data/regions.json` they are not.
  factory MostRepeated.of(
    Subject subject,
    List<PracticeItem> items,
    List<Topic> topics, {
    bool Function(String? id)? isExempt,
  }) {
    final papers = subject.exams.where((e) => e.isPastPaper);
    final known = {for (final t in topics) if (t.subjectId == subject.id) t.id: t};
    final seen = <String>{};
    final byUnit = <String, List<PracticeItem>>{};
    final byTopic = <String, List<PracticeItem>>{};
    var questions = 0;
    for (final i in items) {
      if (!i.exam.isPastPaper) continue;
      final topic = known[i.question.topic];
      if (topic?.exempt != null && (isExempt?.call(topic!.exempt) ?? false)) continue;
      // Two streams' papers of one session share most of their questions.
      final q = i.question;
      if (!seen.add([_session(i.exam), q.text, q.image, ...q.options].join('\u0001'))) continue;
      questions++;
      if (q.unit != null) byUnit.putIfAbsent(q.unit!, () => []).add(i);
      if (topic != null) byTopic.putIfAbsent(topic.id, () => []).add(i);
    }
    final units = [for (final MapEntry(:key, :value) in byUnit.entries) Repeated(key, value)]
      ..sort((a, b) => b.items.length.compareTo(a.items.length));
    final ideas = [
      for (final MapEntry(:key, :value) in byTopic.entries)
        Repeated(known[key]!.title, value, unit: _mainUnit(value)),
    ]..sort((a, b) {
        final s = b.sessions.length.compareTo(a.sessions.length);
        return s != 0 ? s : b.items.length.compareTo(a.items.length);
      });
    return MostRepeated._(
      {for (final e in papers) _session(e)}.length,
      ({for (final e in papers) e.year}.toList()..sort()),
      questions,
      units,
      ideas,
      [
        for (final u in units)
          if (!u.items.any((i) => known.containsKey(i.question.topic))) u.title,
      ],
    );
  }

  static String? _mainUnit(List<PracticeItem> items) {
    final n = <String, int>{};
    for (final i in items) {
      if (i.question.unit case final u?) n[u] = (n[u] ?? 0) + 1;
    }
    return n.isEmpty ? null : (n.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
  }
}
