# multi_store_push_update

Android in-app store updates (Huawei AppGallery or Google Play) and a single Dart push API (FCM or HMS).

Requires Flutter >=3.50.0 and Dart ^3.14.0.

Call `Firebase.initializeApp` in the host first. This plugin does not initialize Firebase. `requestPermission()` uses `FirebaseMessaging.requestPermission` for both FCM and HMS. `firebase_messaging` ^17.1.0 requires `firebase_core` ^5.1.0. Use `firebase_core` 5.2.0 with the matching FlutterFire plugins when the host is dropping the Kotlin Gradle plugin.

There is no Swift in this plugin. iOS push is Firebase from Dart; the host still configures Firebase iOS (GoogleService-Info.plist, APNs, capabilities).

## Push

```dart
import 'package:multi_store_push_update/multi_store_push_update.dart';

final push = await AppPush.init();
await push.requestPermission();
final token = await push.getToken();
final isHuawei = push.isHuawei;
push.onTokenChanged.listen((token) {});
push.onForegroundMessage.listen((message) {});
final initial = await push.getInitialMessage();
push.onMessageOpenedApp.listen((message) {});
```

Call `AppPush.init()` and attach listeners before you need events. Callbacks that arrive before Dart registers the Flutter API are dropped.

The Android `huawei` flavor uses HMS and returns `true` from `isHuawei`. The Android `play` flavor and iOS use FCM.

`onTokenChanged`: token refresh only. `getToken` does not emit on this stream. HMS auto-init is on. `getToken` reads the HMS cache; if that is empty it waits for `onNewToken`. A later `onNewToken` with the same string as `getToken` is not emitted.

`onForegroundMessage`: app is open. This plugin does not show a notification. The host draws it (for example with `flutter_local_notifications`).

`getInitialMessage()`: tray tap that launched a terminated app. Consumed once. FCM uses `firebase_messaging`. HMS reads the launch Activity extras (`_push_msgid` / `_push_cmd_type` / `_push_notifyid`). Recents (`FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY`) is ignored.

`onMessageOpenedApp`: tray tap while the process is already alive (Android `onNewIntent` / FCM `onMessageOpenedApp`). Not `FirebaseMessaging.onBackgroundMessage`. Do not fold `getInitialMessage` into this stream.

Huawei notification messages in the foreground only reach `onForegroundMessage` if the **send** payload sets `android.notification.foreground_show` to `false`. This plugin cannot set that flag. Do not call `turnOffPush` for this.

Host owns notification channels. Do not declare a second `HmsMessageService` / `MESSAGING_EVENT` service.

Huawei send payload for foreground Dart delivery:

```json
"android": { "notification": { "foreground_show": false } }
```

## Store update

```dart
import 'package:multi_store_push_update/multi_store_push_update.dart';

UpgradeAlert(
  upgrader: AppUpgrader(
    appGalleryListingUrl: 'https://appgallery.huawei.com/app/CXXXX',
    onStoreUpdateException: (exception, installedVersion) => null,
  ),
  child: child,
)
```

`UpgradeAlert` and `UpgradeCard` come from `upgrader` 14 and build with `material_ui` and `cupertino_ui`. Import the host `MaterialApp` or `CupertinoApp` from those packages (`dart fix --apply --code=migrate_design_widgets`). Until that import change, set `localizationsDelegates: GlobalMaterialLocalizations.delegates` from `package:material_ui/material.dart` on the existing `MaterialApp`. Otherwise the dialog fails with "No MaterialLocalizations found".

Pass the AppGallery listing URL. Play uses the package name.

`onStoreUpdateException`: report the error, then return `null` for Play (`UpgraderPlayStore.getVersionInfo`) or return an `UpgraderVersionInfo`. On Play, `onStoreUpdateException` is called with `PlatformException` code `missing_implementation`. Exclude that code from analytics.

## Android setup

The plugin selects its Android implementation at build time. Configure the `store` flavor in the consuming app's `android/app/build.gradle.kts`.

### Google Play and Huawei AppGallery

```kotlin
android {
    flavorDimensions += "store"
    productFlavors {
        create("play") {
            dimension = "store"
            isDefault = true
        }
        create("huawei") {
            dimension = "store"
        }
    }
}
```

```bash
flutter build appbundle --flavor play --release
flutter build appbundle --flavor huawei --release
```

### Google Play only

An app without product flavors can select Play in its default configuration. Play requires Firebase configuration.

```kotlin
android {
    defaultConfig {
        missingDimensionStrategy("store", "play")
    }
}
```

```bash
flutter build appbundle --release
```

### Huawei AppGallery only

```kotlin
android {
    defaultConfig {
        missingDimensionStrategy("store", "huawei")
    }
}
```

Build with `flutter build appbundle --release` after configuring Huawei services.

### Huawei services

Use your app's own `agconnect-services.json`. In a dual-store app with the configuration above, place it in `android/app/src/huawei/`. In an unflavored Huawei-only app, place it in `android/app/`. Keep Firebase initialization for notification permissions and pass your AppGallery listing URL to `AppUpgrader`.

Add the Huawei Maven repository and AGConnect Gradle plugin to `android/build.gradle.kts`:

```kotlin
buildscript {
    repositories {
        google()
        mavenCentral()
        maven("https://developer.huawei.com/repo/")
    }
    dependencies {
        classpath("com.android.tools.build:gradle:<same version as settings.gradle.kts>")
        classpath("com.huawei.agconnect:agcp:1.9.6.300")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
        maven("https://developer.huawei.com/repo/")
    }
}
```

Add `id("com.huawei.agconnect")` to the existing `plugins` block in `android/app/build.gradle.kts`. The Huawei plugin variant supplies AGConnect Core, Push Kit, and AppGallery update SDK dependencies and registers the push service. To configure a default Huawei push notification icon, set `com.huawei.messaging.default_notification_icon` in your Huawei app manifest.

### Existing flavor names

If your app uses the `store` dimension with different names, use `matchingFallbacks`.

```kotlin
android {
    flavorDimensions += "store"
    productFlavors {
        create("google") {
            dimension = "store"
            matchingFallbacks += listOf("play")
        }
        create("appgallery") {
            dimension = "store"
            matchingFallbacks += listOf("huawei")
        }
    }
}
```

If your app uses a differently named dimension, choose the plugin's `store` flavor for each app flavor.

```kotlin
android {
    flavorDimensions += "distribution"
    productFlavors {
        create("google") {
            dimension = "distribution"
            missingDimensionStrategy("store", "play")
        }
        create("appgallery") {
            dimension = "distribution"
            missingDimensionStrategy("store", "huawei")
        }
    }
}
```

### Migrate from version 2

1. Upgrade to version 3 and select the Android plugin flavor using the configuration above.
2. Remove app-level declarations of `com.huawei.agconnect:agconnect-core`, `com.huawei.hms:push`, and `com.huawei.hms:appservice` unless your app's native code independently requires them.
3. Keep the Huawei application configuration in the host app. In dual-store apps, move Huawei notification icon metadata to the Huawei manifest.
4. Remove R8 warning workarounds added for version 2's shared Android implementation.
5. Build and verify each supported release flavor. Continue calling the existing Dart API.
