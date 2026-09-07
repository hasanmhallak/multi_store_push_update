import 'package:flutter/foundation.dart';
import 'package:multi_store_push_update/src/models.dart';

/// Abstraction over Firebase Messaging so HMS paths never touch FCM.
abstract class FcmGateway {
  /// Requests notification permission.
  Future<PushPermissionStatus> requestPermission();

  /// Reads the current notification permission.
  Future<PushPermissionStatus> getPermissionStatus();

  /// Returns the FCM token, or null when unavailable.
  Future<String?> getToken();

  /// Token refresh events.
  Stream<String> get onTokenRefresh;

  /// Foreground data/notification events.
  Stream<PushMessage> get onForegroundMessage;

  /// Notification open events while the app is running.
  Stream<PushMessage> get onNotificationOpen;

  /// Cold-start notification, one-shot.
  Future<PushMessage?> getInitialMessage();
}

/// No-op gateway used when FCM must not be initialized (HMS Android).
final class DisabledFcmGateway implements FcmGateway {
  /// Creates a gateway that never calls Firebase.
  const DisabledFcmGateway();

  @override
  Future<PushPermissionStatus> requestPermission() async =>
      PushPermissionStatus.denied;

  @override
  Future<PushPermissionStatus> getPermissionStatus() async =>
      PushPermissionStatus.denied;

  @override
  Future<String?> getToken() async => null;

  @override
  Stream<String> get onTokenRefresh => const Stream<String>.empty();

  @override
  Stream<PushMessage> get onForegroundMessage =>
      const Stream<PushMessage>.empty();

  @override
  Stream<PushMessage> get onNotificationOpen =>
      const Stream<PushMessage>.empty();

  @override
  Future<PushMessage?> getInitialMessage() async => null;
}

/// Logs an operation without including tokens or unrestricted payloads.
void logPlugin(String message) {
  debugPrint('multi_store_push_update: $message');
}
