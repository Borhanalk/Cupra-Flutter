# إصلاح مشكلة Gradle Wrapper

## المشكلة:
```
Error: Could not find or load main class org.gradle.wrapper.GradleWrapperMain
```

## الحل:

### الطريقة 1: استخدام Flutter لإنشاء الملفات
```bash
flutter clean
cd android
flutter pub get
cd ..
flutter run
```

### الطريقة 2: تنزيل gradle-wrapper.jar يدوياً
1. افتح المتصفح واذهب إلى: https://raw.githubusercontent.com/gradle/gradle/v8.3.0/gradle/wrapper/gradle-wrapper.jar
2. احفظ الملف باسم `gradle-wrapper.jar` في المجلد: `android/gradle/wrapper/`

### الطريقة 3: استخدام Gradle لإنشاء Wrapper
```bash
cd android
gradle wrapper --gradle-version 8.3
cd ..
```

### الطريقة 4: نسخ من مشروع Flutter آخر
انسخ ملف `gradle-wrapper.jar` من مشروع Flutter آخر يعمل إلى `android/gradle/wrapper/`

## بعد إصلاح المشكلة:
```bash
flutter clean
flutter pub get
flutter run
```
