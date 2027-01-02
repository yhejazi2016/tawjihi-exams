import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../regions.dart';
import '../shared_exam.dart';
import '../store.dart';
import '../ui.dart';

/// The teacher decides who sees an exam: their own students, by its code, or
/// every student of the streams and region they choose.
class AudiencePicker extends StatelessWidget {
  final Subject subject;
  final Audience value;
  final List<PracticeItem> items;

  /// Region of the questions the teacher asked for; null when it makes no
  /// difference in this subject.
  final Region? region;

  /// Null while the exam is being sent.
  final ValueChanged<Audience>? onChanged;
  const AudiencePicker({
    super.key,
    required this.subject,
    required this.value,
    required this.items,
    this.region,
    required this.onChanged,
  });

  /// Gaza students do not see this subject at all.
  bool get _westBankOnly => Store.instance.exemptions.hiddenSubjects.contains(subject.id);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final change = onChanged;
    Widget gap(String title) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Text(title, style: theme.textTheme.titleSmall),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('من يرى الاختبار؟', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('طلابي فقط'), icon: Icon(Icons.link)),
            ButtonSegment(value: true, label: Text('كل الطلاب'), icon: Icon(Icons.public)),
          ],
          selected: {value.all},
          onSelectionChanged: change == null
              ? null
              : (s) => change(
                  s.single
                      ? Audience.everyone({...subject.branches}, region: _westBankOnly ? Region.westbank : region)
                      : const Audience.myClass(),
                ),
        ),
        const SizedBox(height: 8),
        Text(
          value.all
              ? 'يظهر داخل المادة في قسم «من المعلمين»، بعد أن تنشره إدارة التطبيق.'
              : 'يفتحه من ترسل إليه الرابط أو الرمز فقط، ويصل إليه مباشرة.',
          style: theme.textTheme.bodySmall,
        ),
        if (value.all) ...[
          if (subject.branches.length > 1) ...[
            gap('الفروع'),
            FutureBuilder<Catalog>(
              future: loadCatalog(),
              builder: (context, snap) => Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final b in snap.data?.branches ?? const <Branch>[])
                    if (subject.branches.contains(b.id))
                      FilterChip(
                        label: Text(b.name),
                        selected: value.branches.contains(b.id),
                        onSelected: change == null
                            ? null
                            : (on) => change(
                                Audience.everyone(
                                  on ? {...value.branches, b.id} : ({...value.branches}..remove(b.id)),
                                  region: value.region,
                                ),
                              ),
                      ),
                ],
              ),
            ),
          ],
          if (!_westBankOnly) ...[
            gap('المنطقة'),
            Wrap(
              spacing: 8,
              children: [
                for (final (r, label) in const [(null, 'غزة والضفة'), (Region.gaza, 'غزة'), (Region.westbank, 'الضفة')])
                  ChoiceChip(
                    label: Text(label),
                    selected: value.region == r,
                    onSelected: change == null ? null : (_) => change(Audience.everyone(value.branches, region: r)),
                  ),
              ],
            ),
            if (_exempt case final n when n > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'فيه ${questionsCount(n)} من موضوعات معفى منها طلاب غزة، وتظهر عندهم بعلامة «${ExemptMark.label}». '
                  'استبدلها، أو اجعل الاختبار لطلاب الضفة.',
                  style: TextStyle(color: Colors.orange.shade900),
                ),
              ),
          ],
        ],
      ],
    );
  }

  /// Questions some of the Gaza students who would see the exam are exempt from.
  int get _exempt => value.region == Region.westbank
      ? 0
      : items.where((i) => value.branches.any((b) => Store.instance.exemptions.covers(i.key, branch: b))).length;
}
