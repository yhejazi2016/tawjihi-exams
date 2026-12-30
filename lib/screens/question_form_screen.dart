import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../extract_service.dart';
import '../math_text.dart';
import '../models.dart';
import '../review_service.dart';
import '../store.dart';
import '../ui.dart';
import 'reviewer_screen.dart';

/// Matches MAX_IMAGE in worker/src/teacher_questions.ts.
const _maxImageBytes = 1000 * 1000;

/// Subjects whose formulas are drawn by [MathText].
const _mathSubjects = {'math', 'mathlit'};

/// What a teacher agrees to before sending anything. Google Play requires it
/// for content that other users will see.
const teacherTerms = [
  'السؤال والصورة من إعدادي، أو يحق لي نشرهما.',
  'لا إساءة ولا تحريض ولا محتوى جنسياً، ولا عنف يتجاوز ما يقتضيه المنهاج، ولا إعلانات.',
  'لا معلومات خاصة عن أحد، ولا صور طلاب.',
  'يصبح ما يُنشر جزءاً من ملفات الامتحانات العامة. وقد نحذف المخالف ونوقف رمز المعلم.',
];

/// Where a teacher writes a question, edits one that is not published yet,
/// corrects one in the app, or completes one read from their file. Pops true once it is sent.
class QuestionFormScreen extends StatefulWidget {
  final ReviewerSession session;
  final String code;
  final Map<String, List<String>> units;
  final MyQuestion? question;

  /// A question in the app to correct.
  final PracticeItem? corrects;

  /// A question read from the teacher's file.
  final DraftQuestion? draft;
  const QuestionFormScreen({
    super.key,
    required this.session,
    required this.code,
    required this.units,
    this.question,
    this.corrects,
    this.draft,
  });
  @override
  State<QuestionFormScreen> createState() => _QuestionFormScreenState();
}

class _QuestionFormScreenState extends State<QuestionFormScreen> {
  late final MyQuestion? _old = widget.question;
  late final PracticeItem? _corrects = widget.corrects;
  late final Question? _start = _old?.question ?? _corrects?.question ?? widget.draft?.question;
  late String? _subject =
      _old?.subject ?? _corrects?.exam.subjectId ?? widget.draft?.subject ?? (widget.session.subjects.length == 1 ? widget.session.subjects.first : null);
  late String _unit = _old?.unit ?? _start?.unit ?? '';
  late bool _written = _start?.isWritten ?? false;
  late final _text = _controller(_start?.text);
  late final _solution = _controller(_start?.modelAnswer);
  late final _explanation = _controller(_start?.explanation);
  late final List<TextEditingController> _options = [
    for (final o in _written || _start == null ? const ['', '', '', ''] : _start.options) _controller(o),
    // A file may not give the options clearly.
    if (!_written && _start != null) for (var i = _start.options.length; i < 2; i++) _controller(''),
  ];

  /// Index of the right option, or null until it is chosen.
  late int? _answer = _start == null || _written || _start.answer < 0 ? null : _start.answer;
  Uint8List? _image;
  late final bool _hadImage = _old?.hasImage ?? _start?.image != null;
  late bool _keepsImage = _hadImage;
  bool _changed = false, _sending = false;
  bool _agreed = Store.instance.teacherTerms;
  String? _error;

  TextEditingController _controller(String? text) => TextEditingController(text: text)..addListener(_typed);

  /// Also called when only the cursor moves, which is not a change.
  void _typed() {
    final typed = _typedText;
    if (typed == _lastTyped) return;
    setState(() {
      _lastTyped = typed;
      _changed = true;
    });
  }

  String get _typedText => [_text, _solution, _explanation, ..._options].map((c) => c.text).join('\u0001');
  late String _lastTyped = _typedText;

  @override
  void initState() {
    super.initState();
    _lastTyped; // read before anything is typed
  }

  void _set(VoidCallback change) => setState(() {
    change();
    _changed = true;
    _error = null;
  });

