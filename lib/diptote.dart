import 'dart:math';

/// The case of the noun: where the sentence puts it.
enum Case {
  raf('رفع', 'مرفوع', 'رفعه'),
  nasb('نصب', 'منصوب', 'نصبه'),
  jarr('جر', 'مجرور', 'جره');

  final String label, state, of;
  const Case(this.label, this.state, this.of);
}

/// Bare, with «ال», or followed by a noun it is annexed to.
enum NounForm {
  bare('بلا أل ولا إضافة'),
  al('معرّفة بأل'),
  idafa('مضافة');

  final String label;
  const NounForm(this.label);
}

enum Mark {
  damma('\u064F', 'الضمة'),
  dammatan('\u064C', 'تنوين الضم'),
  fatha('\u064E', 'الفتحة'),
  fathatan('\u064B', 'تنوين الفتح'),
  kasra('\u0650', 'الكسرة'),
  kasratan('\u064D', 'تنوين الكسر');

  final String sign, label;
  const Mark(this.sign, this.label);
}

/// Why a noun takes no tanween, in the words of the two lessons of the book
/// (اللغة العربية 1, الممنوع من الصرف 1 و2).
enum Reason {
  foreign('علم أعجمي', 2, 'علم', 'العجمة'),
  feminine('علم مؤنث', 2, 'علم', 'التأنيث'),
  fual('علم على وزن فُعَل', 2, 'علم', 'وزن فُعَل'),
  verb('علم على وزن الفعل', 2, 'علم', 'وزن الفعل'),
  an('علم مختوم بألف ونون زائدتين', 2, 'علم', 'زيادة الألف والنون'),
  compound('علم مركّب تركيباً مزجياً', 2, 'علم', 'التركيب المزجي'),
  afal('صفة على وزن أَفعَل', 2, 'صفة', 'وزن أَفعَل'),
  falan('صفة على وزن فَعلان', 2, 'صفة', 'وزن فَعلان'),
  fualAdjective('صفة على وزن فُعَل', 2, 'صفة', 'وزن فُعَل'),
  hamza('مختوم بألف وهمزة زائدتين', 1, '', ''),
  maqsura('مختوم بألف التأنيث المقصورة', 1, '', ''),
  plural('صيغة منتهى الجموع', 1, '', '');

  final String label;

  /// Whether one cause is enough, or it takes two (a name or an adjective, and
  /// something more).
  final int causes;
  final String kind, second;
  const Reason(this.label, this.causes, this.kind, this.second);

  String get counted => switch (kind) {
    'علم' => 'اجتمع فيها سببان: العلمية و$second.',
    'صفة' => 'اجتمع فيها سببان: الوصفية و$second.',
    _ => 'وهذا سبب يكفي وحده.',
  };
}

/// The sentences a noun fits in: what comes before it for each case, and the
/// noun's place in the grammar. Sentences are vowelled by hand.
class Frame {
  final List<String> before, roles;

  /// Before the noun with «ال», when that changes the words around it (an
  /// adjective follows its noun). Null keeps [before].
  final List<String>? beforeAl;

  /// The rest of the sentence, for each case.
  final List<String> after;
  const Frame(this.before, this.roles, {this.beforeAl, this.after = const ['', '', '']});
}

const _verbRoles = ['فاعل', 'مفعول به', 'اسم مجرور'];
const _passiveRoles = ['نائب فاعل', 'مفعول به', 'اسم مجرور'];
const _adjectiveRoles = ['نعت', 'نعت', 'نعت'];

const _man = Frame(['جاءَ ', 'رأيتُ ', 'سلّمتُ على '], _verbRoles);
const _woman = Frame(['جاءتْ ', 'رأيتُ ', 'سلّمتُ على '], _verbRoles);
const _place = Frame(['تزدهرُ ', 'زرتُ ', 'سافرتُ إلى '], _verbRoles);
const _month = Frame(
  ['أقبلَ ', 'انتظرتُ ', 'في شهرِ '],
  ['فاعل', 'مفعول به', 'مضاف إليه'],
  after: ['', '', ' تصفو القلوبُ'],
);
const _tribe = Frame(
  ['انتصرتْ ', 'مدحَ الشاعرُ ', 'انتسبَ الشاعرُ إلى '],
  _verbRoles,
);

