import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'store.dart';
import 'tutor_service.dart';

/// One idea on a concept map, with the ideas that branch from it.
class MindNode {
  final String label;
  final String? note;
  final List<MindNode> children;
  const MindNode(this.label, {this.note, this.children = const []});

  factory MindNode.fromJson(Map<String, dynamic> j) => MindNode(
        j['label'] as String,
        note: j['note'] as String?,
        children: [for (final c in j['children'] as List? ?? const []) MindNode.fromJson(c)],
      );

  Map<String, dynamic> toJson() => {
        'label': label,
        'note': ?note,
        'children': [for (final c in children) c.toJson()],
      };

  int get count => 1 + children.fold(0, (n, c) => n + c.count);
}

/// How a map is shown: drawn as a tree, as coloured rows, or as a plain list.
enum MindMapStyle { map, summary, outline }

/// A concept map (خارطة مفاهيمية) made from a photo, a file or pasted text.
class MindMap {
  final String id, title;
  final String? subjectId;
  final DateTime createdAt;
  final MindNode root;

  /// The look the student asked for, which opens first.
  final MindMapStyle style;
  const MindMap({
    required this.id,
    required this.title,
    required this.root,
    required this.createdAt,
    this.subjectId,
    this.style = MindMapStyle.map,
  });

  factory MindMap.fromJson(Map<String, dynamic> j) => MindMap(
        id: j['id'] as String,
        title: j['title'] as String,
        subjectId: j['subject'] as String?,
        createdAt: DateTime.parse(j['createdAt'] as String),
        root: MindNode.fromJson(j['root']),
        style: MindMapStyle.values.asNameMap()[j['style']] ?? MindMapStyle.map,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': ?subjectId,
        'createdAt': createdAt.toIso8601String(),
        'root': root.toJson(),
        if (style != MindMapStyle.map) 'style': style.name,
      };

  /// The map as an indented outline, for copying into notes.
  String toOutline() {
    final out = StringBuffer(title);
    void walk(MindNode n, int depth) {
      for (final c in n.children) {
        out.write('\n${'  ' * depth}• ${c.label}${c.note == null ? '' : ': ${c.note}'}');
        walk(c, depth + 1);
      }
    }

    walk(root, 0);
    return out.toString();
  }
}

/// A picked photo or document to turn into a map.
class MindMapFile {
  final String name, mediaType;
  final Uint8List bytes;
  const MindMapFile(this.name, this.mediaType, this.bytes);

  /// Max size the tutor server accepts (base64 grows it by a third).
  static const maxBytes = 4400000;

  /// Works out the type from the first bytes, so a wrong extension does not matter.
  static String? sniff(Uint8List b, String name) {
    bool starts(List<int> sig) => b.length >= sig.length && [for (var i = 0; i < sig.length; i++) b[i]].join(',') == sig.join(',');
    if (starts([0xFF, 0xD8, 0xFF])) return 'image/jpeg';
    if (starts([0x89, 0x50, 0x4E, 0x47])) return 'image/png';
    if (starts([0x47, 0x49, 0x46, 0x38])) return 'image/gif';
    if (starts([0x25, 0x50, 0x44, 0x46])) return 'application/pdf';
    if (b.length > 12 && starts([0x52, 0x49, 0x46, 0x46]) && String.fromCharCodes(b.sublist(8, 12)) == 'WEBP') {
      return 'image/webp';
    }
    if (name.toLowerCase().endsWith('.txt') || name.toLowerCase().endsWith('.md')) return 'text/plain';
    return null;
  }
}

class MindMapService {
  /// Sends the material to the tutor server and returns the map it makes.
  static Future<MindMap> create(
      {String? text, MindMapFile? file, Subject? subject, MindMapStyle style = MindMapStyle.map}) async {
    if (TutorService.base.isEmpty) throw TutorError('الخرائط المفاهيمية تعمل مع المعلم الذكي، وهو غير مفعّل بعد');
    final http.Response res;
    try {
      res = await http
          .post(
            Uri.parse('${TutorService.base}mindmap'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'device': Store.instance.deviceId,
              if (subject != null) 'subject': {'id': subject.id, 'name': subject.name},
              if (text != null && text.trim().isNotEmpty) 'text': text.trim(),
              if (file != null) 'file': {'media_type': file.mediaType, 'data': base64Encode(file.bytes)},
            }),
          )
          .timeout(const Duration(seconds: 180));
    } catch (_) {
      throw TutorError('تعذّر الاتصال بالخادم. تأكد من الإنترنت وحاول مجدداً');
    }
    Map<String, dynamic>? body;
    try {
      body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {}
    if (res.statusCode != 200 || body == null || body['root'] is! Map) {
      TutorService.checkHidden(body);
      throw TutorError(body?['error'] as String? ?? 'تعذّر إنشاء الخارطة. حاول لاحقاً');
    }
    final map = MindMap(
      id: DateTime.now().microsecondsSinceEpoch.toRadixString(36),
      title: body['title'] as String,
      subjectId: subject?.id,
      createdAt: DateTime.now(),
      root: MindNode.fromJson(body['root'] as Map<String, dynamic>),
      style: style,
    );
    await MindMapStore.instance.add(map);
    return map;
  }
}

/// Maps the student made, kept on the device, newest first.
class MindMapStore extends ChangeNotifier {
  MindMapStore._();
  static final instance = MindMapStore._();
  static const _key = 'mindmaps';

  List<MindMap>? _maps;

  Future<List<MindMap>> all() async {
    if (_maps != null) return _maps!;
    final p = await SharedPreferences.getInstance();
    final maps = <MindMap>[];
    for (final s in p.getStringList(_key) ?? const <String>[]) {
      try {
        maps.add(MindMap.fromJson(jsonDecode(s)));
      } catch (_) {}
    }
    return _maps = maps;
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_key, [for (final m in _maps!) jsonEncode(m.toJson())]);
    notifyListeners();
  }

  Future<void> add(MindMap map) async {
    (await all()).insert(0, map);
    await _save();
  }

  /// Adds the maps of a backup that are not here yet.
  Future<void> merge(List<MindMap> maps) async {
    final here = await all();
    final ids = {for (final m in here) m.id};
    here
      ..addAll([for (final m in maps) if (ids.add(m.id)) m])
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    await _save();
  }

  Future<void> remove(String id) async {
    (await all()).removeWhere((m) => m.id == id);
    await _save();
  }
}
