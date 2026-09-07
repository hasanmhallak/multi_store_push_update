import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/messages.g.dart',
    dartOptions: DartOptions(),
    dartPackageName: 'multi_store_push_update',
    kotlinOut:
        'android/src/main/kotlin/com/hmh/multi_store_push_update/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.hmh.multi_store_push_update'),
  ),
)
enum NativePushProvider { fcm, hms }

enum NativePermissionStatus { granted, denied, notDetermined, provisional }

class NativePushMessage {
  NativePushMessage({this.id, this.data, this.title, this.body, this.clickUri});

  String? id;
  Map<String, String>? data;
  String? title;
  String? body;
  String? clickUri;
}

class NativeStoreUpdateInfo {
  NativeStoreUpdateInfo({
    this.versionName,
    this.releaseNotes,
    this.isCriticalUpdate,
  });

  String? versionName;
  String? releaseNotes;
  bool? isCriticalUpdate;
}

@HostApi()
abstract class NativeHostApi {
  NativePushProvider getCompiledProvider();

  @asyncCallback
  NativeStoreUpdateInfo? checkForUpdate();

  @asyncCallback
  NativePermissionStatus requestPushPermission();

  NativePermissionStatus getPushPermissionStatus();

  @asyncCallback
  String? getHmsToken();

  NativePushMessage? consumeInitialNotification();
}

@FlutterApi()
abstract class NativeFlutterApi {
  void onHmsToken(String token);

  void onHmsForegroundMessage(NativePushMessage message);

  void onHmsNotificationOpened(NativePushMessage message);
}
