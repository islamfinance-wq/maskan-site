# تطبيق مسكن (Flutter)

تطبيق تجريبي باللغتين (عربي/إنجليزي) فيه نفس شاشات الموقع + تسجيل دخول تجريبي (الحسابات محفوظة على الموبايل بس).

- `lib/data.dart`: العقارات وترجمة كلماتها.
- `lib/strings.dart`: كل نصوص التطبيق بالعربي والإنجليزي.
- `lib/state.dart`: اللغة والحسابات والمفضلة (shared_preferences).
- `lib/screens.dart`: الشاشات.

## بناء ملف APK
بيتبني تلقائياً على GitHub Actions مع كل تعديل في فولدر `app/` على `main`، ويتنشر في Releases باسم `maskan.apk`.

## تشغيله على جهازك (اختياري)
```
cd app
flutter create --platforms=android --org com.maskan --project-name maskan .
flutter run
```
