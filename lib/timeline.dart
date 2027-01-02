import 'dart:math';

/// A dated event, as the history book of grade 12 tells it.
class Event {
  /// [label] never holds the year, which the student is asked for. [page] is
  /// the page of the book; that of the 2024 Gaza packet is the one after it.
  final String id, label, about;
  final int year, page;

  /// The Hijri year, and the day or month, when the book gives them.
  final int? hijri;
  final String? day;

  /// The event of the same line that led to this one, and how.
  final String? because, why;

  /// What a student should know about the date itself.
  final String? caution;
  const Event(this.id, this.label, this.year, this.page, this.about,
      {this.hijri, this.day, this.because, this.why, this.caution});

  /// The year alone, as an answer is written.
  String get when => hijri == null ? '$yearم' : '$hijriهـ / $yearم';

  /// The date in full.
  String get date => day == null ? when : '$day $when';

  String get source => 'الكتاب ص $page، ورزمة غزة ص ${page + 1}';
}

/// The events of one lesson, oldest first.
class Line {
  /// [id] is the name used in the data files, [topic] that of `data/topics.json`.
  final String id, title, topic;
  final List<Event> events;
  const Line(this.id, this.title, this.topic, this.events);

  Event event(String id) => events.firstWhere((e) => e.id == id);
  Event? causeOf(Event e) => e.because == null ? null : event(e.because!);
  List<Event> resultsOf(Event e) => [for (final x in events) if (x.because == e.id) x];
}

Line lineOf(String id) => timelines.firstWhere((l) => l.id == id);

