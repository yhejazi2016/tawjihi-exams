import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:file_picker_platform_interface/file_picker_platform_interface.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tawjihi_exams/exam_paper.dart';
import 'package:tawjihi_exams/models.dart';
import 'package:tawjihi_exams/pdf_file.dart';
import 'package:tawjihi_exams/screens/paper_sheet.dart';

Question mcq(String text, List<String> options) => Question(id: 1, text: text, options: options, answer: 1, explanation: 'لأن');

void main() {
  test('questions move whole to the next page and long ones are cut', () {
    final pages = paginate([
      (heights: [40, 20], keep: true),
      (heights: [30, 20], keep: true),
      (heights: [60, 60, 20], keep: true),
      (heights: [10, 10, 10], keep: false),
    ], room: 100, gap: 5);
    expect(pages, [
      [(0, 0.0), (1, 0.0)],
      [(2, 0.0), (3, 0.0)],
      [(4, 0.0)],
      [(5, 0.0), (6, 0.0)],
      [(7, 0.0), (8, 0.0), (9, 0.0)],
    ]);
  });

  test('a solution is cut where the page ends', () {
    final pages = paginate([
      (heights: [50], keep: false),
      (heights: [10, 10, 10, 10], keep: false),
    ], room: 80, gap: 5);
    expect(pages, [
      [(0, 0.0), (1, 5.0), (2, 0.0)],
      [(3, 0.0), (4, 0.0)],
    ]);
  });

  test('brackets around Arabic stay with it', () {
    expect(paperBidi('الطراز Tt (مع AB) على'), 'الطراز \u202ATt\u202C (مع \u202AAB\u202C) على');
    expect(paperBidi('عندما f(1) = 3.'), 'عندما \u202Af(1) = 3\u202C.');
    expect(paperBidi('F = الدفع / Δt = 2'), '\u202AF\u202C = الدفع / \u202AΔt = 2\u202C');
    expect(paperBidi('قيمة -5 هي'), 'قيمة \u202A-5\u202C هي');
  });

  test('English questions read left to right, formulas in Arabic ones do not', () {
    expect(paperDirection('Choose the correct answer'), TextDirection.ltr);
    expect(paperDirection('احسب قيمة المقاومة إذا كان V = 3'), TextDirection.rtl);
  });

  test('the PDF points at its own objects and keeps the picture', () {
    final rgba = Uint8List.fromList([for (var i = 0; i < 6; i++) ...[i * 40, i * 40, i * 40, 255]]);
    final page = PdfPage.pack((rgba, 2, 3));
    expect(page.colour, isFalse);
    expect(const ZLibDecoder().decodeBytes(page.data), [2, 0, 40, 2, 80, 80, 2, 80, 80]);
    expect(PdfPage.pack((Uint8List.fromList([200, 0, 0, 255]), 1, 1)).colour, isTrue);

    final pdf = latin1.decode(buildPdf([page, page], title: 'اختبار', width: 595, height: 842));
    final start = int.parse(RegExp(r'startxref\n(\d+)').firstMatch(pdf)![1]!);
    expect(pdf.substring(start, start + 4), 'xref');
    final offsets = [for (final m in RegExp(r'(\d{10}) 00000 n').allMatches(pdf)) int.parse(m[1]!)];
    expect(offsets, hasLength(9));
    for (final (i, o) in offsets.indexed) {
      expect(pdf.substring(o), startsWith('${i + 1} 0 obj'));
    }
    expect(pdf, contains('/Count 2'));
  });

  testWidgets('a teacher prepares each paper, then saves it', (tester) async {
    final picker = FilePickerPlatform.instance = _Picker();
    final paper = ExamPaper(
      title: 'اختبار: الوحدة 1/2',
      subject: 'الرياضيات',
      minutes: 30,
      missing: 1,
      questions: [
        mcq(r'ما قيمة $\frac{١}{٢}$؟', ['١', r'$\sqrt{٢}$', '٣', '٤']),
        Question(id: 2, type: 'written', text: 'علّل', options: const [], answer: 1, modelAnswer: 'سطر\nسطر'),
        for (var i = 0; i < 30; i++) mcq('سؤال طويل ' * 30, ['أ', 'ب']),
      ],
    );
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: PaperSheet(load: () async => paper))));
    for (final kind in PaperKind.values) {
      await tester.tap(find.text('جهّز ${kind.label}'));
      // Drawing and packing the pages need real time.
      for (var i = 0; i < 400 && (i < 3 || find.byType(CircularProgressIndicator).evaluate().isNotEmpty); i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.textContaining('الملف جاهز'), findsNWidgets(kind.index + 1));
      expect(find.textContaining('لم يعد في التطبيق'), findsOneWidget);
      await tester.tap(find.text('حفظ').at(kind.index));
      await tester.pump();
      expect(picker.name, '${kind.label} - اختبار الوحدة 1 2.pdf');
      expect(latin1.decode(picker.bytes!.sublist(0, 5)), '%PDF-');
      expect(find.text('حُفظت ${kind.label} على جهازك'), findsOneWidget);
    }
  });

  testWidgets('says why a paper could not be made', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: PaperSheet(load: () async => throw const PaperError('لا صورة')))),
    );
    await tester.tap(find.text('جهّز ورقة الأسئلة'));
    await tester.pump();
    await tester.pump();
    expect(find.text('لا صورة'), findsOneWidget);
    expect(find.text('جهّز ورقة الأسئلة'), findsOneWidget);
  });
}

class _Picker extends FilePickerPlatform {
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
    return Uri.parse('content://x/1');
  }
}
