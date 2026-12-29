import 'dart:convert';

import 'package:file_picker_platform_interface/file_picker_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawjihi_exams/backup.dart';
import 'package:tawjihi_exams/custom_exam.dart';
import 'package:tawjihi_exams/daily_goal.dart';
import 'package:tawjihi_exams/mindmap.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/regions.dart';
import 'package:tawjihi_exams/screens/backup_screen.dart';
import 'package:tawjihi_exams/store.dart';

final store = Store.instance;

/// A device with only [saved] on it.
Future<void> device([Map<String, Object> saved = const {}]) async {
  SharedPreferences.setMockInitialValues(saved);
  store.stats = {};
  await store.init();
  for (final m in [...await MindMapStore.instance.all()]) {
    await MindMapStore.instance.remove(m.id);
  }
}

Exam exam(String id) => Exam.fromJson({
  'id': id, 'subject': 'physics', 'title': 'نموذج', 'year': 2025, 'type': 'trial', 'duration': 10,
  'questions': [
    for (var i = 0; i < 3; i++) {'id': i + 1, 'unit': 'وحدة', 'text': 'سؤال', 'options': ['1', '2'], 'answer': 0},
  ],
});

Attempt attempt(String id, DateTime at) =>
    Attempt(examId: id, finishedAt: at, seconds: 60, answers: {0: 0, 1: 1}, correct: 1, total: 3);

/// Fills the device with one of everything.
Future<void> study() async {
  await store.setBranch('science');
  await store.setRegion(Region.gaza);
  await store.setReviewerCode('SECRET-CODE');
  await store.toggleFavorite('fav');
  await store.addCustomExam(CustomExam(
    id: 'custom-1', subjectId: 'physics', title: 'اختباري', duration: 20, created: DateTime(2026, 12, 1), keys: ['e#0'], bubbleSheet: true,
  ));
  await store.addAttempt(attempt('e', DateTime(2026, 12, 2, 10, 30, 5, 123)), exam: exam('e'));
  await store.saveProgress('half', {0: 1, 2: 0}, {1}, 300);
  await store.setDailyTarget(5);
  await MindMapStore.instance.add(MindMap(
    id: 'm1', title: 'خارطة', createdAt: DateTime(2026, 12, 3), root: const MindNode('جذر', children: [MindNode('فرع', note: 'شرح')]),
  ));
}

Map<String, dynamic> record(Backup b) => jsonDecode(utf8.decode(b.toBytes()))..remove('created');

class FakePicker extends FilePickerPlatform {
  Uint8List? saved;
  PlatformFile? file;

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileSaving,
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    saved = bytes;
    return Uri.parse('content://x/$fileName');
  }
}