const _cloth = Frame(
  ['هذا قماشٌ ', 'اشتريتُ قماشاً ', 'زُيِّنتِ القاعةُ بقماشٍ '],
  _adjectiveRoles,
  beforeAl: ['أعجبني القماشُ ', 'اشتريتُ القماشَ ', 'زُيِّنتِ القاعةُ بالقماشِ '],
);
const _fellow = Frame(
  ['هذا رجلٌ ', 'رأيتُ رجلاً ', 'مررتُ برجلٍ '],
  _adjectiveRoles,
  beforeAl: ['جاءَ الرجلُ ', 'رأيتُ الرجلَ ', 'مررتُ بالرجلِ '],
);
const _house = Frame(
  ['هذا بيتٌ ', 'اشتريتُ بيتاً ', 'انتقلتُ إلى بيتٍ '],
  _adjectiveRoles,
  beforeAl: ['أعجبني البيتُ ', 'اشتريتُ البيتَ ', 'انتقلتُ إلى البيتِ '],
);
const _days = Frame(
  ['مضتْ أيّامٌ ', 'قضيتُ أيّاماً ', 'سأعودُ في أيّامٍ '],
  _adjectiveRoles,
  beforeAl: ['مضتِ الأيّامُ ', 'قضيتُ الأيّامَ ', 'سأعودُ في الأيّامِ '],
);
const _car = Frame(
  ['هذهِ سيّارةٌ ', 'اشتريتُ سيّارةً ', 'سافرتُ في سيّارةٍ '],
  _adjectiveRoles,
  beforeAl: ['وصلتِ السيّارةُ ', 'اشتريتُ السيّارةَ ', 'سافرتُ في السيّارةِ '],
);
const _girl = Frame(
  ['هذهِ فتاةٌ ', 'كرّمتِ المدرسةُ فتاةً ', 'سمعتُ عن فتاةٍ '],
  _adjectiveRoles,
  beforeAl: ['جاءتِ الفتاةُ ', 'كرّمتِ المدرسةُ الفتاةَ ', 'سمعتُ عن الفتاةِ '],
);
const _rank = Frame(
  ['للقدسِ مكانةٌ ', 'نالتِ القدسُ مكانةً ', 'تحظى القدسُ بمكانةٍ '],
  _adjectiveRoles,
  beforeAl: ['للقدسِ المكانةُ ', 'نالتِ القدسُ المكانةَ ', 'تحظى القدسُ بالمكانةِ '],
);

const _buildings = Frame(['تُبنى ', 'زرتُ ', 'مشيتُ إلى '], _passiveRoles);
const _belongings = Frame(['تضيعُ ', 'وجدتُ ', 'بحثتُ عن '], _verbRoles);
const _people = Frame(['يجتمعُ ', 'كرّمتِ المدينةُ ', 'استمعتُ إلى '], _verbRoles);
const _patients = Frame(['يصلُ ', 'استقبلَ المستشفى ', 'اطمأننتُ على '], _verbRoles);
const _subjects = Frame(['تُذكَرُ ', 'درسنا ', 'تحدّثنا عن '], _passiveRoles);
const _heroes = Frame(['يُكرَّمُ ', 'ودّعتِ القريةُ ', 'تحدّثنا عن '], _passiveRoles);
const _sights = Frame(['تظهرُ ', 'رأيتُ ', 'ابتعدتُ عن '], _verbRoles);

/// The word lists on screen.
enum Group {
  names('أعلام'),
  adjectives('صفات'),
  plurals('جموع');

  final String label;
  const Group(this.label);
}

class Noun {
  /// Vowelled except for its last letter, which carries the case.
  final String text;
  final Group group;
  final Frame frame;

  /// Null for a noun that takes tanween.
  final Reason? reason;

  /// Reasons that could be argued for as well, so never offered as wrong ones.
  final Set<Reason> also;

