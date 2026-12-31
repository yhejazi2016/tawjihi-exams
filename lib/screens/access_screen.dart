import 'package:material_ui/material_ui.dart';

import '../access.dart';
import '../celebrate.dart';
import 'access_query_screen.dart';
import 'lab_parts.dart';

/// The Access lab: its three exercises.
class AccessScreen extends StatelessWidget {
  const AccessScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('المختبر: قواعد بيانات Access')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          const Text('تدرّب على Access من هاتفك، دون حاسوب ودون إنترنت.', style: TextStyle(height: 1.6)),
          const SizedBox(height: 8),
          for (final (icon, title, about, screen) in <(IconData, String, String, Widget)>[
            (
              Icons.table_chart_outlined, 'صمّم الجدول',
              'اختر نوع البيانات لكل حقل، وعيّن المفتاح الأساسي',
              const AccessTableScreen(),
            ),
            (
              Icons.filter_alt_outlined, 'استعلام الاختيار',
              'اكتب المعيار، وخمّن السجلات التي ستظهر، ثم شغّل الاستعلام',
              const AccessQueryScreen(update: false),
            ),
            (
              Icons.edit_note, 'استعلام التحديث',
              'غيّر قيم السجلات، وقارن الجدول قبل التحديث وبعده',
              const AccessQueryScreen(update: true),
            ),
          ])
            Card(
              child: ListTile(
                leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
                title: Text(title),
                subtitle: Text(about),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
              ),
            ),
        ]),
      ),
    ),
  );
}

/// «صمّم الجدول»: a data type for each field and the primary key, with the
/// reason shown at once when a choice does not fit.
class AccessTableScreen extends StatefulWidget {
  /// The table a question opens, and what it has to do with the question.
  final TableDesign? design;
  final String? note;
  const AccessTableScreen({super.key, this.design, this.note});
  @override
  State<AccessTableScreen> createState() => _AccessTableScreenState();
}

class _AccessTableScreenState extends State<AccessTableScreen> {
  late TableDesign _design = widget.design ?? tableDesigns.first;
  final _types = <String, List<DataType?>>{};
  final _keys = <String, Set<int>>{};

  List<DataType?> get _type => _types.putIfAbsent(_design.id, () => List.filled(_design.fields.length, null));
  Set<int> get _key => _keys.putIfAbsent(_design.id, () => {});

  bool get _keyRight => _key.length == _design.key.length && _key.containsAll(_design.key);
  bool get _done => _keyRight && _design.fields.indexed.every((f) => _type[f.$1] == f.$2.type);

