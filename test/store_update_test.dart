import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multi_store_push_update/src/upgrader/app_upgrader.dart';
import 'package:multi_store_push_update/src/upgrader/store_update_api.g.dart';
import 'package:upgrader/upgrader.dart';
import 'package:version/version.dart';

const _listingUrl = 'https://appgallery.huawei.com/app/C123';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final installedVersion = Version.parse('1.0.0');

  Future<UpgraderVersionInfo> getVersionInfo(
    StoreUpdateHostApi host, {
    OnStoreUpdateException? onException,
  }) {
    return AndroidStoreUpdate(
      appGalleryListingUrl: _listingUrl,
      hostApi: host,
      onStoreUpdateException: onException,
    ).getVersionInfo(
      state: AppUpgrader(appGalleryListingUrl: _listingUrl).state,
      installedVersion: installedVersion,
      country: 'US',
      language: 'en',
    );
  }

  test('Play passes the native error to the custom update callback', () async {
    final custom = UpgraderVersionInfo(appStoreVersion: Version.parse('2.0.0'));
    final host = _StoreHost(
      () => throw PlatformException(code: 'missing_implementation'),
    );

    final info = await getVersionInfo(
      host,
      onException: (error, version) {
        expect(
          error,
          isA<PlatformException>().having(
            (error) => error.code,
            'code',
            'missing_implementation',
          ),
        );
        expect(version, installedVersion);
        return custom;
      },
    );

    expect(info, same(custom));
  });

  test('Huawei returns the AppGallery update information', () async {
    final host = _StoreHost(
      () => StoreUpdateInfo(
        versionName: '2.0.0',
        newFeatures: 'Release notes',
        isCompulsoryUpdate: true,
      ),
    );

    final info = await getVersionInfo(host);

    expect(info.appStoreVersion, Version.parse('2.0.0'));
    expect(info.installedVersion, installedVersion);
    expect(info.appStoreListingURL, _listingUrl);
    expect(info.isCriticalUpdate, isTrue);
    expect(info.releaseNotes, 'Release notes');
  });

  test('Huawei null result reports no update', () async {
    final info = await getVersionInfo(
      _StoreHost(() => null),
      onException: (_, _) => fail('A null update should not throw'),
    );

    expect(info.installedVersion, installedVersion);
    expect(info.appStoreVersion, isNull);
  });
}

final class _StoreHost extends StoreUpdateHostApi {
  _StoreHost(this._response);

  final StoreUpdateInfo? Function() _response;

  @override
  Future<StoreUpdateInfo?> checkForUpdate() async => _response();
}