  /// What shows the reason in this word.
  final String why;

  /// The plain spelling of a word of the other kind for the same sentence.
  final String pair;

  /// What it is annexed to; empty when it is not used that way.
  final String owner;

  /// From an exam question only: not in the lists on screen nor in new questions.
  final bool extra;
  const Noun(
    this.text,
    this.group,
    this.frame,
    this.reason,
    this.why,
    this.pair, {
    this.owner = '',
    this.also = const {},
    this.extra = false,
  });

  bool get diptote => reason != null;

  /// A final ى shows no vowel: the signs are only supposed.
  bool get hidden => text.endsWith('ى');
  String get plain => text.replaceAll(RegExp('[\u064B-\u0652]'), '');

  List<NounForm> get forms => [
    NounForm.bare,
    if (frame.beforeAl != null || owner.isNotEmpty) NounForm.al,
    if (owner.isNotEmpty) NounForm.idafa,
  ];

  String ending(Mark m) {
    if (hidden) return text;
    // Tanween of fatha is written on an added alif, except after ة and اء.
    final alif = m == Mark.fathatan && !text.endsWith('ة') && !text.endsWith('اء');
    return '$text${alif ? 'ا' : ''}${m.sign}';
  }
}

const nouns = [
  // Names.
  Noun('يوسُف', Group.names, _man, Reason.foreign, 'اسم غير عربي الأصل، مثل إبراهيم ويعقوب.', 'محمود', also: {Reason.verb}),
  Noun('إبراهيم', Group.names, _man, Reason.foreign, 'اسم غير عربي الأصل، مثل يوسف ويعقوب.', 'محمود'),
  Noun('فاطِمة', Group.names, _woman, Reason.feminine, 'اسم فتاة وفيه تاء التأنيث، فتأنيثه لفظي ومعنوي.', 'خالد'),
  Noun('زينَب', Group.names, _woman, Reason.feminine, 'اسم فتاة بلا علامة تأنيث، فتأنيثه معنوي.', 'خالد'),
  Noun('حمزة', Group.names, _man, Reason.feminine, 'اسم رجل وفيه تاء التأنيث، فتأنيثه لفظي.', 'خالد'),
  Noun('عُمَر', Group.names, _man, Reason.fual, 'على وزن فُعَل، مثل مُضَر وهُبَل.', 'خالد'),
  Noun('أحمَد', Group.names, _man, Reason.verb, 'على وزن الفعل، مثل أكرم ويزيد.', 'محمود'),
  Noun('عُثمان', Group.names, _man, Reason.an, 'في آخره ألف ونون زائدتان، مثل سلمان وعمران.', 'خالد'),
  Noun('حضرموت', Group.names, _place, Reason.compound, 'كلمتان صارتا كلمة واحدة، مثل بعلبك.', 'بدر', also: {Reason.feminine, Reason.foreign}),
  Noun('محمود', Group.names, _man, null, 'علم عربي مذكر، وليس فيه سبب من أسباب المنع.', 'يوسف'),
  Noun('خالِد', Group.names, _man, null, 'علم عربي مذكر، وليس فيه سبب من أسباب المنع.', 'عمر'),

  // Adjectives.
  Noun('أبيَض', Group.adjectives, _cloth, Reason.afal, 'صفة على وزن أَفعَل، مثل أزرق وأصغر.', 'جميل'),
  Noun('عطشان', Group.adjectives, _fellow, Reason.falan, 'صفة على وزن فَعلان، ومؤنثها عطشى على وزن فَعلى.', 'كريم'),
  Noun('أُخَر', Group.adjectives, _days, Reason.fualAdjective, 'صفة على وزن فُعَل، وهي جمع أُخرى.', 'قليلة'),
  Noun('زرقاء', Group.adjectives, _car, Reason.hamza, 'ألفها وهمزتها زائدتان للتأنيث، مثل صحراء.', 'جديدة'),
  Noun('عُظمى', Group.adjectives, _rank, Reason.maqsura, 'آخرها ألف التأنيث المقصورة، مثل صغرى.', 'رفيعة'),
  Noun('جميل', Group.adjectives, _cloth, null, 'صفة ليست على وزن أَفعَل ولا فَعلان ولا فُعَل.', 'أبيض'),
  Noun('كريم', Group.adjectives, _fellow, null, 'صفة ليست على وزن أَفعَل ولا فَعلان ولا فُعَل.', 'عطشان'),
  Noun('جديدة', Group.adjectives, _car, null, 'فيها تاء التأنيث لكنها صفة وليست علماً، فلا تُمنع.', 'زرقاء'),

  // Plurals.
  Noun('مساجِد', Group.plurals, _buildings, Reason.plural, 'بعد ألف الجمع حرفان متحركان.', 'بيوت', owner: 'المدينةِ'),
  Noun('مفاتيح', Group.plurals, _belongings, Reason.plural, 'بعد ألف الجمع ثلاثة أحرف أوسطها ياء ساكنة.', 'أقلام', owner: 'البيتِ'),
  Noun('عُلَماء', Group.plurals, _people, Reason.hamza, 'ألفها وهمزتها زائدتان للجمع، فالمفرد عالم.', 'أعضاء', owner: 'الأمّةِ'),
  Noun('جرحى', Group.plurals, _patients, Reason.maqsura, 'آخرها ألف التأنيث المقصورة.', 'أطفال', owner: 'الحربِ'),
  Noun('بيوت', Group.plurals, _buildings, null, 'جمع تكسير، لكنه ليس على صيغة منتهى الجموع.', 'مساجد', owner: 'المدينةِ'),
  Noun('أقلام', Group.plurals, _belongings, null, 'بعد ألف الجمع حرف واحد، فليست صيغة منتهى الجموع.', 'مفاتيح', owner: 'الطالبِ'),
  Noun('أعضاء', Group.plurals, _people, null, 'همزتها ليست زائدة، بل أصلها واو: عضو.', 'علماء', owner: 'اللجنةِ'),
  Noun('أساتِذة', Group.plurals, _people, null, 'بعد ألف الجمع ثلاثة أحرف، لكن أوسطها متحرك وليس ياء ساكنة.', 'علماء', owner: 'الجامعةِ'),

  // Only as pairs of the above.
  Noun('بدر', Group.names, _place, null, 'علم عربي على ثلاثة أحرف، ونُوِّن في القرآن الكريم: ببدرٍ.', 'حضرموت', extra: true),
  Noun('قليلة', Group.adjectives, _days, null, 'فيها تاء التأنيث لكنها صفة وليست علماً، فلا تُمنع.', 'أخر', extra: true),
  Noun('رفيعة', Group.adjectives, _rank, null, 'فيها تاء التأنيث لكنها صفة وليست علماً، فلا تُمنع.', 'عظمى', extra: true),
  Noun('كريمة', Group.adjectives, _girl, null, 'فيها تاء التأنيث لكنها صفة وليست علماً، فلا تُمنع.', 'شماء', extra: true),
  Noun('جديد', Group.adjectives, _house, null, 'صفة ليست على وزن أَفعَل ولا فَعلان ولا فُعَل.', 'أكبر', extra: true),
  Noun('أطفال', Group.plurals, _patients, null, 'بعد ألف الجمع حرف واحد، فليست صيغة منتهى الجموع.', 'جرحى', owner: 'القريةِ', extra: true),
  Noun('أفكار', Group.plurals, _subjects, null, 'بعد ألف الجمع حرف واحد، فليست صيغة منتهى الجموع.', 'قوانين', owner: 'الكاتبِ', extra: true),
  Noun('أبطال', Group.plurals, _heroes, null, 'بعد ألف الجمع حرف واحد، فليست صيغة منتهى الجموع.', 'شهداء', owner: 'الوطنِ', extra: true),
  Noun('أشجار', Group.plurals, _sights, null, 'بعد ألف الجمع حرف واحد، فليست صيغة منتهى الجموع.', 'منابر', owner: 'الحقلِ', extra: true),
  Noun('قُرَيش', Group.names, _tribe, null, 'علم عربي ليس على وزن الفعل ولا على وزن فُعَل، ونُوِّن في القرآن الكريم: لإيلافِ قريشٍ.', 'تغلب', extra: true),
  Noun('شوّال', Group.names, _month, null, 'علم عربي ليس فيه سبب من أسباب المنع.', 'رمضان', extra: true),

  // Words of exam questions.
  Noun('يعقوب', Group.names, _man, Reason.foreign, 'اسم غير عربي الأصل، مثل يوسف وإبراهيم.', 'محمود', extra: true),
  Noun('يشكُر', Group.names, _man, Reason.verb, 'على وزن الفعل المضارع.', 'محمود', extra: true),
  Noun('صفوان', Group.names, _man, Reason.an, 'في آخره ألف ونون زائدتان، مثل عثمان وسلمان.', 'خالد', extra: true),
  Noun('سلمى', Group.names, _woman, Reason.feminine, 'اسم فتاة، وآخره ألف التأنيث المقصورة.', 'خالد', also: {Reason.maqsura}, extra: true),
  Noun('آمِنة', Group.names, _woman, Reason.feminine, 'اسم فتاة وفيه تاء التأنيث، فتأنيثه لفظي ومعنوي.', 'خالد', extra: true),
  Noun('مكّة', Group.names, _place, Reason.feminine, 'اسم مدينة وفيه تاء التأنيث.', 'بدر', extra: true),
  Noun('رمضان', Group.names, _month, Reason.an, 'في آخره ألف ونون زائدتان.', 'شوال', extra: true),
  Noun('تغلِب', Group.names, _tribe, Reason.verb, 'على وزن الفعل المضارع.', 'قريش', also: {Reason.feminine}, extra: true),
  Noun('أسوَد', Group.adjectives, _cloth, Reason.afal, 'صفة على وزن أَفعَل، مثل أبيض وأزرق.', 'جميل', extra: true),
  Noun('أكبَر', Group.adjectives, _house, Reason.afal, 'صفة على وزن أَفعَل، مثل أصغر وأعظم.', 'جديد', extra: true),
  Noun('حيران', Group.adjectives, _fellow, Reason.falan, 'صفة على وزن فَعلان، ومؤنثها حيرى على وزن فَعلى.', 'كريم', extra: true),
  Noun('شمّاء', Group.adjectives, _girl, Reason.hamza, 'ألفها وهمزتها زائدتان للتأنيث، مثل زرقاء.', 'كريمة', extra: true),
  Noun('أُدَباء', Group.plurals, _people, Reason.hamza, 'ألفها وهمزتها زائدتان للجمع، فالمفرد أديب.', 'أعضاء', owner: 'العربِ', extra: true),
  Noun('خُبَراء', Group.plurals, _people, Reason.hamza, 'ألفها وهمزتها زائدتان للجمع، فالمفرد خبير.', 'أعضاء', owner: 'التعليمِ', extra: true),
  Noun('شُهَداء', Group.plurals, _heroes, Reason.hamza, 'ألفها وهمزتها زائدتان للجمع، فالمفرد شهيد.', 'أبطال', owner: 'الوطنِ', extra: true),
  Noun('جُلَساء', Group.plurals, _people, Reason.hamza, 'ألفها وهمزتها زائدتان للجمع، فالمفرد جليس.', 'أعضاء', owner: 'الأميرِ', extra: true),
  Noun('بطحاء', Group.plurals, _sights, Reason.hamza, 'اسم مفرد، ألفه وهمزته زائدتان للتأنيث، مثل صحراء.', 'أشجار', owner: 'مكّةَ', extra: true),
  Noun('معارِف', Group.plurals, _subjects, Reason.plural, 'بعد ألف الجمع حرفان متحركان.', 'أفكار', owner: 'الطالبِ', extra: true),
  Noun('مصالِح', Group.plurals, _subjects, Reason.plural, 'بعد ألف الجمع حرفان متحركان.', 'أفكار', owner: 'الناسِ', extra: true),
  Noun('مناقِب', Group.plurals, _subjects, Reason.plural, 'بعد ألف الجمع حرفان متحركان.', 'أفكار', owner: 'الصالحينَ', extra: true),
  Noun('قوانين', Group.plurals, _subjects, Reason.plural, 'بعد ألف الجمع ثلاثة أحرف أوسطها ياء ساكنة.', 'أفكار', owner: 'البلادِ', extra: true),
  Noun('أساليب', Group.plurals, _subjects, Reason.plural, 'بعد ألف الجمع ثلاثة أحرف أوسطها ياء ساكنة.', 'أفكار', owner: 'الكتابةِ', extra: true),
  Noun('مشاريع', Group.plurals, _subjects, Reason.plural, 'بعد ألف الجمع ثلاثة أحرف أوسطها ياء ساكنة.', 'أفكار', owner: 'المدينةِ', extra: true),
  Noun('رسائِل', Group.plurals, _belongings, Reason.plural, 'بعد ألف الجمع حرفان متحركان.', 'أقلام', owner: 'الأصدقاءِ', extra: true),
  Noun('منابِر', Group.plurals, _sights, Reason.plural, 'بعد ألف الجمع حرفان متحركان.', 'أشجار', owner: 'المدينةِ', extra: true),
  Noun('مدائِن', Group.plurals, _sights, Reason.plural, 'بعد ألف الجمع حرفان متحركان.', 'أشجار', owner: 'الأندلسِ', extra: true),
  Noun('قناديل', Group.plurals, _sights, Reason.plural, 'بعد ألف الجمع ثلاثة أحرف أوسطها ياء ساكنة.', 'أشجار', owner: 'البيتِ', extra: true),
  Noun('أخاديد', Group.plurals, _sights, Reason.plural, 'بعد ألف الجمع ثلاثة أحرف أوسطها ياء ساكنة.', 'أشجار', owner: 'الأرضِ', extra: true),
  Noun('متاريس', Group.plurals, _sights, Reason.plural, 'بعد ألف الجمع ثلاثة أحرف أوسطها ياء ساكنة.', 'أشجار', owner: 'القريةِ', extra: true),
  Noun('يواقيت', Group.plurals, _sights, Reason.plural, 'بعد ألف الجمع ثلاثة أحرف أوسطها ياء ساكنة.', 'أشجار', owner: 'السُّبحةِ', extra: true),
];

