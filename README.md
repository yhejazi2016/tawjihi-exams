# نماذج التوجيهي

تطبيق Flutter لطلاب التوجيهي: يختار الطالب فرعه ومادته، ثم يحل نماذج الامتحانات التجريبية والوزارية السابقة بمؤقت، ويرى نتيجته ويراجع كل سؤال مع الحل.

- **الموقع:** https://yhejazi2016.github.io/tawjihi-exams/
- **نسخة الويب:** https://yhejazi2016.github.io/tawjihi-exams/app/
- **تطبيق أندرويد:** https://yhejazi2016.github.io/tawjihi-exams/tawjihi-exams.apk

## كيف يعمل

لا يوجد خادم في هذه المرحلة. النماذج ملفات JSON داخل مجلد `data/` في هذا المستودع، كما يقرأ Path TV قنواته من iptv-org:

- تطبيق أندرويد يقرأ أحدث نسخة من `raw.githubusercontent.com`، وإن لم يتوفر إنترنت يستخدم النسخة المضمّنة فيه.
- نسخة الويب تُبنى مع البيانات في كل تحديث.
- المفضلة وسجل المحاولات والمحاولة غير المكتملة تُحفظ على جهاز الطالب.

مع كل `push` إلى `main` يقوم GitHub Actions بفحص البيانات، وبناء نسخة الويب وملف APK، ونشرها على GitHub Pages.

## إضافة نموذج جديد

1. أنشئ ملفاً في `data/exams/` باسم المعرّف، مثلاً `chemistry-2025-final.json`:

```json
{
  "id": "chemistry-2025-final",
  "subject": "chemistry",
  "title": "الامتحان الوزاري",
  "year": 2025,
  "session": "صيفية",
  "type": "final",
  "duration": 120,
  "source": "وزارة التربية والتعليم",
  "questions": [
    {
      "id": 1,
      "unit": "الحموض والقواعد",
      "text": "نص السؤال",
      "image": "رابط صورة اختياري",
      "options": ["الخيار أ", "الخيار ب", "الخيار ج", "الخيار د"],
      "answer": 1,
      "explanation": "شرح الحل (اختياري)"
    }
  ]
}
```

`answer` هو ترتيب الإجابة الصحيحة بدءاً من صفر، و`type` إما `trial` (تجريبي) أو `final` (وزاري)، و`duration` بالدقائق.

2. أضف ملخصه إلى قائمة `exams` للمادة في `data/index.json`، مع عدد الأسئلة في `count`.

3. افحص البيانات محلياً: `python3 tool/validate_data.py`

## التطوير

```bash
flutter pub get
flutter run            # على جهاز أو محاكي
flutter run -d chrome  # على المتصفح
```

## المرحلة القادمة

الانتقال إلى Laravel وMySQL على `api.pathtek.online` عند الحاجة لحسابات الطلاب ولوحة رفع النماذج، ثم المعلم المساعد.
