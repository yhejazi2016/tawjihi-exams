import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';

/// Downloaded pictures, one file each, kept until the app is removed.
class PictureFiles {
  final Directory? _folder;
  const PictureFiles([this._folder]);

  Future<File> _file(String url) async {
    final folder = _folder ?? Directory('${(await getApplicationSupportDirectory()).path}/pictures');
    return File('${folder.path}/${sha1.convert(utf8.encode(url))}');
  }

  Future<Uint8List?> read(String url) async {
    final file = await _file(url);
    return await file.exists() ? file.readAsBytes() : null;
  }

  static int _writes = 0;

  Future<void> write(String url, Uint8List bytes) async {
    final file = await _file(url);
    await file.parent.create(recursive: true);
    // Renamed when complete, so a closed app never leaves half a picture.
    final part = File('${file.path}.${_writes++}.part');
    await part.writeAsBytes(bytes, flush: true);
    await part.rename(file.path);
  }
}
