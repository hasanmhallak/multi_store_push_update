import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/notification/push_api.g.dart',
    dartOptions: DartOptions(),
    kotlinOut: 'android/src/main/kotlin/com/hmh/multi_store_push_update/notification/host/PushApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.hmh.multi_store_push_update.notification.host'),
    dartPackageName: 'multi_store_push_update',
  ),
)
class NativePushMessage {
  NativePushMessage({this.title, this.body, this.data});

  String? title;
  String? body;
  Map<String?, String?>? data;
}

@HostApi()
abstract class PushHostApi {
  bool hasHmsPush();

  @asyncCallback
  String? getToken();

  NativePushMessage? getInitialMessage();
}

@FlutterApi()
abstract class PushFlutterApi {
  void onNativeTokenChanged(String token);
  void onNativeForegroundMessage(NativePushMessage message);
  void onNativeBackgroundMessage(NativePushMessage message);
}
