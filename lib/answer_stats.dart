import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'tutor_service.dart';

/// Exam id, question id inside the exam file, and whether it was right.
typedef FirstAnswer = (String exam, int question, bool correct);

/// Collects the student's first answer to each question and sends them in
/// batches to the worker, which only keeps totals (see worker/src/answers.ts).
/// Nothing sent says who answered. Kept on the device while offline.
class AnswerQueue {
  AnswerQueue(this._p, {this.base = TutorService.base, http.Client? client}) : _client = client ?? http.Client();

  final SharedPreferences _p;
  final String base;
  final http.Client _client;
  bool _sending = false;

  static const _key = 'pendingAnswers';

  /// The server's limit for one request.
  static const maxBatch = 300;

  /// Practice answers wait until there are this many.
  static const minBatch = 10;

  /// Beyond this, the oldest are dropped: a device that is always offline
  /// should not fill its storage.
  static const maxPending = 3000;

  List<String> get pending => _p.getStringList(_key) ?? const [];

  Future<void> add(List<FirstAnswer> answers, {bool sendNow = false}) async {
    if (base.isEmpty || answers.isEmpty) return;
    final all = [...pending, for (final (e, q, ok) in answers) jsonEncode([e, q, ok ? 1 : 0])];
    await _p.setStringList(_key, all.length > maxPending ? all.sublist(all.length - maxPending) : all);
    // Not awaited: the student should never wait for this.
    if (sendNow || all.length >= minBatch) send().ignore();
  }

  Future<void> send() async {
    if (base.isEmpty || _sending) return;
    _sending = true;
    try {
      while (pending.isNotEmpty) {
        final batch = pending.take(maxBatch).toList();
        final res = await _client
            .post(
              Uri.parse('${base}answers'),
              headers: {'Content-Type': 'application/json'},
              body: '{"answers":[${batch.join(',')}]}',
            )
            .timeout(const Duration(seconds: 20));
        // A refused batch (400) would be refused again, so it is dropped too.
        if (res.statusCode != 200 && res.statusCode != 400) return;
        final sent = batch.toSet();
        await _p.setStringList(_key, [for (final a in pending) if (!sent.contains(a)) a]);
      }
    } catch (_) {
      // Offline: they stay for next time.
    } finally {
      _sending = false;
    }
  }
}
