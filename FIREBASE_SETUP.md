# ربط مشروع «صيدليتي» بـ Firebase

المشروع يعمل بالبيانات التجريبية إلى أن تُنفَّذ الخطوات هنا. وعند نجاحها يعمل على Firebase
دون تغيير أي شاشة (الاختيار في `lib/services.dart` ويُستدعى من `main.dart`).

## 1) إنشاء مشروع Firebase
1. افتح https://console.firebase.google.com ثم **Add project** واختر اسماً.
2. **Authentication ← Get started ← Sign-in method**، وفعّل:
   - **Email/Password**
   - **Anonymous** (للمريض بلا حساب)
3. **Firestore Database ← Create database** (اختر **Production mode** وأقرب موقع).
4. **Cloud Messaging** مفعّل افتراضياً.

## 2) تثبيت الأدوات (مرة واحدة)
- Node.js ثم: `npm install -g firebase-tools` ثم `firebase login`
- `dart pub global activate flutterfire_cli`
- إن لم يُعرف الأمر `flutterfire` أضف `%LOCALAPPDATA%\Pub\Cache\bin` إلى PATH.

## 3) ربط التطبيق
في مجلد المشروع:
```
flutter pub get
flutterfire configure
```
اختر مشروعك، ومنصة **android** فقط. سيُنشئ `android/app/google-services.json` ويستبدل
`lib/firebase_options.dart` (وافق على الاستبدال).

## 4) إعدادات Android
- `android/app/build.gradle.kts`: اجعل `minSdk = 23` (أو أعلى).
- `android/app/src/main/AndroidManifest.xml` قبل الوسم `<application`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```
(إذن الموقع للـ GPS موجود من قبل.)
- إن ظهر لاحقاً خطأ `No Firebase App` فتأكد أن الأمر `flutterfire configure` أضاف
  `com.google.gms.google-services` في `android/settings.gradle.kts` و`android/app/build.gradle.kts`.

## 5) تشغيل التطبيق
```
flutter run
```
انظر في الطرفية: يجب أن ترى `✅ Firebase متصل`. وإن رأيت `⚠️ Firebase غير مفعّل` فاقرأ السبب بعدها.

## 6) نشر قواعد الأمان
افتح `firebase/.firebaserc` وضع معرّف مشروعك مكان النص، ثم:
```
cd firebase
firebase deploy --only firestore:rules
```

## 7) نشر دالة الإشعارات (تتطلب خطة Blaze)
```
cd firebase/functions
npm install
cd ..
firebase deploy --only functions
```
دون هذه الخطوة يعمل كل شيء (حسابات، مخزون، بحث، طلبات المتابعة) إلا **وصول الإشعار** عند توفر الدواء.

## 8) تجربة كاملة (جهازان أو محاكيان)
1. **جهاز الصيدلية:** سجّل صيدلية جديدة ← أكمل الملف التعريفي ← أضف أصنافاً (بعضها بكمية 0).
2. **جهاز المريض:** ابحث عن دواء كميته 0 ← «أشعرني عند التوفر».
3. **جهاز الصيدلية:** عدّل كمية ذلك الدواء إلى أكثر من 0.
4. **جهاز المريض:** يصل الإشعار، وتجده في شاشة الإشعارات.

## أخطاء شائعة
| الرسالة | السبب والحل |
|---|---|
| `PERMISSION_DENIED` | لم تُنشر القواعد (الخطوة 6) أو لم يُفعَّل Anonymous Auth |
| `No Firebase App` | لم يُنفَّذ `flutterfire configure` أو لم يُعاد تشغيل التطبيق كاملاً |
| فشل البناء بخصوص minSdk | اجعل `minSdk = 23` (الخطوة 4) |
| لا يصل الإشعار | لم تُنشر الدالة (خطة Blaze) أو لم يُسمح بالإشعارات في الهاتف |
| الدخول يفشل بحساب موجود | تأكد أن Email/Password مفعّل في Authentication |

## ملاحظات
- أضف البيانات من التطبيق نفسه (التسجيل ثم إضافة الأصناف)، فالقواعد تسمح للصيدلية فقط بإضافة أصنافها.
- لا ترفع إلى GitHub أي مفتاح حساب خدمة (service account).
