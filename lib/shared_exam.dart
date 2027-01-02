import 'custom_exam.dart';
import 'models.dart';
import 'review_service.dart';

/// An exam a teacher put together for their students. It cannot be changed
/// once it has a code, so every student gets the same questions in the same
/// order. Their first results reach the teacher (see exam_results.dart).
class SharedExam {
  final String code, subjectId, title;
  final int duration;
  final DateTime created;
  final List<String> keys;

  /// How many students' results have arrived.
  final int results;

  SharedExam.fromJson(Map<String, dynamic> j)
    : code = j['code'],
      subjectId = j['subject'],
      title = j['title'],
      duration = j['duration'],
      created = DateTime.parse(j['created']).toLocal(),
      keys = List<String>.from(j['questions']),
      results = j['results'] ?? 0;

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
    id: '${CustomExam.teacherPrefix}$code',
    subjectId: subjectId,
    title: title,
    duration: duration,
    created: created,
    keys: keys,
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

  static Future<List<SharedExam>> mine(String teacher) async => [
    for (final e in (await ReviewService.call('reviewer/exams', code: teacher))['exams'] as List) SharedExam.fromJson(e),
  ];

  static Future<SharedExam> create(
    String teacher, {
    required String subject,
    required String title,
    required int duration,
    required List<String> keys,
  }) async => SharedExam.fromJson(
    (await ReviewService.call(
      'reviewer/exams',
      code: teacher,
      body: {'subject': subject, 'title': title, 'duration': duration, 'questions': keys},
    ))['exam'],
  );

  static Future<void> delete(String teacher, String code) =>
      ReviewService.call('reviewer/exams/delete', code: teacher, body: {'code': code});
}
