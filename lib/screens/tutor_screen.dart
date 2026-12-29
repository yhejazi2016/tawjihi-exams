import 'package:material_ui/material_ui.dart';

import '../custom_exam.dart';
import '../math_text.dart';
import '../models.dart';
import '../tutor_service.dart';
import '../ui.dart';
import 'ai_report_sheet.dart';
import 'custom_exam_screen.dart';

/// Chat with the AI tutor, optionally about one subject or one exam question.
class TutorScreen extends StatefulWidget {
  final Subject? subject;
  final TutorQuestion? question;

  /// Offered when a ready-made question needs a subject and none was chosen.
  final List<Subject> subjects;

  /// Sent as the student's first message, e.g. from a concept map.
  final String? initialMessage;
  const TutorScreen({super.key, this.subject, this.question, this.subjects = const [], this.initialMessage});

  @override
  State<TutorScreen> createState() => _TutorScreenState();
}

class _TutorScreenState extends State<TutorScreen> {
  late Subject? _subject = widget.subject;
  final _messages = <ChatMessage>[];
  final _input = TextEditingController();
  final _scroll = ScrollController();
  bool _waiting = false;
  String? _error;

  /// Set when the student's message asked for an exam: the app builds it
  /// from its own questions, so the message is not sent to the tutor.
  ExamRequest? _examRequest;

  @override
  void initState() {
    super.initState();
    final q = widget.question;
    if (q != null) {
      _send(q.chosen == null || q.chosen == q.question.answer
          ? 'اشرح لي حل هذا السؤال'
          : 'لماذا إجابتي خاطئة؟ اشرح لي الحل الصحيح');
    } else if (widget.initialMessage case final text?) {
      _send(text);
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// What the student wrote, or picked from the suggestions.
  void _submit(String text) {
    final request = widget.question == null ? ExamRequest.parse(text) : null;
    if (request == null || _waiting || _subjectsWithExams.isEmpty) {
      _send(text);
      return;
    }
    _input.clear();
    setState(() => _examRequest = request);
    _scrollToEnd();
  }

  List<Subject> get _subjectsWithExams => [
        for (final s in _subject == null ? widget.subjects : [_subject!])
          if (s.exams.isNotEmpty) s,
      ];

  void _buildExam(ExamRequest request) => buildCustomExam(
        context,
        subject: _subject ?? request.subjectAmong(_subjectsWithExams),
        subjects: _subjectsWithExams,
        request: request,
      );

  Future<void> _send(String text) async {
    text = text.trim();
    if (text.isEmpty || _waiting) return;
    _input.clear();
    setState(() {
      _examRequest = null;
      _messages.add(ChatMessage(true, text));
      _waiting = true;
      _error = null;
    });
    _scrollToEnd();
    await _ask();
  }

  /// Sends a ready-made question about a subject, asking first which one is meant.
  Future<void> _sendAboutSubject(String text) async {
    if (_subject == null && widget.subjects.isNotEmpty) {
      final picked = await pickSubject(context, 'عن أي مادة تسأل؟', widget.subjects);
      if (picked == null || !mounted) return;
      setState(() => _subject = picked);
    }
    await _send(text);
  }

  Future<void> _ask() async {
    try {
      final reply = await TutorService.ask(
        messages: _messages,
        subject: _subject,
        question: widget.question,
      );
      if (!mounted) return;
      setState(() => _messages.add(ChatMessage(false, reply.text, reply.sources)));
    } on TutorError catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _waiting = false);
      _scrollToEnd();
    }
  }

  void _retry() {
    setState(() {
      _error = null;
      _waiting = true;
    });
    _ask();
  }