Noun nounOf(String plain) => nouns.firstWhere((n) => n.plain == plain);

const notDiptote = 'ليس فيه سبب للمنع';

/// A noun in a sentence.
class Phrase {
  final Noun noun;
  final Case place;
  final NounForm form;
  Phrase(this.noun, this.place, [NounForm form = NounForm.bare]) : form = noun.forms.contains(form) ? form : NounForm.bare;

  /// The `lab` field of a question.
  factory Phrase.fromJson(Map<String, dynamic> j) {
    final p = Phrase(nounOf(j['word'] as String), Case.values.byName(j['case'] as String), NounForm.values.byName(j['form'] as String? ?? 'bare'));
    if (j['form'] != null && p.form.name != j['form']) throw const FormatException('the word has no such form');
    return p;
  }

  Phrase copy({Noun? noun, Case? place, NounForm? form}) => Phrase(noun ?? this.noun, place ?? this.place, form ?? this.form);
  Phrase get paired => copy(noun: nounOf(noun.pair));

  bool same(Phrase o) => noun == o.noun && place == o.place && form == o.form;

  /// Takes a fatha where others take a kasra, and no tanween.
  bool get restricted => noun.diptote && form == NounForm.bare;

  Mark get mark {
    if (form != NounForm.bare) return const [Mark.damma, Mark.fatha, Mark.kasra][place.index];
    if (noun.diptote) return const [Mark.damma, Mark.fatha, Mark.fatha][place.index];
    return const [Mark.dammatan, Mark.fathatan, Mark.kasratan][place.index];
  }

