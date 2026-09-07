import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:multi_store_push_update/src/errors.dart';
import 'package:multi_store_push_update/src/fcm_gateway.dart';
import 'package:multi_store_push_update/src/firebase_messaging_gateway.dart';
import 'package:multi_store_push_update/src/hms_push_adapter.dart';
import 'package:multi_store_push_update/src/models.dart';
import 'package:multi_store_push_update/src/native_host.dart';
import 'package:multi_store_push_update/src/provider_selection.dart';
import 'package:multi_store_push_update/src/store_update.dart';
import 'package:upgrader/upgrader.dart';
import 'package:version/version.dart';

/// Typed push and store-update client.
final class MultiStorePushUpdate {
  /// Creates a client.
  ///
  /// Pass [appGalleryListingUrl] from the host. It is ignored on Play and iOS.
  /// [fcmGateway] and [nativeHost] are injectable for tests.
  MultiStorePushUpdate({
    this.appGalleryListingUrl,
    NativeHost? nativeHost,
    FcmGateway? fcmGateway,
    this.platform,
    this.isWeb = false,
  }) : _nativeHost = nativeHost ?? PigeonNativeHost(),
       _injectedFcmGateway = fcmGateway;

  /// Host-configured AppGallery listing URL.
  final Uri? appGalleryListingUrl;

  /// Overridable platform for tests.
  final TargetPlatform? platform;

  /// Overridable web flag for tests.
  final bool isWeb;

  final NativeHost _nativeHost;
  final FcmGateway? _injectedFcmGateway;

  PushProvider? _provider;
  FcmGateway? _fcmGateway;
  HmsPushAdapter? _hmsAdapter;
  StoreUpdateService? _storeUpdate;
  final List<StreamSubscription<dynamic>> _subscriptions =
      <StreamSubscription<dynamic>>[];
  final StreamController<PushToken> _tokenController =
      StreamController<PushToken>.broadcast();
  final StreamController<PushMessage> _foregroundController =
      StreamController<PushMessage>.broadcast();
  final StreamController<PushMessage> _openController =
      StreamController<PushMessage>.broadcast();
  String? _lastToken;
  bool _initialConsumed = false;
  bool _disposed = false;

  /// Token refresh stream for the compiled provider.
  Stream<PushToken> get onTokenChange => _tokenController.stream;

  /// Foreground message stream. Background data messages are dropped.
  Stream<PushMessage> get onForegroundMessage => _foregroundController.stream;

  /// Warm notification-open stream.
  Stream<PushMessage> get onNotificationOpen => _openController.stream;

  /// Resolves the compiled provider. iOS is always FCM.
  Future<PushProvider> compiledProvider() async {
    _ensureNotDisposed();
    return _provider ??= await resolveCompiledProvider(
      nativeHost: _nativeHost,
      platform: platform,
      isWeb: isWeb,
    );
  }

  /// Requests notification permission from the compiled provider.
  Future<PushPermissionStatus> requestPermission() async {
    await _ensureStarted();
    final PushProvider provider = _provider!;
    if (provider == PushProvider.hms) {
      return _hmsAdapter!.requestPermission();
    }
    return _fcmGateway!.requestPermission();
  }

  /// Returns the current token, or null when unavailable / empty.
  Future<PushToken?> getToken() async {
    await _ensureStarted();
    final PushProvider provider = _provider!;
    if (provider == PushProvider.hms) {
      return _hmsAdapter!.getToken();
    }
    final String? value = await _fcmGateway!.getToken();
    if (value == null || value.isEmpty) {
      return null;
    }
    final PushToken token = PushToken(provider: PushProvider.fcm, value: value);
    _rememberToken(token);
    return token;
  }

  /// One-shot cold-start notification. Later calls return null.
  Future<PushMessage?> getInitialNotification() async {
    await _ensureStarted();
    if (_initialConsumed) {
      return null;
    }
    _initialConsumed = true;
    final PushProvider provider = _provider!;
    if (provider == PushProvider.hms) {
      return _hmsAdapter!.getInitialNotification();
    }
    return _fcmGateway!.getInitialMessage();
  }

