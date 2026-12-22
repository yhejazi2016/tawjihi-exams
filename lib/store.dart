import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Everything the app keeps on the device: the student's branch,
/// favourite exams, finished attempts, and an attempt in progress.
class Store extends ChangeNotifier {
  Store._();
  static final Store instance = Store._();

  late SharedPreferences _p;
  String? branch;
  List<String> favorites = [];
  List<Attempt> attempts = [];

  /// Random id that lets the tutor server count daily questions per device.
  late String deviceId;

  Future<void> init() async {
    _p = await SharedPreferences.getInstance();
    branch = _p.getString('branch');
    favorites = _p.getStringList('favorites') ?? [];
    deviceId = _p.getString('deviceId') ?? '';
    if (deviceId.isEmpty) {
      final r = Random.secure();
      deviceId = List.generate(24, (_) => 'abcdefghijklmnopqrstuvwxyz0123456789'[r.nextInt(36)]).join();
      await _p.setString('deviceId', deviceId);
    }
    attempts = [
      for (final s in _p.getStringList('attempts') ?? const <String>[])
        Attempt.fromJson(jsonDecode(s)),
    ];
  }

  Future<void> setBranch(String id) async {
    branch = id;
    await _p.setString('branch', id);
    notifyListeners();
  }

  bool isFavorite(String examId) => favorites.contains(examId);

  Future<void> toggleFavorite(String examId) async {
    isFavorite(examId) ? favorites.remove(examId) : favorites.insert(0, examId);
    await _p.setStringList('favorites', favorites);
    notifyListeners();
  }

  Future<void> addAttempt(Attempt a) async {
    attempts.insert(0, a);
    await _p.setStringList('attempts', [for (final x in attempts) jsonEncode(x.toJson())]);
    notifyListeners();
  }

  /// Exams solved most recently, newest first, without repeats.
  List<String> get recentExamIds {
    final seen = <String>{};
    return [for (final a in attempts) if (seen.add(a.examId)) a.examId];
  }

  Attempt? bestFor(String examId) {
    Attempt? best;
    for (final a in attempts) {
      if (a.examId == examId && (best == null || a.correct > best.correct)) best = a;
    }
    return best;
  }

  // ---- attempt in progress (survives closing the app) ----

  Map<String, dynamic>? progress(String examId) {
    final s = _p.getString('progress:$examId');
    return s == null ? null : jsonDecode(s) as Map<String, dynamic>;
  }

  Future<void> saveProgress(String examId, Map<int, int> answers, Set<int> flagged, int remaining) =>
      _p.setString(
        'progress:$examId',
        jsonEncode({
          'answers': answers.map((k, v) => MapEntry('$k', v)),
          'flagged': flagged.toList(),
          'remaining': remaining,
        }),
      );

  Future<void> clearProgress(String examId) => _p.remove('progress:$examId');
}
