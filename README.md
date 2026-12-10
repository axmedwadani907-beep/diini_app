# JABRA ISLAMIC APP (v2.1)

Modular Flutter application featuring:
1. **Full Quran Reading** — All 114 Surahs offline index, search, Uthmani Arabic script + Somali translation (`so.abduh`) via AlQuran Cloud API with local offline caching, font-size control, and last-read bookmark.
2. **Adan / Prayer Times** — Accurate offline astronomical calculation (`adhan` package) with Somali & global city presets (Mogadishu default), live next-prayer countdown, and calculation method selector.
3. **Adkaar Sabax & Masaa** — Authentic Morning & Evening Adhkar with Arabic text, Somali transliteration & meaning, and daily tap-to-count progress.
4. **Notifications** — Scheduled daily local notifications for all 5 prayers, Morning Adhkar (05:30), Evening Adhkar (17:30), and the 90-Day Challenge reminder (20:00).
5. **Completed Core Features** — Digital Tasbiix (`RingPainter` + target ring + daily counter), Categorized Ducooyin, Hijri Calendar + Islamic Events, 90-Day Challenge with streak tracking, and Settings.

## Setup Instructions

1. Create a fresh Flutter project or copy `lib/` and `pubspec.yaml` into your existing project:
   ```bash
   flutter pub get
   ```

2. **Android Notification Setup** (`android/app/build.gradle`):
   Enable core library desugaring for `flutter_local_notifications`:
   ```gradle
   android {
       compileOptions {
           coreLibraryDesugaringEnabled true
           sourceCompatibility JavaVersion.VERSION_1_8
           targetCompatibility JavaVersion.VERSION_1_8
       }
   }
   dependencies {
       coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.0.4'
   }
   ```
   And in `android/app/src/main/AndroidManifest.xml`, add:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
   <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
   <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
   ```

3. Run the app:
   ```bash
   flutter run
   ```