  /// Looks up a store version for the compiled provider.
  ///
  /// iOS uses [UpgraderAppStore]. Android FCM uses [UpgraderPlayStore].
  /// Android HMS uses JosApps. [country] and [language] are ignored on HMS.
  Future<StoreVersionInfo?> checkForUpdate({
    required Version installedVersion,
    String? country,
    String? language,
    UpgraderState? playState,
  }) async {
    await _ensureStarted();
    return _storeUpdate!.checkForUpdate(
      installedVersion: installedVersion,
      provider: _provider!,
      country: country,
      language: language,
      playState: playState,
    );
  }

  /// Android [UpgraderStore] adapter. Pass this to `onAndroid`.
  ///
  /// iOS hosts should keep the default [UpgraderAppStore].
  UpgraderStore createUpgraderStore({Uri? appGalleryListingUrl}) {
    _ensureNotDisposed();
    final Uri? listingUrl = appGalleryListingUrl ?? this.appGalleryListingUrl;
    return MultiStoreUpgraderStore(
      appGalleryListingUrl: listingUrl,
      checkForUpdate: _lookupForUpgrader,
    );
  }

  Future<StoreVersionInfo?> _lookupForUpgrader({
    required Version installedVersion,
    required UpgraderState state,
    String? country,
    String? language,
  }) {
    return checkForUpdate(
      installedVersion: installedVersion,
      country: country,
      language: language,
      playState: state,
    );
  }

  /// Cancels subscriptions and closes streams.
  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    for (final StreamSubscription<dynamic> subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await _hmsAdapter?.dispose();
    await _tokenController.close();
    await _foregroundController.close();
    await _openController.close();
  }

  Future<void> _ensureStarted() async {
    _ensureNotDisposed();
    final PushProvider provider = await compiledProvider();
    _storeUpdate ??= StoreUpdateService(
      nativeHost: _nativeHost,
      appGalleryListingUrl: appGalleryListingUrl,
      platform: platform,
    );
    if (provider == PushProvider.hms) {
      _fcmGateway = const DisabledFcmGateway();
      _hmsAdapter ??= HmsPushAdapter(nativeHost: _nativeHost)..startListening();
      if (_subscriptions.isEmpty) {
        _subscriptions.add(
          _hmsAdapter!.onTokenChange.listen(_rememberAndForwardToken),
        );
        _subscriptions.add(
          _hmsAdapter!.onForegroundMessage.listen(_foregroundController.add),
        );
        _subscriptions.add(
          _hmsAdapter!.onNotificationOpen.listen(_openController.add),
        );
      }
      return;
    }
    _fcmGateway ??= _injectedFcmGateway ?? FirebaseMessagingGateway();
    if (_subscriptions.isEmpty) {
      _subscriptions.add(
        _fcmGateway!.onTokenRefresh.listen((String value) {
          if (value.isEmpty) {
            return;
          }
          _rememberAndForwardToken(
            PushToken(provider: PushProvider.fcm, value: value),
          );
        }),
      );
      _subscriptions.add(
        _fcmGateway!.onForegroundMessage.listen(_foregroundController.add),
      );
      _subscriptions.add(
        _fcmGateway!.onNotificationOpen.listen(_openController.add),
      );
    }
  }

  void _rememberAndForwardToken(PushToken token) {
    if (_lastToken == token.value) {
      return;
    }
    _rememberToken(token);
    _tokenController.add(token);
  }

  void _rememberToken(PushToken token) {
    _lastToken = token.value;
    logPlugin('Token updated for ${token.provider.name}');
  }

  void _ensureNotDisposed() {
    if (_disposed) {
      throw const PushException(
        code: PluginErrorCode.nativeFailure,
        message: 'MultiStorePushUpdate has been disposed.',
      );
    }
  }
}
