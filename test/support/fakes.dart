import 'package:flutter/foundation.dart';
import 'package:multi_store_push_update/multi_store_push_update.dart';
import 'package:multi_store_push_update/src/fcm_gateway.dart';
import 'package:multi_store_push_update/src/messages.g.dart';
import 'package:multi_store_push_update/src/native_host.dart';
import 'package:upgrader/upgrader.dart';
import 'package:version/version.dart';

final class FakeNativeHost implements NativeHost {
  FakeNativeHost({
    this.provider = NativePushProvider.fcm,
    this.update,
    this.permission = NativePermissionStatus.granted,
    this.token,
    this.initial,
    this.updateError,
  });

  NativePushProvider provider;
  NativeStoreUpdateInfo? update;
  NativePermissionStatus permission;
  String? token;
  NativePushMessage? initial;
  Exception? updateError;
  int consumeInitialCount = 0;

  @override
  Future<NativePushProvider> getCompiledProvider() async => provider;

  @override
  Future<NativeStoreUpdateInfo?> checkForUpdate() async {
    final Exception? error = updateError;
    if (error != null) {
      throw error;
    }
    return update;
  }

  @override
  Future<NativePermissionStatus> requestPushPermission() async => permission;

  @override
  Future<NativePermissionStatus> getPushPermissionStatus() async => permission;

  @override
  Future<String?> getHmsToken() async => token;

  @override
  Future<NativePushMessage?> consumeInitialNotification() async {
    consumeInitialCount += 1;
    return initial;
  }
}

final class FakeFcmGateway implements FcmGateway {
  FakeFcmGateway({
    this.permission = PushPermissionStatus.granted,
    this.token,
    this.initial,
  });

  PushPermissionStatus permission;
  String? token;
  PushMessage? initial;
  bool getTokenCalled = false;

  @override
  Future<PushPermissionStatus> requestPermission() async => permission;

  @override
  Future<PushPermissionStatus> getPermissionStatus() async => permission;

  @override
  Future<String?> getToken() async {
    getTokenCalled = true;
    return token;
  }

  @override
  Stream<String> get onTokenRefresh => const Stream<String>.empty();

  @override
  Stream<PushMessage> get onForegroundMessage =>
      const Stream<PushMessage>.empty();

  @override
  Stream<PushMessage> get onNotificationOpen =>
      const Stream<PushMessage>.empty();

  @override
  Future<PushMessage?> getInitialMessage() async => initial;
}

final class FakeUpgraderStore extends UpgraderStore {
  FakeUpgraderStore(this.info);

  final UpgraderVersionInfo info;

  @override
  Future<UpgraderVersionInfo> getVersionInfo({
    required UpgraderState state,
    required Version installedVersion,
    required String? country,
    required String? language,
  }) async {
    return info;
  }
}

MultiStorePushUpdate buildPlugin({
  NativePushProvider provider = NativePushProvider.fcm,
  TargetPlatform platform = TargetPlatform.android,
  FcmGateway? fcmGateway,
  FakeNativeHost? nativeHost,
  Uri? listingUrl,
}) {
  return MultiStorePushUpdate(
    appGalleryListingUrl: listingUrl,
    nativeHost: nativeHost ?? FakeNativeHost(provider: provider),
    fcmGateway: fcmGateway ?? FakeFcmGateway(),
    platform: platform,
  );
}