  /// What a student may take the sign to be in this case.
  List<Mark> get choices => switch (place) {
    Case.raf => const [Mark.damma, Mark.dammatan],
    Case.nasb => const [Mark.fatha, Mark.fathatan],
    Case.jarr => const [Mark.kasra, Mark.kasratan, Mark.fatha],
  };

  String get markLabel => '${mark.label}${noun.hidden ? ' المقدّرة على الألف' : ''}';

  String get before => (form == NounForm.al ? noun.frame.beforeAl : null)?[place.index] ?? noun.frame.before[place.index];
  String get after => '${form == NounForm.idafa ? ' ${noun.owner}' : ''}${noun.frame.after[place.index]}';
  String word([Mark? m]) => '${form == NounForm.al ? 'ال' : ''}${noun.ending(m ?? mark)}';
  String get bareWord => '${form == NounForm.al ? 'ال' : ''}${noun.text}';
  String sentence([Mark? m]) => '$before${word(m)}$after';

  /// The reason for the sign, short enough for a choice.
  String get reason => !noun.diptote
      ? notDiptote
      : switch (form) {
          NounForm.bare => noun.reason!.label,
          NounForm.al => 'صُرفت لأنها معرّفة بأل',
          NounForm.idafa => 'صُرفت لأنها مضافة',
        };

