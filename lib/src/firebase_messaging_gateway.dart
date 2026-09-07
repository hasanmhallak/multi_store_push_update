import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:multi_store_push_update/src/fcm_gateway.dart';
import 'package:multi_store_push_update/src/mapping.dart';
import 'package:multi_store_push_update/src/models.dart';

/// Firebase Messaging adapter. Must not be constructed on the HMS Android path.
final class FirebaseMessagingGateway implements FcmGateway {
  /// Creates a gateway around [FirebaseMessaging.instance].
  FirebaseMessagingGateway({FirebaseMessaging? messaging})
    : _messaging = messaging ?? FirebaseMessaging.instance;

  final FirebaseMessaging _messaging;

  @override
  Future<PushPermissionStatus> requestPermission() async {
    final NotificationSettings settings = await _messaging.requestPermission();
    return _statusFromAuthorization(settings.authorizationStatus);
  }

  @override
  Future<PushPermissionStatus> getPermissionStatus() async {
    final NotificationSettings settings = await _messaging
        .getNotificationSettings();
    return _statusFromAuthorization(settings.authorizationStatus);
  }

  @override
  Future<String?> getToken() async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final String? apnsToken = await _waitForApnsToken();
      if (apnsToken == null) {
        logPlugin('APNs token unavailable; skipping FCM getToken');
        return null;
      }
    }
    final String? token = await _messaging.getToken();
    if (token == null || token.isEmpty) {
      return null;
    }
    return token;
  }

  @override
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  @override
  Stream<PushMessage> get onForegroundMessage =>
      FirebaseMessaging.onMessage.map(_fromRemoteMessage);

  @override
  Stream<PushMessage> get onNotificationOpen =>
      FirebaseMessaging.onMessageOpenedApp.map(_fromRemoteMessage);

  @override
  Future<PushMessage?> getInitialMessage() async {
    final RemoteMessage? message = await _messaging.getInitialMessage();
    if (message == null) {
      return null;
    }
    return _fromRemoteMessage(message);
  }

  Future<String?> _waitForApnsToken() async {
    for (int attempt = 0; attempt < 10; attempt++) {
      final String? token = await _messaging.getAPNSToken();
      if (token != null && token.isNotEmpty) {
        return token;
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    return null;
  }
}

PushPermissionStatus _statusFromAuthorization(AuthorizationStatus status) {
  return switch (status) {
    AuthorizationStatus.authorized => PushPermissionStatus.granted,
    AuthorizationStatus.denied => PushPermissionStatus.denied,
    AuthorizationStatus.deniedPermanently => PushPermissionStatus.denied,
    AuthorizationStatus.notDetermined => PushPermissionStatus.notDetermined,
    AuthorizationStatus.provisional => PushPermissionStatus.provisional,
  };
}

PushMessage _fromRemoteMessage(RemoteMessage message) {
  final Map<String, String> data = Map<String, String>.from(message.data);
  return PushMessage(
    id: message.messageId ?? data['id'] ?? data['messageId'],
    data: data,
    title: message.notification?.title,
    body: message.notification?.body,
    clickUri: parseClickUri(data),
  );
}
