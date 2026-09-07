# multi_store_push_update

Typed Flutter plugin with one push API and one store-update API. FCM and Play Store stay on Dart (`firebase_messaging`, `upgrader`). HMS Push and the AppGallery Update SDK compile only into the plugin's `hms` Android variant.

Start private. Consume from a pinned Git tag.

## Public API

```dart
final plugin = MultiStorePushUpdate(
  appGalleryListingUrl: Uri.parse(hostConfiguredUrl), // ignored on Play / iOS
);

final provider = await plugin.compiledProvider(); // iOS => fcm; Android => compiled variant
await plugin.requestPermission();
final token = await plugin.getToken(); // PushToken(provider, value)
plugin.onTokenChange.listen(uploadToBackend);
plugin.onForegroundMessage.listen(handle);
plugin.onNotificationOpen.listen(handle);
final initial = await plugin.getInitialNotification(); // one-shot

final info = await plugin.checkForUpdate(installedVersion: Version.parse('1.2.3'));

Upgrader(
  storeController: UpgraderStoreController(
    onAndroid: () => plugin.createUpgraderStore(
      appGalleryListingUrl: Uri.parse(hostConfiguredUrl),
    ),
  ),
);
```

Do not log tokens or unrestricted payloads. Upload the token at login and again on `onTokenChange`.

Keep product policy in the host. Example: block only major or minor updates, skip in debug:

```dart
class AppUpgrader extends Upgrader {
  AppUpgrader({super.storeController});

  @override
  bool blocked() {
    if (kDebugMode) return false;
    final majorInstalled = int.tryParse(currentInstalledVersion?.split('.').firstOrNull ?? '');
    final majorStore = int.tryParse(currentAppStoreVersion?.split('.').firstOrNull ?? '');
    final minorInstalled = int.tryParse(currentInstalledVersion?.split('.')[1] ?? '');
    final minorStore = int.tryParse(currentAppStoreVersion?.split('.')[1] ?? '');
    if (majorInstalled == null || majorStore == null || minorInstalled == null || minorStore == null) {
      return false;
    }
    return majorStore > majorInstalled || minorStore > minorInstalled;
  }
}
```

## Android flavors

The plugin library uses `pushProvider` flavors `fcm` (default) and `hms`. The host must **not** also declare `pushProvider` unless the flavor names are exactly `fcm` / `hms`.

```kotlin
android {
    defaultConfig {
        missingDimensionStrategy("pushProvider", "fcm")
    }
    flavorDimensions += "store"
    productFlavors {
        create("play") {
            dimension = "store"
            isDefault = true
        }
        create("huawei") {
            dimension = "store"
            missingDimensionStrategy("pushProvider", "hms")
        }
    }
}
```

Add Huawei Maven in the **app** repositories (library repos do not always flow to the app):

`https://developer.huawei.com/repo/`

Host `MainActivity` should use `android:launchMode="singleTop"` so warm notification opens reach `onNewIntent`.

## Host-owned setup

The package does not ship credentials.

**Play / iOS (FCM)**

- Firebase project, `google-services.json` / `GoogleService-Info.plist`
- `Firebase.initializeApp()` before using push on the FCM path
- APNs + `firebase_messaging` iOS setup. The plugin waits for an APNs token before `getToken()` on iOS.
- Notification channels (Android 8+) if you display system notifications. This plugin does not display notifications.

**Huawei**

- AppGallery Connect app, `agconnect-services.json`
- Huawei signing
- AGConnect Gradle plugin and `agconnect-core` (host-owned)
- AppGallery listing URL passed into `MultiStorePushUpdate` / `createUpgraderStore`

Because `firebase_messaging` is a Dart dependency, native Firebase can still land in the Huawei APK. Pick one:

- **A:** Ship Firebase on Huawei and initialize it if you use those plugins directly.
- **B (cleaner APK):** In the Huawei flavor manifest, `tools:node="remove"` `FirebaseInitProvider` and `FirebaseMessagingService`. Play isolation checks still only require HMS to be absent from Play.

The example app uses B for Huawei and also removes `FirebaseInitProvider` so it can launch without `google-services.json`. Production Play hosts must keep Firebase init.

## Version-one boundaries

- No Dart background data-message handlers and no headless Flutter engine. Background data-only messages are dropped.
- No local/foreground notification display. Events only.
- No topics, upstream messages, local scheduling, or analytics.
- Store lookup only. Hosts (or `upgrader` widgets) own prompts. No in-app download/install UI.
- `country` / `language` are used on Play and App Store lookups and ignored on HMS.
- Single Flutter engine. Add-to-app is out of scope.
- iOS store lookup uses `UpgraderAppStore`. `createUpgraderStore` is for `onAndroid`.

## Server payload

- Stable message id (`id` or `messageId`)
- String data map
- Optional click / deep-link in `click`, `deeplink`, or `link` (must be a valid URI)

## Example

```text
flutter run --flavor play
flutter run --flavor huawei
```

Device tests for real FCM/HMS/AppGallery need host credentials and are not a CI gate.

## Checks

```text
dart format .
flutter analyze
flutter test
cd example && flutter build apk --flavor play --debug
cd example && flutter build apk --flavor huawei --debug
cd example/android && ./gradlew :app:assertPlayHasNoHms :app:assertHuaweiHasHms
cd example/android && ./gradlew :multi_store_push_update:testFcmDebugUnitTest :multi_store_push_update:testHmsDebugUnitTest
```

Regenerate Pigeon after editing `pigeons/messages.dart`:

```text
dart run pigeon --input pigeons/messages.dart
```