  void _scrollToEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(_scroll.position.maxScrollExtent,
              duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
        }
      });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subject = _subject;
    // The true ones mean nothing to the tutor until it knows the subject.
    const suggestions = {
      'لخّص لي أهم أفكار الوحدة الأولى': true,
      'ما الفرق بين مفهومين يختلطان عليّ؟': false,
      'أعطني سؤالاً تدريبياً وصحّح إجابتي': true,
      'كوّن لي اختباراً من 20 سؤالاً': false,
      'كيف أنظّم دراستي لهذه المادة؟': true,
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(subject == null ? 'المعلم الذكي' : 'المعلم الذكي · ${subject.name}'),
      ),
      body: Column(children: [
        Expanded(
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.all(16),
            children: [
              if (widget.question case final q?) _QuestionCard(q),
              if (_messages.isEmpty && _examRequest == null && widget.question == null) ...[
                const SizedBox(height: 24),
                Icon(Icons.school_outlined, size: 56, color: theme.colorScheme.primary),
                const SizedBox(height: 12),
                Text(
                  'اسألني عن أي درس في المنهاج الفلسطيني، وسأشرحه لك خطوة بخطوة اعتماداً على الكتب المدرسية.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final MapEntry(key: s, value: needsSubject) in suggestions.entries)
                      ActionChip(label: Text(s), onPressed: () => needsSubject ? _sendAboutSubject(s) : _submit(s)),
                  ],
                ),
              ],
              for (final (i, m) in _messages.indexed) _Bubble(m, askedBefore: i == 0 ? '' : _messages[i - 1].text),
              if (_examRequest case final request?)
                _ExamOffer(
                  text: request.text,
                  onBuild: () => _buildExam(request),
                  onAskTutor: () => _send(request.text),
                ),
              if (_waiting) const _Typing(),
              if (_error != null)
                Card(
                  color: theme.colorScheme.errorContainer,
                  child: ListTile(
                    leading: const Icon(Icons.error_outline),
                    title: Text(_error!),
                    trailing: TextButton(onPressed: _retry, child: const Text('إعادة')),
                  ),
                ),
            ],
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            'ردود بالذكاء الاصطناعي وقد تخطئ. لا تكتب معلومات شخصية.',
            style: theme.textTheme.bodySmall,
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  minLines: 1,
                  maxLines: 5,
                  maxLength: 2000,
                  textInputAction: TextInputAction.send,
                  onSubmitted: _submit,
                  decoration: const InputDecoration(
                    hintText: 'اكتب سؤالك…',
                    counterText: '',
                    border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(24))),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _waiting || _error != null ? null : () => _submit(_input.text),
                icon: const Icon(Icons.send),
                tooltip: 'إرسال',
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final TutorQuestion q;
  const _QuestionCard(this.q);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const letters = ['أ', 'ب', 'ج', 'د', 'هـ', 'و'];
    return Card(
      color: theme.colorScheme.surfaceContainerHighest,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(q.exam, style: theme.textTheme.labelMedium),
          const SizedBox(height: 4),
          MathText(q.question.text, style: theme.textTheme.bodyLarge?.copyWith(height: 1.5)),
          if (q.question.image != null) ...[
            const SizedBox(height: 8),
            Center(child: QuestionImage(q.question.image!)),
          ],
          const SizedBox(height: 6),
          for (var i = 0; i < q.question.options.length && i < letters.length; i++)
            MathText(
              '${letters[i]}) ${q.question.options[i]}',
              style: TextStyle(
                color: i == q.question.answer ? Colors.green.shade800 : i == q.chosen ? Colors.red.shade700 : null,
                fontWeight: i == q.question.answer ? FontWeight.bold : null,
              ),
            ),
        ]),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final ChatMessage m;

  /// The student's message this one answers.
  final String askedBefore;
  const _Bubble(this.m, {this.askedBefore = ''});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // In RTL, start is the right side: the student's messages sit there.
    return Align(
      alignment: m.fromStudent ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .85),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: m.fromStudent ? scheme.primary : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SelectableText(
            // The tutor writes powers in Arabic formulas as س^٢.
            bidiProse(m.text.replaceAll('**', '')).replaceAllMapped(
              RegExp(r'\^([٢٣])(?![٠-٩٫])'),
              (p) => p[1] == '٢' ? '²' : '³',
            ),
            style: TextStyle(color: m.fromStudent ? scheme.onPrimary : null, height: 1.6),
          ),
          if (m.sources.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(children: [
              Icon(Icons.menu_book, size: 14, color: scheme.primary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(m.sources.join(' · '),
                    style: TextStyle(fontSize: 12, color: scheme.primary)),
              ),
            ]),
          ],
          if (!m.fromStudent)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: scheme.onSurfaceVariant,
                  textStyle: const TextStyle(fontSize: 12),
                ),
                onPressed: () => reportAiReply(context, reply: m.text, question: askedBefore),
                icon: const Icon(Icons.flag_outlined, size: 16),
                label: const Text('أبلغ عن الرد'),
              ),
            ),
        ]),
      ),
    );
  }
}

/// Answers a request for an exam without the tutor.
class _ExamOffer extends StatelessWidget {
  final String text;
  final VoidCallback onBuild, onAskTutor;
  const _ExamOffer({required this.text, required this.onBuild, required this.onAskTutor});

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _Bubble(ChatMessage(true, text)),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Text(
                'أكوّن لك اختباراً بمؤقّت وعلامة من أسئلة النماذج الموجودة في التطبيق.',
                style: TextStyle(height: 1.6),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(onPressed: onBuild, icon: const Icon(Icons.tune), label: const Text('كوّن الاختبار')),
              TextButton(onPressed: onAskTutor, child: const Text('أقصد شيئاً آخر، اسأل المعلم')),
            ]),
          ),
        ),
      ]);
}

class _Typing extends StatelessWidget {
  const _Typing();
  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: 8),
            Text('المعلم يفكّر…', style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      );
}