  @override
  void dispose() {
    for (final c in [_text, _solution, _explanation, ..._options]) {
      c.dispose();
    }
    super.dispose();
  }

  Question get _question => Question(
    id: 0,
    type: _written ? 'written' : 'mcq',
    text: _text.text.trim(),
    image: _keepsImage ? _start?.image : null,
    options: _written ? const [] : [for (final o in _options) o.text.trim()],
    answer: _written ? 1 : _answer ?? -1,
    modelAnswer: _written ? _solution.text.trim() : null,
    explanation: _explanation.text.trim().isEmpty ? null : _explanation.text.trim(),
  );

  /// What is still missing, or null.
  String? get _missing {
    final q = _question;
    if (_subject == null) return 'اختر المبحث';
    if (_unit.isEmpty && (widget.units[_subject]?.isNotEmpty ?? false)) return 'اختر الوحدة';
    if (q.text.isEmpty) return 'اكتب نص السؤال';
    if (widget.draft case final d? when d.figure && _image == null && q.text == d.question.text) {
      return 'أرفق صورة الرسم، أو عدّل نص السؤال ليُفهم دونه';
    }
    if (_written) return q.modelAnswer!.isEmpty ? 'اكتب الحل النموذجي' : null;
    if (q.options.any((o) => o.isEmpty)) return 'اكتب كل الخيارات، أو احذف الفارغ منها';
    if (q.options.toSet().length < q.options.length) return 'يوجد خياران متطابقان';
    if (_answer == null) return 'حدد الإجابة الصحيحة بالضغط على الدائرة بجانبها';
    return null;
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final x = await ImagePicker().pickImage(source: source, maxWidth: 1400, maxHeight: 1400, imageQuality: 80);
      if (x == null) return;
      final bytes = await x.readAsBytes();
      if (!mounted) return;
      if (bytes.length > _maxImageBytes) {
        setState(() => _error = 'الصورة كبيرة. قصّها أو اختر صورة أصغر');
        return;
      }
      _set(() {
        _image = bytes;
        _keepsImage = false;
      });
    } catch (_) {
      if (mounted) setState(() => _error = source == ImageSource.camera ? 'تعذّر فتح الكاميرا' : 'تعذّر فتح الصور');
    }
  }

  Future<void> _send() async {
    final missing = _missing ?? (_agreed ? null : 'وافق على شروط الإرسال أولاً');
    if (missing != null) {
      setState(() => _error = missing);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      if (!Store.instance.teacherTerms) await Store.instance.setTeacherTerms(true);
      await ReviewService.sendQuestion(
        widget.code,
        id: _old?.id,
        subject: _subject!,
        unit: _unit,
        question: _question,
        image: _image,
        corrects: _corrects,
        removeImage: _hadImage && !_keepsImage,
        fromFile: widget.draft != null,
      );
      if (mounted) Navigator.pop(context, true);
    } on ReviewError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _leave() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('الخروج دون إرسال؟'),
        content: const Text('لن يُحفظ ما كتبته.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('متابعة الكتابة')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('خروج')),
        ],
      ),
    );
    if (sure == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: !_changed && !_sending,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !_sending) _leave();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(_corrects != null ? 'تصحيح السؤال' : widget.draft != null ? 'سؤال من ملفك' : _old == null ? 'سؤال جديد' : 'تعديل السؤال')),
        body: AbsorbPointer(
          absorbing: _sending,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ..._place(),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('اختيار من متعدد')),
                    ButtonSegment(value: true, label: Text('مقالي')),
                  ],
                  selected: {_written},
                  onSelectionChanged: (v) => _set(() => _written = v.first),
                ),
                const SizedBox(height: 16),
                _field(_text, 'نص السؤال', maxLength: 3000, minLines: 3),
                if (_mathSubjects.contains(_subject)) const _MathHelp(),
                ..._picture(),
                const SizedBox(height: 16),
                if (_written)
                  _field(_solution, 'الحل النموذجي', maxLength: 5000, minLines: 4)
                else
                  ..._choices(theme),
                const SizedBox(height: 12),
                _field(
                  _explanation,
                  _written ? 'شرح إضافي (اختياري)' : 'شرح الحل (اختياري، ويفيد الطالب كثيراً)',
                  maxLength: 5000,
                  minLines: 2,
                ),
                const SizedBox(height: 8),
                if (_text.text.trim().isNotEmpty) _preview(theme),
                const SizedBox(height: 12),
                const Text('يُنشر ما تكتبه كما هو، فتأكد من نص السؤال وإجابته قبل الإرسال.'),
                const SizedBox(height: 4),
                Text(
                  _corrects != null || _old?.corrects != null
                      ? widget.session.consent
                            ? 'بعد نشر التصحيح يظهر اسمك تحت السؤال بصفتك من راجع الحل واعتمده.'
                            : 'لن يظهر اسمك تحت السؤال.'
                      : widget.session.consent
                      ? 'بعد نشر السؤال يظهر تحته «كتب السؤال: ${widget.session.name}». ويمكنك إخفاء اسمك من صفحة المراجعة في أي وقت.'
                      : 'لن يظهر اسمك تحت السؤال. إذا أردت إظهاره فوافق على ذلك من صفحة المراجعة.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                _terms(theme),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                  ),
                FilledButton(
                  style: FilledButton.styleFrom(padding: const EdgeInsets.all(14)),
                  onPressed: _sending ? null : _send,
                  child: Text(_sending ? 'جارٍ الإرسال...' : 'إرسال للنشر'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Open until the teacher has agreed once, then folded away.
  Widget _terms(ThemeData theme) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: ExpansionTile(
      title: const Text('شروط الإرسال'),
      initiallyExpanded: !_agreed,
      shape: const Border(),
      childrenPadding: const EdgeInsets.only(bottom: 8),
      children: [
        for (final t in teacherTerms)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('•  '),
              Expanded(child: Text(t)),
            ]),
          ),
        if (!Store.instance.teacherTerms)
          CheckboxListTile(
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('أوافق على شروط الإرسال'),
            value: _agreed,
            onChanged: (v) => _set(() => _agreed = v ?? false),
          ),
      ],
    ),
  );

  Widget _field(TextEditingController c, String label, {required int maxLength, int minLines = 1}) => TextField(
    controller: c,
    minLines: minLines,
    maxLines: 12,
    maxLength: maxLength,
    // The counter matters only near the limit.
    buildCounter: (_, {required currentLength, required isFocused, required maxLength}) =>
        currentLength > maxLength! * .9 ? Text('$currentLength/$maxLength') : null,
    decoration: InputDecoration(border: const OutlineInputBorder(), labelText: label, alignLabelWithHint: true),
  );

  List<Widget> _place() {
    final units = widget.units[_subject] ?? const <String>[];
    return [
      if (widget.session.subjects.length > 1 && _corrects == null && _old?.corrects == null) ...[
        FutureBuilder<Catalog>(
          future: loadCatalog(),
          builder: (context, snap) => DropdownButtonFormField<String>(
            initialValue: _subject,
            isExpanded: true,
            decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'المبحث'),
            items: [
              for (final id in widget.session.subjects)
                DropdownMenuItem(value: id, child: Text(snap.data?.subjectLabel(id) ?? id)),
            ],
            onChanged: (v) => _set(() {
              _subject = v;
              _unit = '';
            }),
          ),
        ),
        const SizedBox(height: 12),
      ],
      if (units.isNotEmpty) ...[
        DropdownButtonFormField<String>(
          // A new subject has other units, so the field starts again.
          key: ValueKey(_subject),
          initialValue: _unit.isEmpty ? null : _unit,
          isExpanded: true,
          decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'الوحدة'),
          items: [
            for (final u in {...units, if (_unit.isNotEmpty) _unit}) DropdownMenuItem(value: u, child: Text(u)),
          ],
          onChanged: (v) => _set(() => _unit = v ?? ''),
        ),
        const SizedBox(height: 12),
      ],
    ];
  }

  List<Widget> _picture() {
    if (_image != null || _keepsImage) {
      return [
        Row(
          children: [
            const Icon(Icons.image_outlined, size: 20),
            const SizedBox(width: 6),
            Expanded(child: Text(_image != null ? 'أُرفقت صورة' : 'الصورة السابقة محفوظة مع السؤال')),
            TextButton(
              onPressed: () => _set(() {
                _image = null;
                _keepsImage = false;
              }),
              child: const Text('إزالة الصورة'),
            ),
          ],
        ),
      ];
    }
    return [
      Wrap(
        spacing: 8,
        children: [
          TextButton.icon(
            onPressed: () => _pick(ImageSource.gallery),
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text('إرفاق صورة أو رسم'),
          ),
          TextButton.icon(
            onPressed: () => _pick(ImageSource.camera),
            icon: const Icon(Icons.photo_camera_outlined),
            label: const Text('تصوير'),
          ),
        ],
      ),
    ];
  }

  List<Widget> _choices(ThemeData theme) => [
    Text('الخيارات', style: theme.textTheme.titleSmall),
    Text('اضغط على الدائرة بجانب الإجابة الصحيحة.', style: theme.textTheme.bodySmall),
    const SizedBox(height: 8),
    for (var i = 0; i < _options.length; i++)
      Padding(
        key: ObjectKey(_options[i]),
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            IconButton(
              tooltip: 'الإجابة الصحيحة: الخيار ${i + 1}',
              isSelected: _answer == i,
              icon: const Icon(Icons.radio_button_unchecked),
              selectedIcon: const Icon(Icons.check_circle, color: Colors.green),
              onPressed: () => _set(() => _answer = i),
            ),
            Expanded(child: _field(_options[i], 'الخيار ${i + 1}', maxLength: 500)),
            if (_options.length > 2)
              IconButton(
                tooltip: 'حذف الخيار ${i + 1}',
                icon: const Icon(Icons.close),
                onPressed: () => _removeOption(i),
              ),
          ],
        ),
      ),
    if (_options.length < 6)
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: () => _set(() => _options.add(_controller(''))),
          icon: const Icon(Icons.add),
          label: const Text('إضافة خيار'),
        ),
      ),
  ];

  void _removeOption(int i) {
    final removed = _options[i];
    _set(() {
      _options.removeAt(i);
      if (_answer case final a?) {
        _answer = a == i
            ? null
            : a > i
            ? a - 1
            : a;
      }
    });
    // Its field is still on screen until the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  Widget _preview(ThemeData theme) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('هكذا سيظهر للطلاب', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          QuestionBody(_question),
          if (_image != null) ...[const SizedBox(height: 12), Image.memory(_image!, semanticLabel: 'صورة السؤال')],
          const SizedBox(height: 12),
          SolutionView(_question),
        ],
      ),
    ),
  );
}

/// How to type formulas so that they are drawn as in the textbook.
class _MathHelp extends StatelessWidget {
  const _MathHelp();

  static const _examples = [
    r'$\frac{١}{٢}$',
    r'$س^٢$',
    r'$س_١$',
    r'$\sqrt{س}$',
    r'$\int_{١}^{٥} ق(س) دس$',
    r'$\lim_{س → ٢} ق(س)$',
    r'$\mat{١ & ٢ \\ ٣ & ٤}$',
  ];

  @override
  Widget build(BuildContext context) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    title: const Text('كيف أكتب الكسور والجذور والتكامل؟'),
    children: [
      const Text(r'اكتب الصيغة بين علامتي $ كما في الأمثلة، أو أرفق صورة للسؤال بدلاً من ذلك.'),
      const SizedBox(height: 8),
      for (final e in _examples)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Expanded(
                child: SelectableText(e, textDirection: TextDirection.ltr, textAlign: TextAlign.left),
              ),
              const SizedBox(width: 24),
              Expanded(child: MathText(e)),
            ],
          ),
        ),
      const SizedBox(height: 8),
    ],
  );
}
