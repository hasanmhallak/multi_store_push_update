import 'package:flutter/foundation.dart';
import 'package:multi_store_push_update/src/errors.dart';
import 'package:multi_store_push_update/src/messages.g.dart';
import 'package:multi_store_push_update/src/models.dart';
import 'package:multi_store_push_update/src/native_host.dart';

/// Resolves the compiled provider without inspecting Play Services or appFlavor.
Future<PushProvider> resolveCompiledProvider({
  required NativeHost nativeHost,
  TargetPlatform? platform,
  bool isWeb = false,
}) async {
  if (isWeb) {
    throw const PushException(
      code: PluginErrorCode.unsupportedPlatform,
      message: 'Web is not supported.',
    );
  }
  final TargetPlatform resolved = platform ?? defaultTargetPlatform;
  if (resolved == TargetPlatform.iOS) {
    return PushProvider.fcm;
  }
  if (resolved != TargetPlatform.android) {
    throw const PushException(
      code: PluginErrorCode.unsupportedPlatform,
      message: 'Only Android and iOS are supported.',
    );
  }
  final NativePushProvider native = await nativeHost.getCompiledProvider();
  return switch (native) {
    NativePushProvider.fcm => PushProvider.fcm,
    NativePushProvider.hms => PushProvider.hms,
  };
}

/// Maps native permission status to the public enum.
PushPermissionStatus permissionFromNative(NativePermissionStatus status) {
  return switch (status) {
    NativePermissionStatus.granted => PushPermissionStatus.granted,
    NativePermissionStatus.denied => PushPermissionStatus.denied,
    NativePermissionStatus.notDetermined => PushPermissionStatus.notDetermined,
    NativePermissionStatus.provisional => PushPermissionStatus.provisional,
  };
}