const timelines = [
  Line('conquests', 'الفتوحات الإسلامية', 'history-conquests', [
    Event('ajnadayn', 'معركة أجنادين', 634, 12, hijri: 13,
        'اجتمع البيزنطيون في أجنادين شمال غرب الخليل للتصدي للمسلمين، فهُزموا فيها.'),
    Event('yarmouk', 'معركة اليرموك', 634, 12, hijri: 13,
        'انتصر المسلمون بقيادة خالد بن الوليد، وقضوا على القوة الرئيسة للبيزنطيين في الشام.',
        because: 'ajnadayn', why: 'دفعت الهزيمة في أجنادين البيزنطيين إلى تجميع قواهم لمعركة فاصلة.',
        caution: 'هذا تاريخ الكتاب والرزمة. وتذكر مصادر أخرى أن اليرموك كانت سنة 15هـ / 636م.'),
    Event('qadisiyya', 'معركة القادسية', 636, 13, hijri: 15,
        'بعد الهزيمة في معركة الجسر أرسل عمر بن الخطاب سعد بن أبي وقاص، فانتصر على الفرس.'),
    Event('babylon', 'فتح حصن بابليون في مصر', 641, 14, hijri: 20,
        'فتح عمرو بن العاص بلبيس وحصن بابليون (عين شمس).'),
    Event('nahawand', 'معركة نهاوند', 642, 13, hijri: 21,
        'اللقاء الحاسم بين المسلمين والفرس.',
        because: 'qadisiyya', why: 'فتح النصر في القادسية الطريق إلى المدائن، عاصمة الفرس، ثم إلى نهاوند.'),
    Event('egypt', 'اكتمال فتح مصر', 645, 14, hijri: 24,
        'دانت مصر كلها لعمرو بن العاص. وكان فتحها الأسرع والأسهل لأن الأقباط كرهوا الحكم البيزنطي، ولأن عمرو بن العاص عرف طبيعة البلاد.',
        because: 'babylon', why: 'واصل عمرو بن العاص فتوحاته بعد حصن بابليون حتى دانت له مصر كلها.'),
    Event('settling', 'بدء مرحلة الفتح والاستقرار في إفريقيا', 670, 15, hijri: 50,
        'تميزت المرحلة بتأسيس عقبة بن نافع مدينة القيروان، لتكون مركزاً تنطلق منه الجيوش.'),
    Event('musa', 'تعيين موسى بن نصير والياً على إفريقيا', 705, 15, hijri: 86,
        'عادت الفتوحات بقوة في عهده، ودخل البربر الإسلام.'),
    Event('andalus', 'نزول طارق بن زياد الأندلس', 711, 15, hijri: 92,
        'نزل قرب جبل طارق، ثم انتصر على الملك القوطي لذريق في معركة وادي لكة.'),
    Event('poitiers', 'معركة بلاط الشهداء (بواتيه)', 732, 15, hijri: 114,
        'هُزم المسلمون واستشهد قائدهم عبد الرحمن الغافقي، فرُسم الحد الفاصل بين الدولة الإسلامية وأوروبا.',
        because: 'andalus', why: 'تواصلت الفتوحات بعد نزول الأندلس حتى وصلت حدود فرنسا.'),
  ]),
  Line('crusades', 'الحروب الفرنجية', 'history-crusades', [
    Event('clermont', 'مؤتمر كليرمونت', 1095, 20,
        'دعا البابا أوربان الثاني في فرنسا إلى شن حملات عسكرية على الشرق.'),
    Event('kingdom', 'تأسيس إمارة بيت المقدس الفرنجية', 1099, 21, day: 'تموز',
        'أسس أمراء الحملة الأولى إمارات الرها وأنطاكية ثم بيت المقدس.',
        because: 'clermont', why: 'استجابت أوروبا لدعوة المؤتمر، فخرجت الحملة الأولى.'),
    Event('edessa', 'استعادة عماد الدين زنكي الرها', 1144, 21,
        'وحّد زنكي الجزيرة الفراتية مع حلب، فكانت الرها أول إمارة يستعيدها المسلمون.'),
    Event('second', 'الحملة الفرنجية الثانية', 1147, 21,
        'قادها كونراد ملك ألمانيا ولويس السابع ملك فرنسا، وهُزمت عند دمشق.',
        because: 'edessa', why: 'أدى سقوط الرها إلى إرسال الحملة الثانية.'),
    Event('hattin', 'معركة حطين', 1187, 21,
        'هزم صلاح الدين الأيوبي الفرنجة قرب طبرية، فتحررت بيت المقدس وعكا.'),
    Event('third', 'الحملة الفرنجية الثالثة', 1189, 21,
        'أعادت احتلال عكا، وفشلت في إعادة احتلال القدس.',
        because: 'hattin', why: 'أرسلت أوروبا حملات جديدة بعد انتصارات صلاح الدين.'),
    Event('ramla', 'صلح الرملة', 1192, 21,
        'هدنة بين صلاح الدين والملك ريتشارد مدتها ثلاث سنوات وثلاثة أشهر، بقيت القدس فيها بيد المسلمين.',
        because: 'third', why: 'فشلت الحملة الثالثة في احتلال القدس، فلجأ الطرفان إلى المفاوضات.'),
    Event('jaffa', 'اتفاقية يافا', 1229, 22,
        'أسفرت عنها الحملة السادسة، بين الملك الكامل والملك فردريك. مدتها عشر سنوات، وتنازل فيها الكامل عن القدس وبقي الحرم القدسي بيد المسلمين.'),
    Event('mamluks', 'تسلّم المماليك مقاومة الفرنجة', 1258, 22,
        'تصدت دولة المماليك للحملات، واستعاد الظاهر بيبرس معظم ما كان بيد الفرنجة.'),
    Event('acre', 'تحرير عكا، آخر معاقل الفرنجة', 1291, 22,
        'استعادها الأشرف خليل بن قلاوون.',
        because: 'mamluks', why: 'قاد سلاطين المماليك المقاومة واستعادوا الإمارات واحدة بعد أخرى حتى بقيت عكا.'),
  ]),
  Line('ww1', 'الحرب العالمية الأولى', 'history-ww1', [
    Event('prussia', 'هزيمة فرنسا أمام بروسيا', 1870, 27,
        'فرضت بروسيا شروطاً مهينة على فرنسا، فنتج عن ذلك سباق تسلح بين الدولتين.'),
    Event('alliance', 'التحالف الثلاثي', 1882, 27,
        'ضم ألمانيا والنمسا وإيطاليا.'),
    Event('entente', 'الوفاق الثلاثي', 1907, 27,
        'ضم روسيا وفرنسا وبريطانيا.'),
    Event('sarajevo', 'اغتيال ولي عهد النمسا في سراييفو', 1914, 27, day: '28 حزيران',
        'اغتاله طالب من جمعية اليد السوداء، وعدّه المؤرخون السبب المباشر للحرب.'),
    Event('war', 'إعلان النمسا الحرب على صربيا', 1914, 28, day: '28 تموز',
        'تدخلت روسيا إلى جانب الصرب، وألمانيا إلى جانب النمسا، ثم اتسعت الحرب.',
        because: 'sarajevo', why: 'وجهت النمسا بعد الاغتيال إنذاراً إلى صربيا، فرفضت صربيا أحد مطالبه.'),
    Event('italy', 'انضمام إيطاليا إلى الحلفاء', 1915, 29, day: 'أيار',
        'لم يكن لانضمامها تأثير في مجريات الحرب.'),
    Event('sykes', 'اتفاقية سايكس بيكو', 1916, 31,
        'تآمرت فيها بريطانيا وفرنسا على تقسيم المنطقة العربية.'),
    Event('usa', 'دخول الولايات المتحدة الحرب إلى جانب الحلفاء', 1917, 32,
        'دخلت بسبب حرب الغواصات الألمانية وتشجيع ألمانيا المكسيك على استعادة أراضيها.'),
    Event('balfour', 'وعد بلفور', 1917, 31, day: '2 تشرين الثاني',
        'تعهدت فيه بريطانيا بإقامة وطن قومي لليهود في فلسطين.'),
    Event('surrender', 'استسلام ألمانيا', 1918, 29, day: 'نهاية',
        'استسلمت بعد هزائم حليفتها الدولة العثمانية، وتراجع الروح العسكرية، ونقص المؤن.',
        because: 'usa', why: 'غيّر دخول الولايات المتحدة موازين القوى لصالح الحلفاء.'),
    Event('versailles', 'معاهدة فرساي', 1919, 30,
        'أعادت الألزاس واللورين إلى فرنسا، وحددت الجيش الألماني بمئة ألف مقاتل، وفرضت على ألمانيا التعويضات.',
        because: 'surrender', why: 'عُقدت معاهدات الصلح بعد استسلام ألمانيا وانتهاء الحرب.'),
    Event('sevres', 'معاهدة سيفر', 1920, 30,
        'تنازلت فيها الدولة العثمانية عن ممتلكاتها في المشرق العربي، وحُوّلت ممراتها المائية إلى ممرات دولية.'),
    Event('mandate', 'إقرار عصبة الأمم الانتداب', 1922, 31,
        'أقرت الانتداب البريطاني والفرنسي على أجزاء واسعة من الوطن العربي.'),
  ]),
  Line('ww2', 'الحرب العالمية الثانية', 'history-ww2', [
    Event('manchuria', 'احتلال اليابان منشوريا', 1931, 35,
        'أظهر الاحتلال عجز عصبة الأمم عن فرض قراراتها.'),
    Event('rearm', 'قرار هتلر إعادة تسليح ألمانيا', 1935, 35,
        'أراد هتلر التخلص من قيود معاهدة فرساي، وأعاد الخدمة العسكرية.'),
    Event('ethiopia', 'احتلال إيطاليا أثيوبيا', 1936, 35,
        'مثال آخر في الكتاب على عجز عصبة الأمم.'),
    Event('poland', 'اجتياح ألمانيا بولندا', 1939, 35, day: '1 أيلول',
        'العامل المباشر للحرب: مشكلة ميناء دانزج والممر البولندي الذي عزل بروسيا الشرقية عن ألمانيا.'),
    Event('armistice', 'هدنة فرنسا مع ألمانيا', 1940, 36,
        'احتلت ألمانيا شمال فرنسا وغربها، وتزعم ديغول حكومة فرنسا الحرة من لندن.'),
    Event('pearl', 'قصف اليابان بيرل هاربر', 1941, 36,
        'دمرت اليابان أهم قاعدة أمريكية في المحيط الهادي، فدخلت الولايات المتحدة الحرب.'),
    Event('alamein', 'معركة العلمين', 1942, 36,
        'هُزم رومل، قائد قوات المحور، في مصر. وتحولت موازين القوى لصالح الحلفاء.'),
    Event('italy', 'هزيمة إيطاليا', 1943, 36,
        'تقدم الحلفاء نحو إيطاليا، فأعلنت استسلامها دون قيد أو شرط.'),
    Event('normandy', 'إنزال الحلفاء في نورماندي', 1944, 36,
        'بدأ بعده استرداد المدن الفرنسية وتحرير باريس.'),
    Event('hiroshima', 'قصف هيروشيما ونجازاكي بالقنابل الذرية', 1945, 37, day: 'آب',
        'قصفت الولايات المتحدة المدينتين اليابانيتين بقنبلتين ذريتين.'),
    Event('japan', 'استسلام اليابان ونهاية الحرب', 1945, 34, day: '2 أيلول',
        'انتهت الحرب بعد ستة أعوام.',
        because: 'hiroshima', why: 'دفع القصف الذري اليابان إلى الاستسلام.'),
    Event('partition', 'قرار تقسيم فلسطين (181)', 1947, 39, day: '29 تشرين الثاني',
        'أصدرت هيئة الأمم المتحدة قراراً بتقسيم فلسطين إلى دولتين، عربية ويهودية.'),
    Event('germanies', 'ظهور دولتين في ألمانيا', 1949, 38,
        'ألمانيا الشرقية وعاصمتها برلين، وألمانيا الغربية وعاصمتها بون.'),
    Event('warsaw', 'تشكيل حلف وارسو', 1955, 38,
        'شكلته الكتلة الاشتراكية بزعامة الاتحاد السوفييتي.'),
  ]),
  Line('revolutions', 'الثورات في العالم', 'history-revolution', [
    Event('glorious', 'الثورة المجيدة في إنجلترا', 1688, 44,
        'ثورة بيضاء، لم يسقط فيها عدد كبير من الضحايا.'),
    Event('french', 'الثورة الفرنسية', 1789, 44,
        'ثورة قصيرة الأمد، أسقطت النظام الملكي وأقامت نظاماً جمهورياً.'),
    Event('bolshevik', 'الثورة البلشفية في روسيا', 1917, 29,
        'أسقطت النظام القيصري، ونقلت المجتمع الروسي من الرأسمالية إلى الاشتراكية.'),
    Event('syrian', 'الثورة السورية الكبرى', 1925, 43,
        'ثورة شعبية للتحرر من الدولة المستعمرة.'),
    Event('palestinian', 'الثورة الفلسطينية الكبرى', 1936, 43,
        'ثورة حمراء ضد الانتداب البريطاني والحركة الصهيونية، سقط فيها آلاف الشهداء.'),
    Event('chinese', 'الثورة الصينية', 1949, 44,
        'ثورة مسلحة بقيادة ماو تسي تونغ.'),
    Event('officers', 'ثورة الضباط الأحرار في مصر', 1952, 44,
        'من أعلى هرم السلطة، أطاحت بالنظام الملكي وأقامت الجمهورية.'),
    Event('algerian', 'الثورة الجزائرية', 1954, 44,
        'ثورة طويلة الأمد، انتهت بالاستقلال عن فرنسا.',
        because: 'officers', why: 'كان لنجاح ثورة الضباط الأحرار صدى لدى الجزائريين، فتشجعوا على إعلان ثورتهم.'),
    Event('cuban', 'الثورة الكوبية', 1959, 44,
        'ثورة مسلحة بقيادة كاسترو.'),
    Event('corrective', 'انقلاب حافظ الأسد في سوريا', 1970, 44,
        'من داخل الحزب الحاكم، ويسمى هذا النوع حركة تصحيحية.'),
    Event('intifada', 'الانتفاضة الفلسطينية الأولى', 1987, 44,
        'ثورة شعبية اشترك فيها أغلب الشعب.'),
    Event('europe', 'ثورات دول أوروبا الشرقية', 1989, 43,
        'أرادت الانتقال من حكم الحزب الواحد إلى التعددية الحزبية واقتصاد السوق.'),
    Event('jasmine', 'ثورة الياسمين في تونس', 2010, 44,
        'ثورة سلمية أسقطت نظام زين العابدين بن علي.'),
    Event('tahrir', 'الثورة المصرية على حسني مبارك', 2011, 44,
        'ثورة بيضاء أنهت حكم حسني مبارك.',
        because: 'jasmine', why: 'انتقل الحراك الشعبي من تونس إلى مصر.'),
  ]),
  Line('algeria', 'الثورة الجزائرية', 'history-algeria', [
    Event('occupation', 'احتلال فرنسا الجزائر', 1830, 47,
        'عدّت فرنسا الجزائر قطعة منها، ورفعت شعار «الجزائر فرنسية».'),
    Event('protests', 'مظاهرات الجزائريين بعد الحرب العالمية', 1945, 49, day: '8 أيار',
        'طالبوا فرنسا بالوفاء بوعدها بتقرير المصير، فقمعتهم وسقط 45 ألف شهيد.'),
    Event('officers', 'ثورة الضباط الأحرار في مصر', 1952, 49,
        'من الثورات التي كان لنجاحها صدى لدى الجزائريين.'),
    Event('outbreak', 'انطلاق الثورة المسلحة', 1954, 50, day: '1 تشرين الثاني',
        'هاجم الثوار نحو ثلاثين هدفاً عسكرياً فرنسياً لتشتيت القوات الفرنسية.',
        because: 'protests', why: 'رفضت فرنسا الوفاء بوعدها وقمعت المظاهرات، فقويت الدعوة إلى الاستقلال.'),
    Event('widest', 'بلوغ الثورة أقصى اتساع جغرافي', 1956, 50,
        'زاد الجيش الفرنسي قواته، فتوحد الشعب الجزائري في جبهة التحرير.'),
    Event('degaulle', 'وصول ديغول إلى الحكم في فرنسا', 1958, 51,
        'أعلن سياسة جديدة تقوم على الاعتراف بتقرير المصير للجزائر.'),
    Event('talks', 'بدء المفاوضات بين الطرفين', 1961, 51,
        'تمسك الجزائريون بالاستقلال، ورفض القواعد الفرنسية، وبقاء الصحراء جزءاً من الجزائر.',
        because: 'degaulle', why: 'مهّد اعتراف ديغول بتقرير المصير لبدء المفاوضات.'),
    Event('independence', 'استقلال الجزائر', 1962, 51, day: '5 تموز',
        'تأسست جمهورية الجزائر الديمقراطية الشعبية، واختير أحمد بن بيلا أول رئيس لها.',
        because: 'talks', why: 'نجحت المفاوضات في إيفيان، فأُجري استفتاء اختار فيه الشعب الاستقلال.'),
  ]),
  Line('intifada', 'الانتفاضة الفلسطينية الأولى', 'history-intifada', [
    Event('mayors', 'محاولة اغتيال رؤساء البلديات', 1980, 55,
        'سعى الاحتلال إلى القضاء على القيادات الوطنية، وإيجاد قيادات بديلة كروابط القرى.'),
    Event('lebanon', 'اجتياح لبنان', 1982, 55,
        'يعرضه الكتاب بين الأحداث التي سبقت الانتفاضة، ومعه خروج المقاومة من لبنان.'),
    Event('gliders', 'عملية الطائرات الشراعية', 1987, 56, day: '25 تشرين الثاني',
        'نجحت في الوصول إلى معسكر للاحتلال، فرفعت معنويات الفلسطينيين.'),
    Event('jabalia', 'دهس عمال من جباليا', 1987, 57, day: '8 كانون الأول',
        'السبب المباشر للانتفاضة. واندلعت المظاهرات في اليوم التالي خلال تشييع الشهداء.'),
    Event('call', 'النداء الثاني للقيادة الوطنية الموحدة', 1988, 57, day: '10 كانون الثاني',
        'حدد أهداف الانتفاضة، ومنها وقف سياسة القبضة الحديدية وإلغاء الإبعاد ووقف الاستيطان.',
        because: 'jabalia', why: 'اندلعت الانتفاضة بعد حادثة الدهس، فصدرت بيانات القيادة الموحدة منذ شهرها الأول.'),
    Event('declaration', 'إعلان وثيقة استقلال فلسطين', 1988, 60, day: '15 تشرين الثاني',
        'أعلنها المجلس الوطني الفلسطيني في دورته التاسعة عشرة في الجزائر.'),
    Event('madrid', 'مؤتمر مدريد للسلام', 1991, 60,
        'عُقد نتيجة جهود السلام الإقليمية والدولية.'),
    Event('oslo', 'توقيع اتفاق أوسلو', 1993, 60,
        'تبعه إنشاء السلطة الوطنية الفلسطينية وعودة عشرات آلاف الفلسطينيين.'),
  ]),
  Line('arab-spring', 'الحراك العربي', 'history-arab-spring', [
    Event('iraq', 'الحرب الأمريكية البريطانية على العراق', 2003, 63,
        'من الظروف الخارجية للحراك: احتلال العراق وحل جيشه ونشر الطائفية فيه.'),
    Event('tunisia', 'بداية الحراك في تونس', 2010, 44,
        'بدأ بمظاهرات سلمية بعد حادثة محمد البوعزيزي، وانتهى برحيل زين العابدين بن علي.'),
    Event('egypt', 'اعتصامات ميدان التحرير في القاهرة', 2011, 64,
        'سميت المليونية لكثرة المشاركين فيها، وأسقطت نظام حسني مبارك.',
        because: 'tunisia', why: 'انتقل الحراك الشعبي من تونس إلى مصر.'),
    Event('yemen', 'تنازل الرئيس اليمني عن منصبه لنائبه', 2012, 65,
        'انتهت إليه المظاهرات والاعتصامات السلمية في اليمن.'),
    Event('saleh', 'مقتل علي عبد الله صالح', 2017, 65,
        'قُتل الرئيس اليمني السابق في الحرب الأهلية.',
        because: 'yemen', why: 'لم تهدأ الأوضاع بعد تنازله، وتحول الحراك إلى حرب أهلية.'),
  ]),
];

