# خادم المعلم الذكي (Cloudflare Workers)

خادم صغير على Cloudflare يحفظ مفتاح Claude API بعيداً عن أجهزة الطلاب. يُنشر تلقائياً من GitHub Actions مع كل دمج في `main` يمس مجلد `worker/`، ولا يحتاج أي استضافة أخرى. الخطة المجانية في Cloudflare تكفي.

```
تطبيق الطالب  ──►  tawjihi-tutor.<اسمك>.workers.dev/chat  ──►  Claude API
                              │
                              └── D1 (SQLite): نصوص الكتب المدرسية + عدّاد الاستخدام
```

- `POST /chat`: المحادثة. يبحث Claude في الكتب بأداة `search_textbook` ويذكر الكتاب ورقم الصفحة.
- `GET /books`: قائمة الكتب وروابط تحميلها.
- `POST /mindmap`: يحوّل صورة درس أو ملف PDF أو نص شرح إلى خارطة مفاهيمية (الحد 20 ألف حرف للنص ونحو 4.5 ميغابايت للملف). تُحسب كل خارطة سؤالاً واحداً من الحد اليومي للجهاز.
- `POST /answers`: نتيجة أول إجابة عن كل سؤال، على دفعات ودون معرّف للجهاز، ولا يُحفظ منها إلا المجموع لكل سؤال. قراءتها (`GET /answers`) لصاحب المستودع فقط كما في البلاغات، وتعرضها لوحة الإدارة في «الأكثر خطأً».
- `POST /reports`: بلاغ طالب عن خطأ في سؤال. قراءة البلاغات (`GET /reports`) وإغلاقها (`POST /reports/status`) لصاحب المستودع فقط: ترسل لوحة الإدارة رمز GitHub المحفوظ فيها، فيتحقق الخادم من GitHub أن صاحبه يملك صلاحية الكتابة، ولا يحفظ الرمز.
- إشعارات تيليجرام (`src/telegram.ts`): رسالة لصاحب التطبيق عند كل طلب انضمام معلم أو بلاغ خطأ أو تعديل يطلبه معلم، بحد 50 رسالة يومياً لكل نوع، ودون أرقام هواتف المعلمين. اختيارية: أضف رمز البوت في السر `TELEGRAM_BOT_TOKEN`، وشغّل **Deploy AI tutor**، ثم اربط البوت من «الإعدادات» في لوحة الإدارة.
- البحث في الكتب: فهرس FTS5 في D1 على نص مُطبّع، أي بدون تشكيل، والهمزات موحّدة، وبدون «ال».
- الحماية: حد يومي لكل جهاز وحد يومي كلي، وطول أقصى للرسالة، ولا يقبل الطلبات من المتصفح إلا من موقع التطبيق.
- الإعدادات (النموذج والحدود) في `wrangler.toml` تحت `[vars]`.

## التفعيل (مرة واحدة)

1. أنشئ حساباً مجانياً في Cloudflare، وافتح **Workers & Pages** مرة واحدة حتى يُنشأ نطاقك الفرعي `workers.dev`.
2. أنشئ API Token من القالب **Edit Cloudflare Workers**، وأضف إليه صلاحية **Account › D1 › Edit**.
3. في GitHub افتح Settings › Secrets and variables › Actions، وأضف هذه الأسرار:
   - `CLOUDFLARE_ACCOUNT_ID`
   - `CLOUDFLARE_API_TOKEN`
   - `ANTHROPIC_API_KEY`
4. شغّل workflow **Deploy AI tutor** من تبويب Actions، ثم workflow **Build and deploy** حتى يُبنى التطبيق بعنوان المعلم. يحدث هذا تلقائياً أيضاً مع أول دمج بعد إضافة الأسرار.

ينشئ الـ workflow قاعدة البيانات وجداولها بنفسه، ويضع المفتاح كسرّ في Cloudflare.

## إضافة كتاب

1. ضع ملف PDF في `data/books/` (يُنشر مع الموقع ويُحمّل منه الطلاب).
2. حوّل الكتاب إلى ملف SQL:

```bash
python3 tool/ingest_book.py data/books/physics-12-1.pdf --id physics-12-1 --subject physics \
    --title "الفيزياء للصف الثاني عشر - الجزء الأول" --part "الجزء الأول" \
    --page-offset 4 --pdf-url https://yhejazi2016.github.io/tawjihi-exams/data/books/physics-12-1.pdf \
    > worker/books/physics-12-1.sql
```

قيمة `--subject` هي معرّف المادة نفسه في `data/index.json`. `--page-offset` هو الفرق بين رقم الصفحة في ملف PDF ورقمها المطبوع في الكتاب (4 في كتب 2025). إذا كان الكتاب ممسوحاً ضوئياً أو نصه مشوّهاً (مثل كتاب الرياضيات)، يُستخرج النص أولاً بـ OCR إلى مجلد فيه `1.txt` و`2.txt` وهكذا، ثم يُمرَّر المجلد بدل ملف PDF. الطريقة مشروحة في أول `tool/ingest_book.py`.

3. أضف ملف SQL إلى المستودع وادمجه، فيحمّله الـ workflow في قاعدة البيانات.

## التطوير محلياً

```bash
cd worker && npm ci
npx wrangler d1 migrations apply tawjihi-tutor --local
echo 'ANTHROPIC_API_KEY=sk-ant-...' > .dev.vars
npx wrangler dev
npm run typecheck && npm test
```

## التكلفة

Cloudflare مجاني ضمن حدود الخطة المجانية. أما كل سؤال فيستهلك رصيداً من Claude API. النموذج الافتراضي `claude-opus-5-5` وهو الأدق، ويمكن تغييره في `wrangler.toml` إلى `claude-haiku-5-5` وهو أرخص بكثير. الاستهلاك اليومي لكل جهاز محفوظ في جدول `usage_daily`.
