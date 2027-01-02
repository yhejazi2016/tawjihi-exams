import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tawjihi_exams/data_service.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/pictures.dart';
import 'package:tawjihi_exams/ui.dart';

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);
const _new = '${DataService.remoteBase}images/published-later-q1.png';

http.Response _picture() => http.Response.bytes(_png, 200, headers: {'content-type': 'image/png'});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync('pictures'));
  tearDown(() => folder.deleteSync(recursive: true));

  Pictures offline() => Pictures(
    client: MockClient((_) => throw const SocketException('offline')),
    files: PictureFiles(folder),
  );

  Future<void> show(WidgetTester tester, String url, Pictures pictures) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: QuestionImage(url, pictures: pictures))));
  }

  Future<void> settle(WidgetTester tester) async {
    // Files and decoding alternate between real time and the test's own clock.
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
  }

  test('every published question has its picture inside the app', () async {
    final pictures = offline();
    final urls = <String>{};
    for (final file in Directory('data/exams').listSync().whereType<File>()) {
      for (final q in jsonDecode(file.readAsStringSync())['questions'] as List) {
        if (q['image'] case final String url) urls.add(url);
      }
    }
    expect(urls, isNotEmpty);
    for (final url in urls) {
      expect(await pictures.load(url), isNotEmpty, reason: url);
    }
  });

  testWidgets('a published picture shows without internet', (tester) async {
    await show(tester, '${DataService.remoteBase}images/physics-2025-1-q7.png', offline());
    await settle(tester);
    expect(tester.widget<RawImage>(find.byType(RawImage)).image!.width, 390);
  });

  testWidgets('a picture that fails to download says so and can be retried', (tester) async {
    var requests = 0;
    final pictures = Pictures(
      client: MockClient((_) async => ++requests == 1 ? http.Response('', 503) : _picture()),
      files: PictureFiles(folder),
    );
    await show(tester, _new, pictures);
    await settle(tester);
    expect(find.textContaining('لهذا السؤال صورة لم تُحمَّل'), findsOneWidget);

    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pump();
    await settle(tester);
    expect(requests, 2);
    expect(find.textContaining('لهذا السؤال صورة لم تُحمَّل'), findsNothing);
    expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
  });

  test('a picture downloaded once is there without internet', () async {
    final question = Question(id: 1, text: 'س', options: ['أ', 'ب'], answer: 0, image: _new);
    final online = Pictures(client: MockClient((_) async => _picture()), files: PictureFiles(folder));
    await expectLater(offline().load(_new), throwsA(isA<SocketException>()));
    await online.keep([question, question]);
    expect(await offline().load(_new), _png);
    expect(folder.listSync(), hasLength(1));
  });

  test('a login page is not kept as a picture', () async {
    final portal = Pictures(
      client: MockClient((_) async => http.Response('<html>', 200, headers: {'content-type': 'text/html'})),
      files: PictureFiles(folder),
    );
    await expectLater(portal.load(_new), throwsA(isA<http.ClientException>()));
    expect(folder.listSync(), isEmpty);
  });
}
