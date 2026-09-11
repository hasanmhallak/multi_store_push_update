import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:multi_store_push_update/src/notification/notification_permission_mixin.dart';
import 'package:multi_store_push_update/src/notification/push_message_model.dart';

import 'fcm_push.dart';
import 'hms_push.dart';

abstract class AppPush with RequestNotificationPermission {
  static AppPush? _instance;

  static Future<AppPush> init() async {
    final existing = _instance;
    if (existing != null) {
      return existing;
    }
    final created = await _create();
    _instance = created;
    return created;
  }

  static Future<AppPush> _create() async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return FcmPush();
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      final hms = await HmsPush.create();
      if (hms != null) {
        return hms;
      }
    }
    return FcmPush();
  }

  Future<String?> getToken();

  Stream<String> get onTokenChanged;

  Stream<PushMessage> get onForegroundMessage;

  Future<PushMessage?> getInitialMessage();

  Stream<PushMessage> get onBackgroundMessage;

  bool get isHuawei;
}