  /// Four reasons to choose from, always in the same order.
  List<String> get reasons {
    final wrong = [
      for (final r in Reason.values)
        if (r != noun.reason && !noun.also.contains(r)) r,
    ];
    // Reasons of the same kind of word are the ones a student may mix up.
    final own = switch (noun.group) {
      Group.names => ['علم'],
      Group.adjectives => ['صفة', ''],
      Group.plurals => ['', 'صفة'],
    };
    wrong.sort((a, b) {
      int rank(Reason r) => own.contains(r.kind) ? own.indexOf(r.kind) : 9;
      final d = rank(a).compareTo(rank(b));
      return d != 0 ? d : ((a.index + noun.text.length) % 5).compareTo((b.index + noun.text.length) % 5);
    });
    final labels = {reason, notDiptote, if (noun.diptote) noun.reason!.label, for (final r in wrong) r.label}.take(4).toList();
    return labels..sort();
  }

  /// The full parsing, as an exam answer writes it.
  String get parsing {
    final role = noun.frame.roles[place.index];
    final sign = noun.hidden ? '${mark.label} المقدّرة على الألف منع من ظهورها التعذّر' : mark.label;
    final start = '$role${role.endsWith(place.state) ? '' : ' ${place.state}'} وعلامة ${place.of} $sign';
    if (!noun.diptote) return '$start${form == NounForm.idafa ? '، وهو مضاف' : ''}.';
    final why = noun.reason!.label;
    return switch (form) {
      NounForm.bare when place == Case.jarr => '$start عوضاً عن الكسرة، لأنه ممنوع من الصرف: $why.',
      NounForm.bare => '$start، ولم يُنوَّن لأنه ممنوع من الصرف: $why.',
      NounForm.al => '$start، وقد صُرف لأنه معرّف بأل.',
      NounForm.idafa => '$start، وقد صُرف لأنه مضاف.',
    };
  }
}

