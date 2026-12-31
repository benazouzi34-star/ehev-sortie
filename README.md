# EHEV — تراخيص الخروج اليومية

تطبيق ويب بسيط وسريع (يعمل على الهاتف والحاسوب وبدون إنترنت) لتسيير وطباعة **اللائحة الجماعية (LA LISTE)** و**القسيمات الفردية (2 في كل ورقة A4)**.

## الرابط المباشر
https://benazouzi34-star.github.io/ehev-sortie/

## التثبيت والتشغيل السريع

- **الهاتف:** افتح الموقع من Chrome، ثم اختر **إضافة إلى الشاشة الرئيسية** أو **تثبيت التطبيق**.
- **الحاسوب:** افتح الموقع من Chrome أو Edge، ثم اختر **تثبيت EHEV Sortie** من شريط العنوان.
- بعد أول فتح ناجح، يعمل التطبيق من النسخة المخزنة على الجهاز حتى بدون إنترنت.

ملفات التثبيت الأصلية تُبنى تلقائياً من GitHub Actions:

- **APK للأندرويد:** افتح تبويب **Actions**، شغّل workflow باسم `Build Android APK`، ثم حمّل المخرجات من قسم **Artifacts**.
- **EXE للويندوز:** افتح تبويب **Actions**، شغّل workflow باسم `Build Windows EXE`، ثم حمّل مثبت الإعداد من قسم **Artifacts**.

لبناء الملفات من جهازك:

```bash
npm install
npm run build:win
```

على Linux، يمكن بناء APK محلياً بأدوات Android SDK من مستودعات النظام:

```bash
sudo apt install android-sdk android-sdk-platform-23 android-sdk-build-tools libsmali-java
bash scripts/build-android-local.sh
```

ينتج APK للتثبيت الجانبي موقّع بمفتاح debug محلي؛ لا تستخدم هذا التوقيع للنشر في Google Play.

في تطبيق Android، أزرار مشاركة CSV والنسخة الاحتياطية تفتح قائمة تطبيقات المشاركة مع الملف مرفقاً.

زر **Partagé** في شريط الهاتف السفلي يفتح Gmail برسالة جديدة إلى البريد المحدد داخل التطبيق، ويُرفق CSV للعمال المختارين. أزرار مشاركة CSV والنسخة الاحتياطية الأخرى تفتح قائمة تطبيقات المشاركة. يحتفظ سكربت بناء Android بمفتاح توقيع محلي داخل `.android/` حتى تبقى التحديثات التي تُبنى من نفس نسخة المشروع قابلة للتثبيت فوق بعضها.

## توقيع ذاتي للتجربة على ويندوز

التوقيع الذاتي لا يساوي شهادة تجارية ويعتبره الويندوز موثوقاً فقط بعد تثبيت الشهادة العامة يدوياً.

1. شغّل PowerShell من مجلد المشروع:

```powershell
npm run build:win:signed
```

2. السكربت ينشئ شهادة توقيع Code Signing وملف `EHEV-Sortie-CodeSigning.pfx` ويوقّع مثبت NSIS تلقائياً.
3. لتشغيل التطبيق من نفس الجهاز، افتح ملف `EHEV-Sortie-CodeSigning.cer` واختر تثبيته في `Trusted Root Certification Authorities`.
4. لا تشارك `.pfx` ولا كلمة سرته ولا ترفعه إلى GitHub.

لبناء موقع GitHub تلقائياً بتوقيع اختياري، أنشئ في المستودع **Settings > Secrets and variables > Actions** الأسرار:

- `WIN_CSC_LINK`: محتوى ملف PFX مشفراً بصيغة Base64.
- `WIN_CSC_KEY_PASSWORD`: كلمة سر PFX.

على PowerShell، يمكن تحويل PFX إلى Base64 بهذا الأمر:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("EHEV-Sortie-CodeSigning.pfx"))
```
