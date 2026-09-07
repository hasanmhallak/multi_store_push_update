import 'package:flutter_test/flutter_test.dart';
import 'package:multi_store_push_update/src/mapping.dart';
import 'package:multi_store_push_update/src/messages.g.dart';
import 'package:version/version.dart';

void main() {
  test('parseClickUri reads click then deeplink then link', () {
    expect(parseClickUri({'click': 'app://home'}), Uri.parse('app://home'));
    expect(parseClickUri({'deeplink': 'app://chat'}), Uri.parse('app://chat'));
    expect(
      parseClickUri({'link': 'https://example.com'}),
      Uri.parse('https://example.com'),
    );
    expect(parseClickUri({'click': 'not a uri :::'}), isNull);
    expect(parseClickUri({}), isNull);
  });

  test('tryParseVersion accepts 3-part and truncates 4-part', () {
    expect(tryParseVersion('1.2.3'), Version(1, 2, 3));
    expect(tryParseVersion('10.0.2.5'), Version(10, 0, 2));
    expect(tryParseVersion(''), isNull);
    expect(tryParseVersion('abc'), isNull);
  });

  test('storeVersionFromNative returns null for empty versionName', () {
    expect(
      storeVersionFromNative(
        info: NativeStoreUpdateInfo(versionName: ''),
        installedVersion: Version(1, 0, 0),
      ),
      isNull,
    );
  });

  test('storeVersionFromNative maps compulsory update', () {
    final info = storeVersionFromNative(
      info: NativeStoreUpdateInfo(
        versionName: '2.1.0',
        releaseNotes: 'fixes',
        isCriticalUpdate: true,
      ),
      installedVersion: Version(1, 0, 0),
      listingUrl: Uri.parse('https://appgallery.huawei.com/app/C1'),
    );
    expect(info, isNotNull);
    expect(info!.storeVersion, Version(2, 1, 0));
    expect(info.isCriticalUpdate, isTrue);
    expect(info.releaseNotes, 'fixes');
    expect(info.listingUrl.toString(), contains('C1'));
  });

  test('pushMessageFromNative prefers native id then data id', () {
    final message = pushMessageFromNative(
      NativePushMessage(
        data: {'id': 'from-data', 'click': 'app://x'},
        title: 't',
        body: 'b',
      ),
    );
    expect(message.id, 'from-data');
    expect(message.clickUri, Uri.parse('app://x'));
    expect(message.title, 't');
  });
}
