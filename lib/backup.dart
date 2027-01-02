import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'custom_exam.dart';
import 'daily_goal.dart';
import 'mindmap.dart';
import 'models.dart';
import 'store.dart';

/// Why a file cannot be restored, in words for the student.
class BackupError implements Exception {
  final String message;
  const BackupError(this.message);
}

/// The student's record as one file, to keep or to move to another device.
///
/// The file may be sent through other apps, so it leaves out what identifies
/// the device or opens an account: the device id and a teacher's private code.
/// A new kind of record kept by [Store] has to be added here too.
class Backup {
  final DateTime created;
  final String? branch;
  final String? region;
  final List<String> favorites;
  final List<Attempt> attempts;
  final List<CustomExam> customExams;
  final Map<String, QuestionStat> stats;
  final DailyGoal dailyGoal;
  final List<MindMap> mindMaps;

  /// Unfinished exams by exam id, as [Store.progress] returns them.
  final Map<String, Map<String, dynamic>> progress;

  Backup({
    required this.created,
    this.branch,
    this.region,
    required this.favorites,
    required this.attempts,
    required this.customExams,
    required this.stats,
    required this.dailyGoal,
    required this.mindMaps,
    required this.progress,
  });

  static const _app = 'murshid', _version = 1;

  /// Far above any real record; keeps a wrongly picked video out of memory.
  static const maxBytes = 30 * 1024 * 1024;

  String get fileName {
    String two(int n) => '$n'.padLeft(2, '0');
    return 'murshid-backup-${created.year}-${two(created.month)}-${two(created.day)}.json';
  }

  Uint8List toBytes() => utf8.encode(jsonEncode({
    'app': _app,
    'version': _version,
    'created': created.toIso8601String(),
    'branch': ?branch,
    'region': ?region,
    'favorites': favorites,
    'attempts': [for (final a in attempts) a.toJson()],
    'customExams': [for (final c in customExams) c.toJson()],
    'stats': stats.map((k, v) => MapEntry(k, v.toJson())),
    'dailyGoal': dailyGoal.toJson(),
    'mindmaps': [for (final m in mindMaps) m.toJson()],
    'progress': progress,
  }));

  /// Reads the whole file before anything is stored, so a damaged one changes
  /// nothing. Throws [BackupError].
  factory Backup.parse(Uint8List bytes) {
    const notOurs = BackupError('هذا الملف ليس نسخة احتياطية من مُرشِد');
    final Object? j;
    try {
      j = jsonDecode(utf8.decode(bytes));
    } catch (_) {
      throw notOurs;
    }
    if (j is! Map<String, dynamic> || j['app'] != _app) throw notOurs;
    if (j['version'] case final int v when v > _version) {
      throw const BackupError('هذه النسخة من إصدار أحدث. حدّث التطبيق ثم حاول مجدداً');
    }
    try {
      return Backup(
        created: DateTime.parse(j['created']),
        branch: j['branch'],
        region: j['region'],
        favorites: List<String>.from(j['favorites']),
        attempts: [for (final a in j['attempts'] as List) Attempt.fromJson(a)],
        customExams: [for (final c in j['customExams'] as List) CustomExam.fromJson(c)],
        stats: (j['stats'] as Map<String, dynamic>).map((k, v) => MapEntry(k, QuestionStat.fromJson(v))),
        dailyGoal: DailyGoal.fromJson(j['dailyGoal']),
        mindMaps: [for (final m in j['mindmaps'] as List) MindMap.fromJson(m)],
        progress: (j['progress'] as Map<String, dynamic>).map((k, v) => MapEntry(k, _readProgress(v))),
      );
    } catch (_) {
      throw const BackupError('ملف النسخة الاحتياطية تالف أو ناقص');
    }
  }

  static Map<String, dynamic> _readProgress(dynamic v) => {
    'answers': {
      for (final MapEntry(:key, :value) in (v['answers'] as Map).entries) '${int.parse(key)}': value as int,
    },
    if (v['written'] != null)
      'written': {
        for (final MapEntry(:key, :value) in (v['written'] as Map).entries) '${int.parse(key)}': value as String,
      },
    'flagged': List<int>.from(v['flagged']),
    'remaining': v['remaining'] as int,
    if (v['counted'] != null) 'counted': List<int>.from(v['counted']),
  };

  static Future<Backup> create() async => Store.instance.backup(mindMaps: await MindMapStore.instance.all());

  /// Adds this record to what is on the device. Nothing there is removed.
  Future<void> restore() async {
    await MindMapStore.instance.merge(mindMaps);
    await Store.instance.restore(this);
  }
}
