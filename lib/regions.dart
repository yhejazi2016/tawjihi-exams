/// Where the student sits the exam. The West Bank studies the full
/// curriculum; Gaza studies learning packets and is exempt from some topics.
enum Region {
  gaza('غزة', 'الرزم التعليمية، دون الموضوعات المعفاة'),
  westbank('الضفة الغربية', 'المنهاج كاملاً');

  final String label, note;
  const Region(this.label, this.note);

  static Region? of(String? name) => name == null ? null : values.asNameMap()[name];
}

/// A topic Gaza students are not examined in.
class ExemptTopic {
  final String id, subjectId, title;

  /// Branches the exemption does not reach.
  final Set<String> exceptBranches;
  const ExemptTopic(this.id, this.subjectId, this.title, this.exceptBranches);
}

/// What `data/regions.json` says. Topics the app's owner has not confirmed
/// yet are dropped here, so nothing else in the app can show them.
class Exemptions {
  final Map<String, ExemptTopic> topics;

  /// Question key to topic id.
  final Map<String, String> questions;
  const Exemptions(this.topics, this.questions);

  static const none = Exemptions({}, {});

  bool get isEmpty => topics.isEmpty;

  factory Exemptions.fromJson(Map<String, dynamic> j) {
    final topics = {
      for (final t in j['topics'] as List)
        if (t['confirmed'] == true)
          t['id'] as String: ExemptTopic(t['id'], t['subject'], t['title'], {
            ...List<String>.from(t['except_branches'] ?? const []),
          }),
    };
    return Exemptions(topics, {
      for (final MapEntry(:key, :value) in (j['questions'] as Map<String, dynamic>).entries)
        if (topics.containsKey(value)) key: value as String,
    });
  }

  bool covers(String key, {String? branch}) {
    final topic = topics[questions[key]];
    return topic != null && !topic.exceptBranches.contains(branch);
  }

  List<ExemptTopic> of(String subjectId, {String? branch}) => [
    for (final t in topics.values)
      if (t.subjectId == subjectId && !t.exceptBranches.contains(branch)) t,
  ];
}