  void _change(VoidCallback change) {
    final before = _done;
    setState(change);
    if (_done && !before) celebrate(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final next = tableDesigns[(tableDesigns.indexOf(_design) + 1) % tableDesigns.length];
    Widget narrow(Widget child) =>
        Center(heightFactor: 1, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: child));
    return Scaffold(
      appBar: AppBar(title: const Text('المختبر: صمّم الجدول')),
      body: narrow(ListView(
        key: ValueKey(_design.id),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          if (widget.note != null) LabNote('من سؤالك إلى التجربة', text: widget.note),
          Wrap(spacing: 8, children: [
            for (final d in tableDesigns)
              ChoiceChip(label: Text(d.title), selected: d == _design, onSelected: (_) => setState(() => _design = d)),
          ]),
          const SizedBox(height: 8),
          Text(codeProse('صمّم الجدول ${_design.table}'), style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          const Text(
            'اختر لكل حقل النوع الذي يناسب قيمه ويستهلك أقل مساحة تخزين، وللكسور اختر الأدق. ثم اضغط على المفتاح بجانب الحقل الذي يميّز كل سجل.',
            style: TextStyle(height: 1.6),
          ),
          const SizedBox(height: 8),
          for (final (i, f) in _design.fields.indexed) _field(context, i, f),
          if (_key.isEmpty)
            Text('لم تعيّن المفتاح الأساسي بعد.', style: theme.textTheme.bodySmall)
          else if (_keyRight)
            LabVerdict(true, _key.length > 1
                ? 'المفتاح الأساسي صحيح، وهو مفتاح مركّب من حقلين.'
                : 'المفتاح الأساسي صحيح: قيمته لا تتكرر ولا تبقى فارغة.'),
          if (_done) ...[
            const SizedBox(height: 12),
            const LabNote(
              'أحسنت، اكتمل الجدول',
              text: 'إذا صلح للحقل أكثر من نوع، نختار الذي يستهلك مساحة أقل. أما الحقول الكسرية، مثل المعدل، فنعتمد لها Double. والمفتاح الأساسي قيمته فريدة ولا تكون فارغة.',
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => setState(() => _design = next),
              icon: const Icon(Icons.table_chart_outlined),
              label: Text('صمّم جدولاً آخر: ${next.title}'),
            ),
          ],
          const SizedBox(height: 12),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text('أنواع البيانات في الكتاب'),
            children: [
              for (final t in DataType.values)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(t.arabic),
                  subtitle: Text(codeProse(switch (t) {
                    DataType.text => 'حتى 255 رمزاً',
                    DataType.memo => 'للنصوص الطويلة، حتى 65536 رمزاً',
                    DataType.date => 'للتاريخ والوقت',
                    DataType.autoNumber => 'رقم فريد يزداد مع كل سجل جديد',
                    DataType.byte => '1 بايت، من 0 إلى 255',
                    DataType.integer => '2 بايت، حتى 32767',
                    DataType.long => '4 بايت، حتى 2147483647',
                    DataType.single => '4 بايت، بدقة نحو 7 خانات',
                    DataType.double => '8 بايت، بدقة نحو 15 خانة',
                  })),
                  trailing: Text(t.english, textDirection: TextDirection.ltr),
                ),
            ],
          ),
        ],
      )),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: narrow(SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(padding: const EdgeInsets.all(14)),
              onPressed: () => practiseAccess(context, 'تصميم الجداول', kinds: {'access-table'}, topic: 'it-db'),
              child: const Text('حلّ أسئلة قواعد البيانات في الامتحانات السابقة', textAlign: TextAlign.center),
            ),
          )),
        ),
      ),
    );
  }

  Widget _field(BuildContext context, int i, DesignField f) {
    final scheme = Theme.of(context).colorScheme;
    final type = _type[i], marked = _key.contains(i);
    final wrong = type == null ? null : f.wrong(type);
    final wrongKey = marked ? _design.wrongKey(i, _key) : null;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(f.name, textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(codeProse(f.about), style: const TextStyle(height: 1.5)),
              ]),
            ),
            IconButton(
              tooltip: marked ? 'أزل المفتاح عن ${f.name}' : 'اجعل ${f.name} مفتاحاً أساسياً',
              isSelected: marked,
              onPressed: () => _change(() => marked ? _key.remove(i) : _key.add(i)),
              icon: Icon(Icons.key_outlined, color: scheme.outline),
              selectedIcon: Icon(Icons.key, color: Colors.amber.shade800),
            ),
          ]),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              DropdownButton<DataType>(
                key: ValueKey('type-${f.name}'),
                value: type,
                isExpanded: true,
                hint: const Text('اختر نوع البيانات'),
                items: [
                  for (final t in DataType.values)
                    DropdownMenuItem(value: t, child: Text(codeProse('${t.arabic} (${t.english})'), overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (t) => _change(() => _type[i] = t),
              ),
              if (type != null)
                LabVerdict(wrong == null, wrong ?? (type.bytes == null ? 'نوع مناسب.' : 'نوع مناسب، ومساحته ${type.bytes} بايت.')),
              if (wrongKey != null) LabVerdict(false, 'المفتاح: $wrongKey'),
            ]),
          ),
        ]),
      ),
    );
  }
}
