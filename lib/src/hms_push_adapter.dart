import 'dart:async';

import 'package:flutter/services.dart';
import 'package:multi_store_push_update/src/errors.dart';
import 'package:multi_store_push_update/src/fcm_gateway.dart';
import 'package:multi_store_push_update/src/mapping.dart';
import 'package:multi_store_push_update/src/messages.g.dart';
import 'package:multi_store_push_update/src/models.dart';
import 'package:multi_store_push_update/src/native_host.dart';
import 'package:multi_store_push_update/src/provider_selection.dart';

/// HMS Dart adapter: public streams stay here; native events arrive via Pigeon.
final class HmsPushAdapter implements NativeFlutterApi {
  /// Creates an HMS adapter around [nativeHost].
  HmsPushAdapter({required this.nativeHost});

  /// Native host used for HMS calls.
  final NativeHost nativeHost;
  final StreamController<PushToken> _tokenController =
      StreamController<PushToken>.broadcast();
  final StreamController<PushMessage> _foregroundController =
      StreamController<PushMessage>.broadcast();
  final StreamController<PushMessage> _openController =
      StreamController<PushMessage>.broadcast();

  String? _lastToken;
  String? _lastOpenFingerprint;
  bool _initialConsumed = false;
  bool _listening = false;

  /// Token refresh stream.
  Stream<PushToken> get onTokenChange => _tokenController.stream;

  /// Foreground message stream.
  Stream<PushMessage> get onForegroundMessage => _foregroundController.stream;

  /// Warm notification-open stream.
  Stream<PushMessage> get onNotificationOpen => _openController.stream;

  /// Registers the Flutter API with the native plugin.
  void startListening() {
    if (_listening) {
      return;
    }
    NativeFlutterApi.setUp(this);
    _listening = true;
  }

  /// Requests notification permission through the attached Activity.
  Future<PushPermissionStatus> requestPermission() async {
    try {
      return permissionFromNative(await nativeHost.requestPushPermission());
    } on PlatformException catch (error) {
      throw PushException(
        code: PluginException.codeFromName(error.code),
        message: error.message ?? 'Failed to request push permission.',
      );
    }
  }

  /// Reads the current native permission status.
  Future<PushPermissionStatus> getPermissionStatus() async {
    try {
      return permissionFromNative(await nativeHost.getPushPermissionStatus());
    } on PlatformException catch (error) {
      throw PushException(
        code: PluginException.codeFromName(error.code),
        message: error.message ?? 'Failed to read push permission.',
      );
    }
  }

  /// Returns the current HMS token, or null when empty.
  Future<PushToken?> getToken() async {
    try {
      final String? token = await nativeHost.getHmsToken();
      if (token == null || token.isEmpty) {
        return null;
      }
      _rememberToken(token);
      return PushToken(provider: PushProvider.hms, value: token);
    } on PlatformException catch (error) {
      throw PushException(
        code: PluginException.codeFromName(error.code),
        message: error.message ?? 'Failed to get HMS token.',
      );
    }
  }

  /// One-shot cold-start notification.
  Future<PushMessage?> getInitialNotification() async {
    if (_initialConsumed) {
      return null;
    }
    _initialConsumed = true;
    try {
      final NativePushMessage? native = await nativeHost
          .consumeInitialNotification();
      if (native == null) {
        return null;
      }
      final PushMessage message = pushMessageFromNative(native);
      _lastOpenFingerprint = _fingerprint(message);
      return message;
    } on PlatformException catch (error) {
      throw PushException(
        code: PluginException.codeFromName(error.code),
        message: error.message ?? 'Failed to read initial notification.',
      );
    }
  }

  @override
  void onHmsToken(String token) {
    if (token.isEmpty) {
      return;
    }
    if (_lastToken == token) {
      return;
    }
    _rememberToken(token);
    _tokenController.add(PushToken(provider: PushProvider.hms, value: token));
  }

  @override
  void onHmsForegroundMessage(NativePushMessage message) {
    _foregroundController.add(pushMessageFromNative(message));
  }

  @override
  void onHmsNotificationOpened(NativePushMessage message) {
    final PushMessage mapped = pushMessageFromNative(message);
    final String fingerprint = _fingerprint(mapped);
    if (fingerprint == _lastOpenFingerprint) {
      return;
    }
    _lastOpenFingerprint = fingerprint;
    _openController.add(mapped);
  }

  /// Tears down listeners and stream controllers.
  Future<void> dispose() async {
    if (_listening) {
      NativeFlutterApi.setUp(null);
      _listening = false;
    }
    await _tokenController.close();
    await _foregroundController.close();
    await _openController.close();
  }

  void _rememberToken(String token) {
    _lastToken = token;
    logPlugin('HMS token persisted');
  }
}

String _fingerprint(PushMessage message) {
  return '${message.id ?? ''}|${message.clickUri ?? ''}|${message.data}';
}
