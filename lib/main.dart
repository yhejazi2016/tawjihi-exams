import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/branch_screen.dart';
import 'screens/shell.dart';
import 'screens/teacher_exam_screen.dart';
import 'shared_exam.dart';
import 'store.dart';
import 'tutor_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.instance.init();
  await TutorService.loadAvailable();
  unawaited(TutorService.refreshAvailable());
  unawaited(Store.instance.answerQueue.send());
  unawaited(Store.instance.examReports.send());
  if (kIsWeb) TeacherExamScreen.fromLink = examCode(Uri.base.toString());
  runApp(const TawjihiApp());
}

class TawjihiApp extends StatelessWidget {
  const TawjihiApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF0D47A1));
    return MaterialApp(
      title: 'مُرشِد',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: scheme,
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          centerTitle: true,
        ),
        cardTheme: const CardThemeData(margin: EdgeInsets.zero),
      ),
      home: ListenableBuilder(
        listenable: Store.instance,
        builder: (context, _) =>
            Store.instance.branch == null ? const BranchScreen() : const Shell(),
      ),
    );
  }
}
