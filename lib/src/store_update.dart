import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:multi_store_push_update/src/errors.dart';
import 'package:multi_store_push_update/src/mapping.dart';
import 'package:multi_store_push_update/src/messages.g.dart';
import 'package:multi_store_push_update/src/models.dart';
import 'package:multi_store_push_update/src/native_host.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:upgrader/upgrader.dart';
import 'package:version/version.dart';

/// Looks up store versions using the compiled provider.
final class StoreUpdateService {
  /// Creates a store-update service.
  StoreUpdateService({
    required this.nativeHost,
    this.appGalleryListingUrl,
    this.platform,
    UpgraderStore? playStore,
    UpgraderStore? appStore,
    Future<PackageInfo> Function()? packageInfoReader,
  }) : _playStore = playStore ?? UpgraderPlayStore(),
       _appStore = appStore ?? UpgraderAppStore(),
       _packageInfoReader = packageInfoReader ?? PackageInfo.fromPlatform;

  /// Native host used for HMS store lookup.
  final NativeHost nativeHost;
  final UpgraderStore _playStore;
  final UpgraderStore _appStore;
  final Future<PackageInfo> Function() _packageInfoReader;

  /// Host-configured AppGallery listing URL. Unused on Play / iOS.
  final Uri? appGalleryListingUrl;

  /// Overridable platform for tests.
  final TargetPlatform? platform;

  /// Returns store version info, or null when no upgrade payload is available.
  Future<StoreVersionInfo?> checkForUpdate({
    required Version installedVersion,
    required PushProvider provider,
    String? country,
    String? language,
    UpgraderState? playState,
  }) async {
    final TargetPlatform resolved = platform ?? defaultTargetPlatform;
    if (resolved == TargetPlatform.iOS) {
      return _fromUpgraderStore(
        store: _appStore,
        installedVersion: installedVersion,
        country: country,
        language: language,
        existingState: playState,
      );
    }
    if (resolved != TargetPlatform.android) {
      throw const StoreUpdateException(
        code: PluginErrorCode.unsupportedPlatform,
        message: 'Store update lookup is only supported on Android and iOS.',
      );
    }
    if (provider == PushProvider.hms) {
      return _checkHuawei(installedVersion: installedVersion);
    }
    return _fromUpgraderStore(
      store: _playStore,
      installedVersion: installedVersion,
      country: country,
      language: language,
      existingState: playState,
    );
  }

  Future<StoreVersionInfo?> _checkHuawei({
    required Version installedVersion,
  }) async {
    try {
      final NativeStoreUpdateInfo? native = await nativeHost.checkForUpdate();
      if (native == null) {
        return null;
      }
      return storeVersionFromNative(
        info: native,
        installedVersion: installedVersion,
        listingUrl: appGalleryListingUrl,
      );
    } on PlatformException catch (error) {
      throw StoreUpdateException(
        code: PluginException.codeFromName(error.code),
        message: error.message ?? 'Huawei store update lookup failed.',
      );
    }
  }

  Future<StoreVersionInfo?> _fromUpgraderStore({
    required UpgraderStore store,
    required Version installedVersion,
    required String? country,
    required String? language,
    UpgraderState? existingState,
  }) async {
    final UpgraderState state =
        existingState ??
        UpgraderState(
          client: http.Client(),
          upgraderOS: UpgraderOS(),
          packageInfo: await _packageInfoReader(),
        );
    final UpgraderVersionInfo info = await store.getVersionInfo(
      state: state,
      installedVersion: installedVersion,
      country: country,
      language: language,
    );
    final Version? storeVersion = info.appStoreVersion;
    if (storeVersion == null) {
      return null;
    }
    return StoreVersionInfo(
      listingUrl: Uri.tryParse(info.appStoreListingURL ?? ''),
      storeVersion: storeVersion,
      installedVersion: info.installedVersion ?? installedVersion,
      releaseNotes: info.releaseNotes ?? '',
      isCriticalUpdate: info.isCriticalUpdate ?? false,
      minAppVersion: info.minAppVersion,
    );
  }
}

/// [UpgraderStore] adapter for host `UpgraderStoreController.onAndroid`.
final class MultiStoreUpgraderStore extends UpgraderStore {
  /// Creates an adapter that delegates to [checkForUpdate].
  MultiStoreUpgraderStore({
    required this.checkForUpdate,
    this.appGalleryListingUrl,
  });

  /// Performs the provider-specific lookup.
  final Future<StoreVersionInfo?> Function({
    required Version installedVersion,
    required UpgraderState state,
    String? country,
    String? language,
  })
  checkForUpdate;

  /// Optional AppGallery listing URL for HMS lookups.
  final Uri? appGalleryListingUrl;

  @override
  Future<UpgraderVersionInfo> getVersionInfo({
    required UpgraderState state,
    required Version installedVersion,
    required String? country,
    required String? language,
  }) async {
    final StoreVersionInfo? info = await checkForUpdate(
      installedVersion: installedVersion,
      state: state,
      country: country,
      language: language,
    );
    if (info == null) {
      return UpgraderVersionInfo(installedVersion: installedVersion);
    }
    return UpgraderVersionInfo(
      appStoreListingURL: info.listingUrl?.toString(),
      appStoreVersion: info.storeVersion,
      installedVersion: info.installedVersion,
      isCriticalUpdate: info.isCriticalUpdate,
      minAppVersion: info.minAppVersion,
      releaseNotes: info.releaseNotes,
    );
  }
}
