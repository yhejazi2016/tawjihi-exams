import 'package:material_ui/material_ui.dart';

import 'access.dart';
import 'circuit.dart';
import 'collision.dart';
import 'diptote.dart';
import 'genetics.dart';
import 'mag_force.dart';
import 'models.dart';
import 'screens/access_query_screen.dart';
import 'screens/access_screen.dart';
import 'screens/acid_base_screen.dart';
import 'screens/collision_screen.dart';
import 'screens/diptote_screen.dart';
import 'screens/genetics_screen.dart';
import 'screens/mag_force_screen.dart';
import 'screens/secant_screen.dart';
import 'screens/circuit_screen.dart';
import 'screens/tenses_screen.dart';
import 'screens/timeline_screen.dart';
import 'secant.dart';
import 'tenses.dart';
import 'timeline.dart';

/// The lab: experiments the student runs inside the app, offline. To add one,
/// add it to [experiments] and teach [labScreen] its `kind`.
class Experiment {
  final String kind, subjectId, title, subtitle;
  final IconData icon;
  final Widget Function() open;

  /// Ideas of `data/topics.json` the experiment teaches. The lab page shows how
  /// many of their past questions the student has mastered.
  final Set<String> topics;
  const Experiment(
    this.kind,
    this.subjectId,
    this.title,
    this.subtitle,
    this.icon,
    this.open, {
    this.topics = const {},
  });
}

final experiments = [
  Experiment(
    'circuit',
    'physics',
    'الدارات وقانونا كيرتشوف',
    'غيّر البطاريات والمقاومات، وخمّن اتجاه التيار، ثم تتبّع الجهد حول الحلقة',
    Icons.electrical_services_outlined,
    () => const CircuitScreen(),
    topics: {'physics-circuits'},
  ),
  Experiment(
    'access',
    'it',
    'قواعد بيانات Access',
    'صمّم جدولاً، واكتب استعلامات الاختيار والتحديث، وشاهد نتيجتها فوراً',
    Icons.table_chart_outlined,
    () => const AccessScreen(),
    topics: {'it-db', 'it-sql'},
  ),
  Experiment(
    'mag-force',
    'physics',
    'القوة المغناطيسية',
    'أطلق شحنة في مجال مغناطيسي، وخمّن اتجاه القوة، ثم شاهد مسارها',
    Icons.explore_outlined,
    () => const MagForceScreen(),
    topics: {'physics-mag-force'},
  ),
  Experiment(
    'collision',
    'physics',
    'التصادمات',
    'غيّر الكتلة والسرعة، وخمّن النتيجة، ثم شاهد ما يحدث للزخم والطاقة',
    Icons.sports_baseball_outlined,
    () => const CollisionScreen(),
    topics: {'physics-collisions'},
  ),
  Experiment(
    'acid-base',
    'chemistry',
    'الحموض والقواعد',
    'أضف حمضاً أو قاعدة أو ملحاً، وخمّن النتيجة، ثم شاهد الرقم الهيدروجيني ولون المحلول يتغيران',
    Icons.science_outlined,
    () => const AcidBaseScreen(),
    topics: acidBaseTopics,
  ),
  Experiment(
    'genetics',
    'biology',
    'الوراثة',
    'اختر صفات الأبوين، وخمّن النسل، ثم شاهد جدول التزاوج يمتلئ ونسب الأبناء تظهر',
    Icons.family_restroom_outlined,
    () => const GeneticsScreen(),
    topics: geneticsTopics,
  ),
  // The same experiment for both branches; see SecantScreen.literary.
  Experiment(
    'secant',
    'math',
    'من القاطع إلى المماس',
    'قرّب نقطة من أخرى على المنحنى، وشاهد متوسط التغير يتحول إلى المشتقة',
    Icons.show_chart,
    () => const SecantScreen(literary: false),
    topics: {'math-rate', 'math-tangent'},
  ),
  Experiment(
    'secant',
    'mathlit',
    'من القاطع إلى المماس',
    'احسب متوسط التغير وميل القاطع، وشاهد كيف يصبح مشتقة',
    Icons.show_chart,
    () => const SecantScreen(literary: true),
    topics: {'mathlit-rate'},
  ),
  Experiment(
    'diptote',
    'arabic',
    'الممنوع من الصرف',
    'بدّل الاسم في الجملة، وخمّن علامة آخره، ثم شاهدها تتغير واعرف السبب',
    Icons.edit_note,
    () => const DiptoteScreen(),
    topics: {'arabic-diptotes'},
  ),
  Experiment(
    'tense',
    'english',
    'الأزمنة',
    'غيّر زمن الجملة، وخمّن صيغة الفعل، ثم شاهد الجملة والخط الزمني يتغيران',
    Icons.timeline,
    () => const TensesScreen(),
    topics: {'english-tenses'},
  ),
  Experiment(
    'timeline',
    'history',
    'الخط الزمني',
    'رتّب الأحداث وخمّن سنواتها، ثم حرّك الخط الزمني وشاهد ما الذي مهّد لكل حدث',
    Icons.history_edu,
    () => const TimelineScreen(),
    topics: {for (final l in timelines) l.topic},
  ),
];

