import 'dart:typed_data';

/// The browser keeps downloaded pictures itself.
class PictureFiles {
  const PictureFiles([Object? folder]);
  Future<Uint8List?> read(String url) async => null;
  Future<void> write(String url, Uint8List bytes) async {}
}
