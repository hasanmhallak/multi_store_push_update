import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:multi_store_push_update/src/notification/push_message_model.dart';

import 'app_push.dart';

final class FcmPush extends AppPush {
  FcmPush({FirebaseMessaging? messaging}) : _messaging = messaging ?? FirebaseMessaging.instance;

  final FirebaseMessaging _messaging;

  @override
  Future<String?> getToken() => _messaging.getToken();

  @override
  Stream<String> get onTokenChanged => _messaging.onTokenRefresh;

  @override
  Stream<PushMessage> get onForegroundMessage => FirebaseMessaging.onMessage.map(_pushMessageFromRemote);

  @override
  Future<PushMessage?> getInitialMessage() async {
    final initial = await _messaging.getInitialMessage();
    if (initial == null) {
      return null;
    }
    return _pushMessageFromRemote(initial);
  }

  @override
  Stream<PushMessage> get onBackgroundMessage => FirebaseMessaging.onMessageOpenedApp.map(_pushMessageFromRemote);

  @override
  final bool isHuawei = false;
}

PushMessage _pushMessageFromRemote(RemoteMessage message) {
  return PushMessage(
    title: message.notification?.title,
    body: message.notification?.body,
    data: Map<String, String>.from(message.data),
  );
}
