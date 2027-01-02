import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'book_units.dart';
import 'models.dart';
import 'most_repeated.dart';
import 'regions.dart';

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

  /// The topics Gaza students are exempt from. Without the file nothing is
  /// exempt, and the app works as it did before.
  Future<Exemptions> exemptions() async {
    try {
      return Exemptions.fromJson(await _load('regions.json'));
    } catch (_) {
      return Exemptions.none;
    }
  }

  /// The units of the Arabic and English books. Without the file those
  /// subjects are listed by skill only.
  Future<BookUnits> bookUnits() async {
    try {
      return BookUnits.fromJson(await _load('book_units.json'));
    } catch (_) {
      return BookUnits.none;
    }
  }

  /// The ideas past papers are sorted by. Without the file only units are counted.
  Future<List<Topic>> topics() async {
    try {
      return [for (final t in (await _load('topics.json'))['topics'] as List) Topic.fromJson(t)];
    } catch (_) {
      return const [];
    }
  }

  Future<Exam> exam(String id) async => Exam.fromJson(await _load('exams/$id.json'));
}