void main() {
  test('everything moves to a new device, and survives a restart there', () async {
    await device();
    await study();
    final file = (await Backup.create()).toBytes();
    final before = record(Backup.parse(file));
    expect(before['progress']['half']['remaining'], 300);

    await device();
    expect(store.attempts, isEmpty);
    await Backup.parse(file).restore();
    expect(record(await Backup.create()), before);
    await store.init();
    expect(record(await Backup.create()), before);
    expect(store.branch, 'science');
    expect(store.region, Region.gaza);
    expect(store.notebook(), ['e#1']);
    expect(store.customExams.single.bubbleSheet, isTrue);
  });

  test('the file holds neither the device id nor the teacher code', () async {
    await device();
    await study();
    final text = utf8.decode((await Backup.create()).toBytes());
    expect(text, isNot(contains('SECRET-CODE')));
    expect(text, isNot(contains(store.deviceId)));
  });

  /// Fails when something new is stored but was forgotten in the backup.
  test('every saved key is either in the backup or left out on purpose', () async {
    await device();
    await study();
    final keys = (await SharedPreferences.getInstance()).getKeys();
    const leftOut = {'deviceId', 'reviewerCode', 'teacherTerms', 'pendingAnswers', 'tutorHidden'};
    final inFile = record(await Backup.create()).keys.toSet();
    expect({for (final k in keys) k.split(':').first}.difference(leftOut).difference(inFile), isEmpty);
  });

  test('restoring adds to the record, and doing it twice changes nothing', () async {
    await device();
    await study();
    final backup = Backup.parse((await Backup.create()).toBytes());

    await device({'branch': 'literary'});
    final id = store.deviceId;
    await store.addAttempt(attempt('new', DateTime(2026, 12, 20)), exam: exam('new'));
    await backup.restore();
    expect(store.branch, 'literary');
    expect(store.deviceId, id);
    expect([for (final a in store.attempts) a.examId], ['new', 'e']);
    expect(store.stats.keys, unorderedEquals(['new#0', 'new#1', 'e#0', 'e#1']));
    final once = record(await Backup.create());
    await backup.restore();
    expect(record(await Backup.create()), once);
  });

  test('the later record of a question wins', () async {
    await device();
    await store.recordExam(exam('e'), {0: 1});
    final old = Backup.parse((await Backup.create()).toBytes());
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await store.recordExam(exam('e'), {0: 0});
    await old.restore();
    expect(store.stats['e#0']!.correct, 1);
    expect(store.stats['e#0']!.wrong, 1);
  });

  test('an exam finished since the backup is not reopened', () async {
    await device();
    await store.saveProgress('e', {0: 1}, {}, 300);
    final old = Backup.parse((await Backup.create()).toBytes());
    await store.clearProgress('e');
    await store.addAttempt(attempt('e', DateTime.now().add(const Duration(seconds: 1))));
    await old.restore();
    expect(store.progress('e'), isNull);
  });

  group('the daily streak', () {
    final now = DateTime(2026, 12, 29, 12);
    DailyGoal days(int from, int to) {
      final g = DailyGoal(target: 5);
      for (var d = from; d <= to; d++) {
        g.add(5, DateTime(2026, 12, d));
      }
      return g;
    }

    test('goes on when the new device continues it', () {
      final g = days(29, 29)..merge(days(20, 28), now);
      expect(g.streak(now), 10);
      expect(g.best, 10);
      expect(g.answered(now), 5);
    });
    test('overlapping days count once', () => expect((days(25, 29)..merge(days(20, 27), now)).streak(now), 10));
    test('an old run is only a record', () {
      final g = days(29, 29)..merge(days(10, 20), now);
      expect(g.streak(now), 1);
      expect(g.best, 11);
    });
    test('an unused goal takes the backup', () {
      final g = DailyGoal()..merge(days(27, 28), now);
      expect((g.target, g.streak(now)), (5, 2));
    });
    test('two unused goals stay empty', () {
      final g = DailyGoal()..merge(DailyGoal(), now);
      expect((g.streak(now), g.best), (0, 0));
    });
  });

  test('a wrong, damaged or newer file is refused and changes nothing', () async {
    await device();
    await study();
    final before = record(await Backup.create());
    final good = jsonDecode(utf8.decode((await Backup.create()).toBytes())) as Map<String, dynamic>;
    void refused(List<int> bytes, String why) => expect(
      () => Backup.parse(Uint8List.fromList(bytes)),
      throwsA(isA<BackupError>().having((e) => e.message, 'message', contains(why))),
    );
    refused([0xFF, 0xD8, 0xFF], 'ليس نسخة');
    refused(utf8.encode('[]'), 'ليس نسخة');
    refused(utf8.encode('{"app":"other"}'), 'ليس نسخة');
    refused(utf8.encode(jsonEncode({...good, 'version': 2})), 'حدّث التطبيق');
    refused(utf8.encode(jsonEncode({...good}..remove('attempts'))), 'تالف');
    refused(utf8.encode(jsonEncode({...good, 'progress': {'e': {'answers': {'x': 1}}}})), 'تالف');
    expect(record(await Backup.create()), before);
  });

  testWidgets('the button saves a file that can be restored', (tester) async {
    final picker = FakePicker();
    FilePickerPlatform.instance = picker;
    await device();
    await study();
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: BackupCard())));
    await tester.tap(find.text('نسخة احتياطية'));
    await tester.pumpAndSettle();
    expect(find.textContaining('رمز المعلم'), findsOneWidget);
    await tester.tap(find.text('حفظ على الجهاز'));
    await tester.pumpAndSettle();
    expect(find.text('حُفظت النسخة الاحتياطية على جهازك'), findsOneWidget);
    expect(Backup.parse(picker.saved!).attempts.single.examId, 'e');
  });
}
