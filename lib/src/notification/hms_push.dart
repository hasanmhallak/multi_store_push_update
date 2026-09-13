import 'dart:async';

import 'package:multi_store_push_update/src/notification/push_api.g.dart';
import 'package:multi_store_push_update/src/notification/push_message_model.dart';

import 'app_push.dart';

final class HmsPush extends AppPush implements PushFlutterApi {
  HmsPush._({PushHostApi? hostApi}) : _hostApi = hostApi ?? PushHostApi() {
    PushFlutterApi.setUp(this);
  }

  static Future<HmsPush?> create({PushHostApi? hostApi}) async {
    final api = hostApi ?? PushHostApi();
    if (!await api.hasHmsPush()) {
      return null;
    }
    return HmsPush._(hostApi: api);
  }

  final PushHostApi _hostApi;
  final StreamController<String> _tokens = StreamController<String>.broadcast();
  final StreamController<PushMessage> _foreground = StreamController<PushMessage>.broadcast();
  final StreamController<PushMessage> _messageOpenedApp = StreamController<PushMessage>.broadcast();

  @override
  final bool isHuawei = true;

  @override
  Future<String?> getToken() => _hostApi.getToken();

  @override
  Stream<String> get onTokenChanged => _tokens.stream;

  @override
  Stream<PushMessage> get onForegroundMessage => _foreground.stream;

  @override
  Future<PushMessage?> getInitialMessage() async {
    final opened = await _hostApi.getInitialMessage();
    if (opened == null) {
      return null;
    }
    return _pushMessageFromNative(opened);
  }

  @override
  Stream<PushMessage> get onMessageOpenedApp => _messageOpenedApp.stream;

  @override
  void onNativeTokenChanged(String token) {
    _tokens.add(token);
  }

  @override
  void onNativeForegroundMessage(NativePushMessage message) {
    _foreground.add(_pushMessageFromNative(message));
  }

  @override
  void onNativeMessageOpenedApp(NativePushMessage message) {
    _messageOpenedApp.add(_pushMessageFromNative(message));
  }
}

PushMessage _pushMessageFromNative(NativePushMessage message) {
  final data = <String, String>{};
  message.data?.forEach((key, value) {
    if (key != null && value != null) {
      data[key] = value;
    }
  });
  return PushMessage(title: message.title, body: message.body, data: data);
}
