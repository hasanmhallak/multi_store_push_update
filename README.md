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

On Android, HMS is used when the host has `com.huawei.hms:push` on the classpath (`HmsMessaging`). Otherwise FCM. The device having GMS does not decide. `isHuawei` is `true` only on that HMS path.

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
