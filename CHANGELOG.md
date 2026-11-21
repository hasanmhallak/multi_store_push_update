## 1.0.0

- Require Flutter >=3.50.0 and Dart ^3.14.0.
- Raise `firebase_messaging` to ^17.1.0 so a host can resolve `firebase_core` 5.2.0.
- Raise `upgrader` to ^14.0.0 so a host can resolve `package_info_plus` 10.x. `UpgradeAlert` and `UpgradeCard` read localizations from `material_ui` and `cupertino_ui`.
- Remove the Android Gradle Plugin and Kotlin Gradle plugin from this plugin's `buildscript` classpath. Kotlin compilation uses the `kotlin { compilerOptions }` block.
- Raise `compileSdk` to 37.
- Raise `pigeon` to ^30.0.4.

## 0.0.1

- Android-only store update via `AppUpgrader` (Huawei AppGallery when HMS is on the classpath, otherwise Play).
