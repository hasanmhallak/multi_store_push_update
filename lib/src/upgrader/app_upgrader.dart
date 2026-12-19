import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:upgrader/upgrader.dart';
import 'package:version/version.dart';

import 'store_update_api.g.dart';

/// Return a [UpgraderVersionInfo] to use it. Return `null` to use [UpgraderPlayStore.getVersionInfo].
typedef OnStoreUpdateException = FutureOr<UpgraderVersionInfo?> Function(Object exception, Version installedVersion);

/// Selects the Android store at build time through the plugin's `store` flavor.
/// The `huawei` flavor queries AppGallery. The `play` flavor uses Google Play.
class AppUpgrader extends Upgrader {
  AppUpgrader({
    required String appGalleryListingUrl,
    OnStoreUpdateException? onStoreUpdateException,
    super.debugLogging,
    super.debugDisplayAlways,
    super.durationUntilAlertAgain,
    super.messages,
    super.minAppVersion,
    super.willDisplayUpgrade,
  }) : super(
         storeController: UpgraderStoreController(
           onAndroid: () => AndroidStoreUpdate(
             appGalleryListingUrl: appGalleryListingUrl,
             onStoreUpdateException: onStoreUpdateException,
           ),
         ),
       );
}

@visibleForTesting
class AndroidStoreUpdate extends UpgraderPlayStore {
  AndroidStoreUpdate({required this.appGalleryListingUrl, this.onStoreUpdateException, StoreUpdateHostApi? hostApi})
    : _hostApi = hostApi ?? StoreUpdateHostApi();

  final String appGalleryListingUrl;
  final OnStoreUpdateException? onStoreUpdateException;
  final StoreUpdateHostApi _hostApi;

  @override
  Future<UpgraderVersionInfo> getVersionInfo({
    required UpgraderState state,
    required Version installedVersion,
    required String? country,
    required String? language,
  }) async {
    try {
      final info = await _hostApi.checkForUpdate();
      if (info != null && info.versionName.isNotEmpty) {
        final versionInfo = UpgraderVersionInfo(
          appStoreListingURL: appGalleryListingUrl,
          appStoreVersion: Version.parse(info.versionName),
          installedVersion: installedVersion,
          isCriticalUpdate: info.isCompulsoryUpdate,
          minAppVersion: null,
          releaseNotes: info.newFeatures ?? '',
        );
        return versionInfo;
      }
      return UpgraderVersionInfo(installedVersion: installedVersion);
    } catch (error) {
      final custom = await onStoreUpdateException?.call(error, installedVersion);
      if (custom != null) {
        return custom;
      }
      return super.getVersionInfo(
        state: state,
        installedVersion: installedVersion,
        country: country,
        language: language,
      );
    }
  }
}
