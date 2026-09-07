import 'package:multi_store_push_update/src/messages.g.dart';

/// Testable wrapper around the generated Pigeon host API.
abstract class NativeHost {
  /// Returns the compile-time provider.
  Future<NativePushProvider> getCompiledProvider();

  /// HMS store lookup. FCM returns null.
  Future<NativeStoreUpdateInfo?> checkForUpdate();

  /// HMS notification permission request.
  Future<NativePermissionStatus> requestPushPermission();

  /// HMS notification permission status.
  Future<NativePermissionStatus> getPushPermissionStatus();

  /// HMS token. Empty becomes null.
  Future<String?> getHmsToken();

  /// One-shot cold-start notification.
  Future<NativePushMessage?> consumeInitialNotification();
}

/// Production host that delegates to Pigeon.
final class PigeonNativeHost implements NativeHost {
  /// Creates a host around [api].
  PigeonNativeHost([NativeHostApi? api]) : _api = api ?? NativeHostApi();

  final NativeHostApi _api;

  @override
  Future<NativePushProvider> getCompiledProvider() =>
      _api.getCompiledProvider();

  @override
  Future<NativeStoreUpdateInfo?> checkForUpdate() => _api.checkForUpdate();

  @override
  Future<NativePermissionStatus> requestPushPermission() =>
      _api.requestPushPermission();

  @override
  Future<NativePermissionStatus> getPushPermissionStatus() =>
      _api.getPushPermissionStatus();

  @override
  Future<String?> getHmsToken() => _api.getHmsToken();

  @override
  Future<NativePushMessage?> consumeInitialNotification() =>
      _api.consumeInitialNotification();
}
