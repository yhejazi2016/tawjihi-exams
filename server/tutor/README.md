# خادم المعلم الذكي

خادم PHP صغير يعمل على استضافة FastComet تحت `api.pathtek.online/tutor/`. وظيفته أن يحفظ مفتاح Claude API بعيداً عن أجهزة الطلاب: التطبيق يرسل سؤال الطالب إلى هذا الخادم، والخادم يسأل Claude ويعيد الجواب.

```
تطبيق الطالب  ──►  api.pathtek.online/tutor/chat.php  ──►  Claude API
                              │
                              └── MySQL: نصوص الكتب المدرسية + عدّاد الاستخدام
```

- `chat.php`: المحادثة. Claude يبحث في الكتب عبر أداة `search_textbook` ويذكر الكتاب ورقم الصفحة.
- `books.php`: قائمة الكتب وروابط تحميلها.
- البحث في الكتب: فهرس FULLTEXT في MySQL على نص مُطبّع (بدون تشكيل، والهمزات موحّدة، وبدون "ال"). لا يحتاج أي خدمة خارجية أو حساب إضافي.
- الحماية: حد يومي لكل جهاز، وحد يومي كلي، وطول أقصى للرسالة، ولا يقبل الطلبات من المتصفح إلا من موقع التطبيق.

## التركيب على cPanel (مرة واحدة)

لا يمس هذا الموقع الحالي على `pathtek.online`، لأنه نطاق فرعي بمجلد مستقل.

1. **النطاق الفرعي:** من cPanel ← Domains، أنشئ `api.pathtek.online` بمجلد مستقل، مثلاً `api.pathtek.online/`. ثم فعّل SSL من SSL/TLS Status (AutoSSL).
2. **إصدار PHP:** من Select PHP Version اختر 8.2 أو أحدث، وتأكد من تفعيل `pdo_mysql` و`mbstring` و`curl`.
3. **قاعدة البيانات:** من MySQL Databases أنشئ قاعدة ومستخدماً وامنحه كل الصلاحيات. ثم من phpMyAdmin استورد `schema.sql`.
4. **الملفات:** نزّل `tutor-server.zip` من آخر تشغيل لـ GitHub Actions (قسم Artifacts)، وفكّه داخل `api.pathtek.online/tutor/`. يحتوي الملف على المكتبات جاهزة، فلا حاجة لـ Composer.
5. **الإعدادات:** انسخ `config.sample.php` إلى `config.php` وضع فيه مفتاح Claude API وبيانات قاعدة البيانات.
6. **التجربة:** افتح `https://api.pathtek.online/tutor/books.php`، يجب أن يظهر `{"books":[]}`.

## إضافة كتاب

1. حوّل الكتاب إلى ملف SQL:

```bash
python3 tool/ingest_book.py physics-12-1.pdf --id physics-12-1 --subject physics \
    --title "الفيزياء للصف الثاني عشر - الجزء الأول" --part "الجزء الأول" \
    --pdf-url https://api.pathtek.online/tutor/books/physics-12-1.pdf > physics-12-1.sql
```

`--subject` هو نفس معرّف المادة في `data/index.json`. إن كان الكتاب ممسوحاً ضوئياً بلا نص، يُستخرج النص أولاً إلى مجلد فيه `1.txt` و`2.txt`... ثم يُمرَّر المجلد بدل ملف PDF.

2. ارفع ملف PDF إلى `tutor/books/` واستورد ملف SQL من phpMyAdmin. إعادة الاستيراد تستبدل الكتاب.

## التكلفة

كل سؤال يستهلك رصيداً من Claude API. النموذج الافتراضي `claude-opus-5-5` (الأدق). يمكن تغييره في `config.php` إلى `claude-haiku-5-5` وهو أرخص بكثير. الاستهلاك اليومي لكل جهاز محفوظ في جدول `usage_daily`.
