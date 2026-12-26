import 'dart:ui' as ui;

import 'package:file_picker_platform_interface/file_picker_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';
import 'package:tawjihi_exams/mindmap.dart';
import 'package:tawjihi_exams/screens/mindmap_screen.dart';

MindMap sample(int branches, int leaves) => MindMap(
      id: 'm',
      title: 'قانون أوم: V/I',
      createdAt: DateTime(2026),
      root: MindNode('قانون أوم', children: [
        for (var b = 0; b < branches; b++)
          MindNode('فرع $b', children: [
            for (var l = 0; l < leaves; l++) MindNode('فكرة $l', note: 'شرح طويل يصف الفكرة كاملة ' * 8),
          ]),
      ]),
    );

class FakeShare extends SharePlatform {
  ShareParams? params;
  @override
  Future<ShareResult> share(ShareParams p) async {
    params = p;
    return const ShareResult('', ShareResultStatus.success);
  }
}

class FakePicker extends FilePickerPlatform {
  Uri? answer;
  Object? error;
  String? name;
  Uint8List? bytes;

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileSaving,
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    name = fileName;
    this.bytes = bytes;
    if (error != null) throw error!;
    return answer;
  }
}

const png = [0x89, 0x50, 0x4E, 0x47];

void main() {
  test('file names are safe', () {
    expect(mindMapFileName('قانون أوم: V/I'), 'قانون أوم V I.png');
    expect(mindMapFileName('..'), 'خارطة مفاهيمية.png');
    expect(mindMapFileName('ا' * 300).length, 64);
  });

  testWidgets('pictures stay within the size old phones can draw', (tester) async {
    await tester.runAsync(() async {
      for (final m in [sample(0, 0), sample(3, 2), sample(8, 7)]) {
        final bytes = await renderMindMap(m, subject: 'الفيزياء', primary: Colors.blue);
        final image = (await (await ui.instantiateImageCodec(bytes)).getNextFrame()).image;
        expect(image.width, lessThanOrEqualTo(4096));
        expect(image.height, lessThanOrEqualTo(4096));
        expect(image.width, greaterThan(400));
      }
    });
  });

  group('the share button', () {
    late FakeShare share;
    late FakePicker picker;
    setUp(() {
      SharePlatform.instance = share = FakeShare();
      FilePickerPlatform.instance = picker = FakePicker();
    });

    Future<void> choose(WidgetTester tester, String option) async {
      await tester.pumpWidget(MaterialApp(home: MindMapScreen(map: sample(3, 2))));
      await tester.tap(find.byTooltip('مشاركة أو حفظ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(option));
      // Drawing the picture needs real time, outside the test's fake clock.
      for (var i = 0; i < 40 && (i < 3 || find.byType(CircularProgressIndicator).evaluate().isNotEmpty); i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(find.byType(CircularProgressIndicator), findsNothing);
    }

    testWidgets('shares a named picture', (tester) async {
      await choose(tester, 'مشاركة مع الطلاب');
      expect(share.params!.fileNameOverrides, ['قانون أوم V I.png']);
      final bytes = await tester.runAsync(() => share.params!.files!.single.readAsBytes());
      expect(bytes!.sublist(0, 4), png);
    });

    testWidgets('saves a picture and says so', (tester) async {
      picker.answer = Uri.parse('content://x/1');
      await choose(tester, 'حفظ على الجهاز');
      expect(picker.name, 'قانون أوم V I.png');
      expect(picker.bytes!.sublist(0, 4), png);
      expect(find.text('حُفظت الخارطة كصورة على جهازك'), findsOneWidget);
    });

    testWidgets('says nothing when the student cancels', (tester) async {
      await choose(tester, 'حفظ على الجهاز');
      expect(picker.bytes, isNotNull);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('says when saving fails', (tester) async {
      picker.error = PlatformException(code: 'full');
      await choose(tester, 'حفظ على الجهاز');
      expect(find.text('تعذّر حفظ الخارطة. حاول مجدداً'), findsOneWidget);
    });
  });
}
