import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart' show ZLibEncoder;

/// One page of a PDF as a compressed picture.
class PdfPage {
  final int width, height;
  final bool colour;
  final Uint8List data;
  const PdfPage(this.width, this.height, this.colour, this.data);

  /// Packs [rgba], an opaque picture. Pages without colour, which is most of
  /// them, are kept in grey and take far less room.
  factory PdfPage.pack((Uint8List rgba, int width, int height) picture) {
    final (rgba, width, height) = picture;
    var colour = false;
    for (var i = 0; i < rgba.length && !colour; i += 4) {
      final r = rgba[i], g = rgba[i + 1], b = rgba[i + 2];
      colour = (r - g).abs() > 12 || (g - b).abs() > 12 || (r - b).abs() > 12;
    }
    final channels = colour ? 3 : 1;
    final row = width * channels;
    // Each row is stored as its difference from the one above (PNG filter 2).
    final out = Uint8List(height * (row + 1));
    var to = 0;
    for (var y = 0; y < height; y++) {
      out[to++] = 2;
      var from = y * width * 4;
      final above = y == 0 ? -1 : from - width * 4;
      for (var x = 0; x < width; x++, from += 4) {
        for (var c = 0; c < channels; c++) {
          // Green alone stands for a grey pixel.
          final k = colour ? c : 1;
          out[to++] = rgba[from + k] - (above < 0 ? 0 : rgba[above + x * 4 + k]);
        }
      }
    }
    return PdfPage(width, height, colour, Uint8List.fromList(const ZLibEncoder().encodeBytes(out)));
  }
}

/// A PDF whose pages are pictures. Flutter shapes the Arabic and draws the
/// formulas, so the file looks the same in every reader and on every printer.
Uint8List buildPdf(List<PdfPage> pages, {required String title, required double width, required double height}) {
  final out = BytesBuilder();
  final offsets = <int>[];
  void text(String s) => out.add(ascii.encode(s));
  void object(String dict, [Uint8List? stream]) {
    offsets.add(out.length);
    text('${offsets.length} 0 obj\n');
    if (stream == null) {
      text('<< $dict >>');
    } else {
      text('<< $dict /Length ${stream.length} >>\nstream\n');
      out.add(stream);
      text('\nendstream');
    }
    text('\nendobj\n');
  }

  text('%PDF-1.5\n');
  out.add([0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A]); // tells readers the file is binary
  // Objects 1 to 3 describe the file; then each page takes three.
  int pageId(int i) => 4 + i * 3;
  final hex = [0xFEFF, ...title.codeUnits].map((c) => c.toRadixString(16).padLeft(4, '0')).join();
  object('/Type /Catalog /Pages 2 0 R /Lang (ar) /ViewerPreferences << /Direction /R2L /DisplayDocTitle true >>');
  object('/Type /Pages /Count ${pages.length} /Kids [${[for (var i = 0; i < pages.length; i++) '${pageId(i)} 0 R'].join(' ')}]');
  object('/Title <$hex>');
  for (final (i, p) in pages.indexed) {
    final id = pageId(i);
    object(
      '/Type /Page /Parent 2 0 R /MediaBox [0 0 $width $height] '
      '/Resources << /XObject << /P ${id + 2} 0 R >> >> /Contents ${id + 1} 0 R',
    );
    object('', ascii.encode('q $width 0 0 $height 0 0 cm /P Do Q'));
    object(
      '/Type /XObject /Subtype /Image /Width ${p.width} /Height ${p.height} /BitsPerComponent 8 '
      '/ColorSpace /${p.colour ? 'DeviceRGB' : 'DeviceGray'} /Filter /FlateDecode '
      '/DecodeParms << /Predictor 15 /Colors ${p.colour ? 3 : 1} /Columns ${p.width} >>',
      p.data,
    );
  }
  final xref = out.length;
  text('xref\n0 ${offsets.length + 1}\n0000000000 65535 f \n');
  for (final o in offsets) {
    text('${'$o'.padLeft(10, '0')} 00000 n \n');
  }
  text('trailer\n<< /Size ${offsets.length + 1} /Root 1 0 R /Info 3 0 R >>\nstartxref\n$xref\n%%EOF\n');
  return out.takeBytes();
}
