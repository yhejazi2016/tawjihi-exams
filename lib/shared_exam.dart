import 'custom_exam.dart';
import 'models.dart';
import 'regions.dart';
import 'review_service.dart';

/// Who a teacher's exam is for: the students they send its code to, or every
/// student of some branches, in one region or both ([region] null).
class Audience {
  final bool all;
  final Set<String> branches;
  final Region? region;
  const Audience.myClass() : all = false, branches = const {}, region = null;
  const Audience.everyone(this.branches, {this.region}) : all = true;

  factory Audience.fromJson(Map<String, dynamic> j) => j['audience'] == 'all'
      ? Audience.everyone({...List<String>.from(j['branches'])}, region: Region.of(j['region']))
      : const Audience.myClass();

  Map<String, dynamic> toJson() => {
    'audience': all ? 'all' : 'class',
    if (all) ...{'branches': branches.toList(), 'region': region?.name ?? ''},
  };

  /// Whether a student finds the exam in its subject. One who has not said
  /// where they study sees those of both regions.
  bool includes({required String? branch, required Region? region}) =>
      all && branches.contains(branch) && (this.region == null || region == null || this.region == region);

  String label(Catalog catalog) => [
    [for (final b in catalog.branches) if (branches.contains(b.id)) b.name].join('، '),
    region?.label ?? 'غزة والضفة',
  ].join(' · ');
}

/// How many sections a teacher can keep.
const maxSections = 20;

/// An exam a teacher put together for their students. It cannot be changed
/// once it has a code, so every student gets the same questions in the same
/// order. Their first results reach the teacher (see exam_results.dart).
class SharedExam {
  final String code, subjectId, title;
  final int duration;
  final DateTime created;
  final List<String> keys;
  final Audience audience;

  /// open | published | returned. Only one for all students waits to be published.
  final String status;

  /// Why the admin returned it.
  final String note;

  /// The teacher's sections it was sent to; the student says which is theirs.
  final List<String> sections;

  /// Answered by shading circles on an answer sheet (see bubble_exam.dart).
  final bool bubbleSheet;

  /// How many students' results have arrived.
  final int results;

  SharedExam.fromJson(Map<String, dynamic> j)
    : code = j['code'],
      subjectId = j['subject'],
      title = j['title'],
      duration = j['duration'],
      created = DateTime.parse(j['created']).toLocal(),
      keys = List<String>.from(j['questions']),
      results = j['results'] ?? 0,
      sections = List<String>.from(j['sections'] ?? const []),
      bubbleSheet = j['bubble'] ?? false,
      audience = Audience.fromJson(j),
      status = j['status'] ?? 'published',
      note = j['note'] ?? '';

  static const _app = 'https://yhejazi2016.github.io/tawjihi-exams/app/';

  /// Opens the exam in the browser, so it works without the app or with a
  /// version of it that is older than this feature.
  String get link => '$_app?exam=$code';

  String message(String subject) =>
      '$title\n'
      '$subject · ${questionsCount(keys.length)} · $duration دقيقة\n\n'
      'افتح الاختبار من هذا الرابط:\n$link\n\n'
      'أو من تطبيق مُرشِد: «اختبار من معلمك»، ثم اكتب الرمز:\n$code';

  /// The copy the student keeps and solves like an exam of their own.
  CustomExam toCustom() => CustomExam(
    id: '${audience.all ? CustomExam.publicPrefix : CustomExam.teacherPrefix}$code',
    subjectId: subjectId,
    title: title,
    duration: duration,
    created: created,
    keys: keys,
    sections: sections,
    bubbleSheet: bubbleSheet,
  );
}

/// The code in what a student typed or pasted: the code itself, the link, or
/// the teacher's whole message. Null when there is none.
String? examCode(String input) {
  const chars = '[2-9A-HJ-NP-Z]';
  final link = RegExp('[?&]exam=($chars{6})(?![A-Za-z0-9])', caseSensitive: false).firstMatch(input);
  if (link != null) return link[1]!.toUpperCase();
  final typed = input
      .replaceAllMapped(RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 0x660}')
      .replaceAll(RegExp(r'[\s\-\u200E\u200F\u202A-\u202E]'), '')
      .toUpperCase();
  return RegExp('^$chars{6}\$').hasMatch(typed) ? typed : null;
}

/// Questions a teacher can still add to [exam]: none that is in it already,
/// also not the same question from another year.
List<PracticeItem> questionsToAdd(List<PracticeItem> bank, List<PracticeItem> exam) {
  final taken = {for (final i in exam) i.key};
  return [
    for (final i in matchingQuestions([...exam, ...bank], kind: QuestionKind.all))
      if (!taken.contains(i.key)) i,
  ];
}

/// Talks to worker/src/shared_exams.ts.
class SharedExamService {
  static Future<SharedExam> open(String code) async =>
      SharedExam.fromJson((await ReviewService.call('exams/shared?code=$code'))['exam']);

  /// The exams teachers offer to all students in a subject, newest first.
  static Future<List<SharedExam>> forAll(String subjectId) async => [
    for (final e in (await ReviewService.call('exams/public?subject=$subjectId'))['exams'] as List) SharedExam.fromJson(e),
  ];

  static Future<List<SharedExam>> mine(String teacher) async => [
    for (final e in (await ReviewService.call('reviewer/exams', code: teacher))['exams'] as List) SharedExam.fromJson(e),
  ];

  static Future<SharedExam> create(
    String teacher, {
    required String subject,
    required String title,
    required int duration,
    required List<String> keys,
    Audience audience = const Audience.myClass(),
    List<String> sections = const [],
    bool bubbleSheet = false,
  }) async => SharedExam.fromJson(
    (await ReviewService.call(
      'reviewer/exams',
      code: teacher,
      body: {
        'subject': subject,
        'title': title,
        'duration': duration,
        'questions': keys,
        ...audience.toJson(),
        if (!audience.all) 'sections': sections,
        'bubble': bubbleSheet,
      },
    ))['exam'],
  );

  /// The sections the teacher keeps to choose from.
  static Future<List<String>> sections(String teacher) async =>
      List<String>.from((await ReviewService.call('reviewer/exams/sections', code: teacher))['sections']);

  static Future<List<String>> saveSections(String teacher, List<String> sections) async => List<String>.from(
    (await ReviewService.call('reviewer/exams/sections', code: teacher, body: {'sections': sections}))['sections'],
  );

  static Future<void> delete(String teacher, String code) =>
      ReviewService.call('reviewer/exams/delete', code: teacher, body: {'code': code});
}