/// Whether the book itself tells which of the two came first: by the year, by
/// the day, or because one led to the other. Only such events are put in order.
bool settled(Event a, Event b) =>
    a.year != b.year || a.day != null && b.day != null || a.because == b.id || b.because == a.id;

/// «بعد 43 سنة», counted from the years alone.
String gap(Event a, Event b) => switch (b.year - a.year) {
  0 => 'في السنة نفسها',
  1 => 'بعد سنة',
  2 => 'بعد سنتين',
  final n when n % 100 >= 3 && n % 100 <= 10 => 'بعد $n سنوات',
  final n => 'بعد $n سنة',
};

/// Up to five events of a line to put in order, and one to date.
class Round {
  static const size = 5;
  final Line line;

  /// Oldest first, and as they are shown to the student.
  final List<Event> events, shown;

  /// The event whose year is asked, and the years offered.
  final Event dated;
  final List<String> years;
  const Round._(this.line, this.events, this.shown, this.dated, this.years);

  /// With [about], that event is in the round with what led to it and what it
  /// led to, and its year is the one asked. Without it, some event and its
  /// cause are, so that there is always a tie to discover.
  factory Round.make(Line line, Random random, {Event? about}) {
    final tied = [for (final e in line.events) if (e.because != null) e];
    final first = about ?? tied[random.nextInt(tied.length)];
    final picked = {first, ?line.causeOf(first), ...line.resultsOf(first)}.take(size).toSet();
    for (final e in [...line.events]..shuffle(random)) {
      if (picked.length < size && picked.every((p) => settled(p, e))) picked.add(e);
    }
    final events = [for (final e in line.events) if (picked.contains(e)) e];
    var shown = [...events];
    while (_same(shown, events)) {
      shown = [...events]..shuffle(random);
    }
    final dated = about ?? events[random.nextInt(events.length)];
    return Round._(line, events, shown, dated, _years(line, dated, random));
  }