/// A new question on the same idea, of the kinds the exams ask.
class DiptoteChallenge {
  /// What to open in the experiment afterwards.
  final Phrase setup;
  final String text, explanation;
  final List<String> options;
  final int answer;
  const DiptoteChallenge._(this.setup, this.text, this.options, this.answer, this.explanation);

  /// [turn] goes round the kinds of question, so no two in a row are alike.
  factory DiptoteChallenge.make(int turn, Random r) =>
      [_vowel, _which, _reason, _correct, _causes, _released][turn % 6](r);

  static final _listed = [for (final n in nouns) if (!n.extra) n];
  static T _pick<T>(Random r, List<T> from) => from[r.nextInt(from.length)];
  static List<Noun> _some(Random r, int count, bool Function(Noun) test) =>
      ([for (final n in _listed) if (test(n)) n]..shuffle(r)).take(count).toList();

  static DiptoteChallenge _build(Random r, Phrase setup, String text, String right, List<String> wrong, String explanation) {
    final options = [right, ...wrong]..shuffle(r);
    return DiptoteChallenge._(setup, text, options, options.indexOf(right), explanation);
  }

  static DiptoteChallenge _vowel(Random r) {
    final n = _pick(r, [for (final n in _listed) if (!n.hidden) n]);
    final p = Phrase(n, _pick(r, const [Case.jarr, Case.jarr, Case.nasb, Case.raf]), _pick(r, n.forms));
    final wrong = [for (final m in Mark.values) if (m != p.mark) m]..shuffle(r);
    return _build(
      r, p,
      'ما الضبط السليم لآخر كلمة (${p.bareWord}) في جملة: (${p.before}${p.bareWord}${p.after})؟',
      p.word(),
      [for (final m in wrong.take(3)) p.word(m)],
      '${p.sentence()}\n${p.word()}: ${p.parsing}',
    );
  }

