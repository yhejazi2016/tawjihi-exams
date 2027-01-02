import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'data_service.dart';
import 'models.dart';
import 'picture_files_web.dart' if (dart.library.io) 'picture_files_io.dart';

export 'picture_files_web.dart' if (dart.library.io) 'picture_files_io.dart';

/// The pictures of questions, looked for where they cost the student nothing
/// first: the small copies inside the app (data/app_images), then those
/// downloaded before, then the internet. A downloaded picture stays on the
/// device, so it also shows without internet the next time.
class Pictures {
  static final instance = Pictures();

  final http.Client? _client;
  final PictureFiles _files;
  Pictures({this._client, this._files = const PictureFiles()});

  static const _published = '${DataService.remoteBase}images/';

  Future<Uint8List> load(String url) async => await _onDevice(url) ?? await _download(url);

  Future<Uint8List?> _onDevice(String url) async {
    if (url.startsWith(_published)) {
      try {
        final copy = await rootBundle.load('data/app_images/${url.substring(_published.length)}.webp');
        return copy.buffer.asUint8List(copy.offsetInBytes, copy.lengthInBytes);
      } catch (_) {
        // Published after this version of the app was built.
      }
    }
    try {
      return await _files.read(url);
    } catch (_) {
      return null;
    }
  }

  Future<Uint8List> _download(String url) async {
    final get = _client?.get ?? http.get;
    final res = await get(Uri.parse(url)).timeout(const Duration(seconds: 30));
    final type = res.headers['content-type'] ?? '';
    // Some networks answer with a login page instead of the picture.
    if (res.statusCode != 200 || !type.startsWith('image/')) {
      throw http.ClientException('${res.statusCode} $type', Uri.parse(url));
    }
    try {
      await _files.write(url, res.bodyBytes);
    } catch (_) {
      // No room on the device: the picture still shows this time.
    }
    return res.bodyBytes;
  }

  /// Downloads the pictures of [questions] that are not on the device yet, one
  /// at a time, so an exam opened with internet can be finished without it.
  Future<void> keep(Iterable<Question> questions) async {
    if (kIsWeb) return;
    for (final url in {for (final q in questions) ?q.image}) {
      try {
        await load(url);
      } catch (_) {
        // Tried again when the question is shown.
      }
    }
  }
}

/// Shows a picture found by [Pictures].
@immutable
class QuestionPicture extends ImageProvider<QuestionPicture> {
  final String url;
  final Pictures pictures;
  const QuestionPicture(this.url, this.pictures);

  @override
  Future<QuestionPicture> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(QuestionPicture key, ImageDecoderCallback decode) =>
      MultiFrameImageStreamCompleter(codec: _codec(decode), scale: 1, debugLabel: url);

  Future<ui.Codec> _codec(ImageDecoderCallback decode) async {
    try {
      return await decode(await ui.ImmutableBuffer.fromUint8List(await pictures.load(url)));
    } catch (_) {
      // Forget the failure, so that a retry looks again.
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(this));
      rethrow;
    }
  }

  @override
  bool operator ==(Object other) => other is QuestionPicture && other.url == url && other.pictures == pictures;

  @override
  int get hashCode => Object.hash(url, pictures);
}
