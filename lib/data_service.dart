import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'models.dart';

/// Reads the exam catalogue the way Path TV reads its channel list:
/// JSON files published in the GitHub repo. The copy bundled with the app
/// is used when the network is unavailable, so the app also works offline.
class DataService {
  static const remoteBase =
      'https://raw.githubusercontent.com/yhejazi2016/tawjihi-exams/main/data/';

  Future<Map<String, dynamic>> _load(String path) async {
    // On the web build the data ships next to the app, so the bundle is current.
    if (!kIsWeb) {
      try {
        final res = await http
            .get(Uri.parse('$remoteBase$path'))
            .timeout(const Duration(seconds: 8));
        if (res.statusCode == 200) {
          return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        }
      } catch (_) {
        // Fall back to the bundled copy below.
      }
    }
    final raw = await rootBundle.loadString('data/$path');
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<Catalog> catalog() async => Catalog.fromJson(await _load('index.json'));

  Future<Exam> exam(String id) async => Exam.fromJson(await _load('exams/$id.json'));
}