  static DiptoteChallenge _which(Random r) {
    final wanted = r.nextBool();
    final right = _some(r, 1, (n) => n.diptote == wanted).single;
    final others = _some(r, 3, (n) => n.diptote != wanted);
    return _build(
      r, Phrase(right, Case.jarr),
      wanted ? 'أيّ الكلمات الآتية ممنوعة من الصرف؟' : 'أيّ الكلمات الآتية ليست ممنوعة من الصرف؟',
      right.text,
      [for (final n in others) n.text],
      '${right.text}: ${right.diptote ? '${right.reason!.label}. ' : ''}${right.why}',
    );
  }

  static DiptoteChallenge _reason(Random r) {
    final n = _some(r, 1, (n) => n.diptote).single;
    final p = Phrase(n, _pick(r, Case.values));
    return _build(
      r, p,
      'ما سبب منع كلمة (${n.text}) من الصرف في جملة: (${p.sentence()})؟',
      n.reason!.label,
      ([for (final x in Reason.values) if (x != n.reason && !n.also.contains(x)) x.label]..shuffle(r)).take(3).toList(),
      '${n.text}: ${n.reason!.label}. ${n.why}',
    );
  }

  static DiptoteChallenge _correct(Random r) {
    final n = _some(r, 1, (n) => n.diptote && !n.hidden).single;
    final p = Phrase(n, _pick(r, const [Case.jarr, Case.nasb]));
    final shown = p.place == Case.jarr ? Mark.kasratan : Mark.fathatan;
    return _build(
      r, p,
      'في الجملة الآتية خطأ نحوي، فما صوابه؟\n(${p.sentence(shown)})',
      p.word(),
      [for (final m in const [Mark.kasra, Mark.dammatan, Mark.damma]) p.word(m)],
      '${p.sentence()}\n${p.word()}: ${p.parsing}',
    );
  }

  static DiptoteChallenge _causes(Random r) {
    final count = r.nextInt(2) + 1;
    final right = _some(r, 1, (n) => n.reason?.causes == count).single;
    final others = _some(r, 3, (n) => n.diptote && n.reason!.causes != count);
    return _build(
      r, Phrase(right, Case.jarr),
      'أيّ الكلمات الآتية ممنوعة من الصرف ${count == 1 ? 'لسبب واحد' : 'لسببين'}؟',
      right.text,
      [for (final n in others) n.text],
      '${right.text}: ${right.reason!.label}. ${right.reason!.counted}',
    );
  }

  static DiptoteChallenge _released(Random r) {
    final n = _some(r, 1, (n) => n.diptote && n.owner.isNotEmpty).single;
    final p = Phrase(n, Case.jarr, _pick(r, const [NounForm.al, NounForm.idafa]));
    String show(Phrase x) => '${x.before}${x.bareWord}${x.after}';
    return _build(
      r, p,
      'في أيّ الجمل الآتية جاءت كلمة (${n.text}) مصروفة؟',
      show(p),
      [for (final c in Case.values) show(Phrase(n, c))],
      '${p.sentence()}\n${p.word()}: ${p.parsing}',
    );
  }
}
