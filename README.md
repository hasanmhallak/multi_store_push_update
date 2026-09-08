# multi_store_push_update

Android in-app store updates. Huawei AppGallery or Google Play.

iOS is not supported. Use Firebase from Dart for push.

## Usage

```dart
import 'package:multi_store_push_update/multi_store_push_update.dart';
import 'package:upgrader/upgrader.dart';

UpgradeAlert(
  upgrader: AppUpgrader(
    appGalleryListingUrl: 'https://appgallery.huawei.com/app/CXXXX',
    onStoreUpdateException: (exception, installedVersion) => null,
  ),
  child: child,
)
```

Pass the AppGallery listing URL. Play uses the package name.

`onStoreUpdateException`: report the error, then return `null` for Play (`UpgraderPlayStore.getVersionInfo`) or return an `UpgraderVersionInfo`. On Play, `onStoreUpdateException` is called with `PlatformException` code `missing_implementation`. Exclude that code from analytics.

## Google Play

Do not add the Huawei Maven repo, `agcp`, or HMS `implementation` lines.

## Huawei AppGallery

Copy `agconnect-services.json` into `android/app/`.

### `android/build.gradle.kts`

```kotlin
buildscript {
    repositories {
        google()
        mavenCentral()
        maven("https://developer.huawei.com/repo/")
    }
    dependencies {
        // AGC is not on the Plugin Portal. The plugin JAR is resolved from this
        // buildscript classpath; id("com.huawei.agconnect") in the app module turns it on.
        // classpath is not packaged into the Play AAB.
        classpath("com.android.tools.build:gradle:<same version as settings.gradle.kts>")
        classpath("com.huawei.agconnect:agcp:1.9.6.300")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
        // allprojects Huawei Maven is not for agcp. It is for implementation
        // artifacts (appservice / agconnect-core).
        maven("https://developer.huawei.com/repo/")
    }
}
```

### `android/app/build.gradle.kts`

```kotlin
plugins {
    ...
    id("com.huawei.agconnect")
}

dependencies {
    implementation("com.huawei.agconnect:agconnect-core:1.9.6.300")
    implementation("com.huawei.hms:push:6.13.0.301")
    implementation("com.huawei.hms:appservice:6.14.0.301")
}
```
