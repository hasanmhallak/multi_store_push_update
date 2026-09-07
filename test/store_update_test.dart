import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:multi_store_push_update/multi_store_push_update.dart';
import 'package:multi_store_push_update/src/messages.g.dart';
import 'package:multi_store_push_update/src/store_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:upgrader/upgrader.dart';
import 'package:version/version.dart';

import 'support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final Version installed = Version(1, 0, 0);

  test('Huawei null payload returns null', () async {
    final MultiStorePushUpdate plugin = buildPlugin(
      provider: NativePushProvider.hms,
      nativeHost: FakeNativeHost(provider: NativePushProvider.hms),
    );
    expect(await plugin.checkForUpdate(installedVersion: installed), isNull);
    await plugin.dispose();
  });

  test('Huawei empty versionName returns null', () async {
    final MultiStorePushUpdate plugin = buildPlugin(
      provider: NativePushProvider.hms,
      nativeHost: FakeNativeHost(
        provider: NativePushProvider.hms,
        update: NativeStoreUpdateInfo(versionName: ''),
      ),
    );
    expect(await plugin.checkForUpdate(installedVersion: installed), isNull);
    await plugin.dispose();
  });

  test('Huawei maps compulsory update and host listing URL', () async {
    final Uri listing = Uri.parse('https://appgallery.huawei.com/app/C1');
    final MultiStorePushUpdate plugin = buildPlugin(
      provider: NativePushProvider.hms,
      listingUrl: listing,
      nativeHost: FakeNativeHost(
        provider: NativePushProvider.hms,
        update: NativeStoreUpdateInfo(
          versionName: '2.0.0',
          releaseNotes: 'notes',
          isCriticalUpdate: true,
        ),
      ),
    );
    final StoreVersionInfo? info = await plugin.checkForUpdate(
      installedVersion: installed,
    );
    expect(info?.storeVersion, Version(2, 0, 0));
    expect(info?.isCriticalUpdate, isTrue);
    expect(info?.listingUrl, listing);
    await plugin.dispose();
  });

  test('Huawei native errors become StoreUpdateException', () async {
    final MultiStorePushUpdate plugin = buildPlugin(
      provider: NativePushProvider.hms,
      nativeHost: FakeNativeHost(
        provider: NativePushProvider.hms,
        updateError: PlatformException(code: 'timeout', message: 'timed out'),
      ),
    );
    expect(
      () => plugin.checkForUpdate(installedVersion: installed),
      throwsA(
        isA<StoreUpdateException>().having(
          (StoreUpdateException error) => error.code,
          'code',
          PluginErrorCode.timeout,
        ),
      ),
    );
    await plugin.dispose();
  });

  test('iOS uses App Store adapter and ignores native HMS payload', () async {
    final FakeNativeHost native = FakeNativeHost(
      provider: NativePushProvider.hms,
      update: NativeStoreUpdateInfo(versionName: '9.9.9'),
    );
    final StoreUpdateService service = StoreUpdateService(
      nativeHost: native,
      platform: TargetPlatform.iOS,
      appStore: FakeUpgraderStore(
        UpgraderVersionInfo(
          appStoreVersion: Version(3, 0, 0),
          installedVersion: installed,
        ),
      ),
      packageInfoReader: () async => PackageInfo(
        appName: 'app',
        packageName: 'pkg',
        version: '1.0.0',
        buildNumber: '1',
      ),
    );
    final StoreVersionInfo? info = await service.checkForUpdate(
      installedVersion: installed,
      provider: PushProvider.hms,
    );
    expect(info?.storeVersion, Version(3, 0, 0));
  });

  test(
    'UpgraderStore adapter maps null lookup to installed-only info',
    () async {
      final MultiStorePushUpdate plugin = buildPlugin(
        provider: NativePushProvider.hms,
        nativeHost: FakeNativeHost(provider: NativePushProvider.hms),
      );
      final UpgraderStore store = plugin.createUpgraderStore();
      final UpgraderVersionInfo info = await store.getVersionInfo(
        state: UpgraderState(client: http.Client(), upgraderOS: UpgraderOS()),
        installedVersion: installed,
        country: 'US',
        language: 'en',
      );
      expect(info.appStoreVersion, isNull);
      expect(info.installedVersion, installed);
      await plugin.dispose();
    },
  );
}