  /// The places the student got right in [order].
  int right(List<Event> order) => [for (final (i, e) in events.indexed) if (order[i] == e) e].length;
}

bool _same(List<Event> a, List<Event> b) => [for (final (i, e) in a.indexed) e == b[i]].every((x) => x);

/// The year of [e] and three others of its line, in order.
List<String> _years(Line line, Event e, Random random) {
  final others = {for (final x in line.events) if (x.year != e.year) x.year: x}.values.toList()..shuffle(random);
  final all = [e, ...others.take(3)]..sort((a, b) => a.year.compareTo(b.year));
  return [for (final x in all) x.when];
}

/// A practice question made by the app from the events of a line.
class TimelineChallenge {
  final String prompt;
  final List<String> options;
  final int answer;

  /// The events the explanation puts on the line, oldest first.
  final List<Event> events;
  final String? why;
  const TimelineChallenge(this.prompt, this.options, this.answer, this.events, {this.why});

  factory TimelineChallenge.make(Line line, int turn, Random random) {
    TimelineChallenge ask(String prompt, String right, Iterable<String> wrong, List<Event> events, {String? why}) {
      final options = [right, ...wrong]..shuffle(random);
      return TimelineChallenge(prompt, options, options.indexOf(right), events, why: why);
    }

    // Events of different years only, so that the years settle every answer.
    List<Event> some(int n) {
      final byYear = <int>{};
      return (([...line.events]..shuffle(random)).where((e) => byYear.add(e.year)).take(n).toList())
        ..sort((a, b) => a.year.compareTo(b.year));
    }

    switch (turn % 5) {
      case 0:
        final e = some(4);
        return ask('أي هذه الأحداث وقع أولاً؟', e.first.label, e.skip(1).map((x) => x.label), e);
      case 1:
        final e = line.events[random.nextInt(line.events.length)];
        final years = _years(line, e, random);
        return TimelineChallenge('متى كان الحدث الآتي: ${e.label}؟', years, years.indexOf(e.when), [e]);
      case 2:
        final e = some(3);
        String say(List<int> order) => order.map((i) => e[i].label).join('، ثم ');
        final wrong = [[0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]]..shuffle(random);
        return ask('ما الترتيب الصحيح من الأقدم إلى الأحدث؟', say([0, 1, 2]), wrong.take(3).map(say), e);
      case 3:
        // A cause comes first, so later events are wrong beyond dispute.
        final linked = [
          for (final x in line.events)
            if (x.because != null && line.events.where((y) => y.year > x.year).length >= 3) x,
        ];
        if (linked.isEmpty) return TimelineChallenge.make(line, 0, random);
        final x = linked[random.nextInt(linked.length)], cause = line.causeOf(x)!;
        final later = line.events.where((y) => y.year > x.year).toList()..shuffle(random);
        return ask('أي حدث مهّد للحدث الآتي: ${x.label}؟', cause.label, later.take(3).map((y) => y.label), [cause, x], why: x.why);
      default:
        final e = some(4);
        return ask('أي هذه الأحداث وقع أخيراً؟', e.last.label, e.take(3).map((x) => x.label), e);
    }
  }
}
