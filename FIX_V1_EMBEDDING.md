# إصلاح مشكلة Android v1 Embedding

## الخطوات المطلوبة:

### 1. تنظيف المشروع بالكامل:
```bash
flutter clean
cd android
./gradlew clean
cd ..
```

### 2. حذف مجلدات Build:
```bash
# حذف مجلدات build
rm -rf build/
rm -rf android/app/build/
rm -rf android/.gradle/
rm -rf android/build/
```

### 3. إعادة بناء المشروع:
```bash
flutter pub get
flutter run
```

## الملفات المهمة (يجب أن تكون بهذا الشكل):

### MainActivity.kt
```kotlin
package com.infinitybrands.app

import io.flutter.embedding.android.FlutterActivity

class MainActivity: FlutterActivity()
```

### AndroidManifest.xml
- يجب أن يستخدم `com.infinitybrands.app.MainActivity` (اسم كامل)
- لا يجب أن يحتوي على `android:name="${applicationName}"`
- يجب أن يحتوي على `io.flutter.embedding.android.NormalTheme`

## ملاحظات:
- جميع الملفات الآن تستخدم v2 embedding
- MainActivity يستخدم FlutterActivity (v2)
- لا توجد إشارات إلى v1 embedding