List<Experiment> experimentsOf(String subjectId) => [
  for (final e in experiments)
    if (e.subjectId == subjectId) e,
];

/// The experiment set up with a question's numbers (its `lab` field), or null
/// when there is none or this version of the app does not know its kind.
Widget? labScreen(Map<String, dynamic>? lab) {
  try {
    return switch (lab?['kind']) {
      'mag-force' => MagForceScreen(preset: MagRun.fromJson(lab!), note: lab['note'] as String?),
      'collision' => CollisionScreen(preset: Collision.fromJson(lab!), note: lab['note'] as String?),
      'access-select' || 'access-update' => AccessQueryScreen(
        update: lab!['kind'] == 'access-update',
        preset: GridQuery.fromJson(lab),
        note: lab['note'] as String?,
      ),
      'access-table' => AccessTableScreen(
        design: tableDesigns.firstWhere((d) => d.id == lab!['design']),
        note: lab!['note'] as String?,
      ),
      'acid-base' => AcidBaseScreen.fromJson(lab!),
      'secant' => SecantScreen(
        literary: lab!['subject'] == 'mathlit',
        preset: Secant.fromJson(lab),
        note: lab['note'] as String?,
      ),
      'circuit' => CircuitScreen(preset: Circuit.fromJson(lab!), note: lab['note'] as String?),
      'diptote' => DiptoteScreen(preset: Phrase.fromJson(lab!), note: lab['note'] as String?),
      'genetics' => GeneticsScreen(preset: Cross.fromJson(lab!), note: lab['note'] as String?),
      'tense' => TensesScreen(
        preset: Sentence.fromJson(lab!),
        from: lab['from'] as String?,
        note: lab['note'] as String?,
      ),
      'timeline' => TimelineScreen.fromJson(lab!),
      _ => null,
    };
  } catch (_) {
    return null; // Numbers we cannot use: the question simply has no button.
  }
}

/// «جرّبها بنفسك» under an answered question. It shows only after the answer,
/// because the experiment gives the answer away.
class LabButton extends StatelessWidget {
  final Question question;
  const LabButton(this.question, {super.key});

  @override
  Widget build(BuildContext context) {
    final screen = labScreen(question.lab);
    if (screen == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.tonalIcon(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
          icon: const Icon(Icons.science_outlined),
          label: const Text('جرّبها بنفسك'),
        ),
      ),
    );
  }
}

/// The experiments of a subject, on its practice page; empty when it has none.
class LabCards extends StatelessWidget {
  final String subjectId;
  const LabCards(this.subjectId, {super.key});

  @override
  Widget build(BuildContext context) => Column(children: [
    for (final e in experiments)
      if (e.subjectId == subjectId)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Card(
            child: ListTile(
              leading: Icon(e.icon, color: Theme.of(context).colorScheme.primary),
              title: Text('المختبر: ${e.title}'),
              subtitle: Text(e.subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => e.open())),
            ),
          ),
        ),
  ]);
}
