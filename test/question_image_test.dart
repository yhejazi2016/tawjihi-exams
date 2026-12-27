import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tawjihi_exams/ui.dart';

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  testWidgets('a figure that fails to download says so and can be retried', (tester) async {
    debugNetworkImageHttpClientProvider = () => HttpOverrides.runWithHttpOverrides(HttpClient.new, _RealHttp());
    final (server, requests) = (await tester.runAsync(() async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final requests = <String>[];
      server.listen((r) async {
        requests.add(r.uri.path);
        if (requests.length == 1) {
          r.response.statusCode = 503;
        } else {
          r.response.add(_png);
        }
        await r.response.close();
      });
      return (server, requests);
    }))!;

    Future<void> settle() async {
      // The download alternates between real sockets and the test's own clock.
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump();
      }
    }

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: QuestionImage('http://127.0.0.1:${server.port}/q.png')),
    ));
    await settle();
    expect(find.textContaining('لهذا السؤال صورة لم تُحمَّل'), findsOneWidget);

    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pump();
    await settle();
    expect(requests, ['/q.png', '/q.png']);
    expect(find.textContaining('لهذا السؤال صورة لم تُحمَّل'), findsNothing);
    expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);

    await tester.pump(const Duration(seconds: 16)); // the idle connection's timer
    await tester.runAsync(() => server.close(force: true));
    debugNetworkImageHttpClientProvider = null;
  });
}

class _RealHttp extends HttpOverrides {}
