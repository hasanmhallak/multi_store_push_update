import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multi_store_push_update/src/notification/app_push.dart';
import 'package:multi_store_push_update/src/notification/hms_push.dart';
import 'package:multi_store_push_update/src/notification/push_api.g.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Android Huawei selects HMS when the native host reports HMS', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    const channel = BasicMessageChannel<Object?>(
      'dev.flutter.pigeon.multi_store_push_update.PushHostApi.hasHmsPush',
      PushHostApi.pigeonChannelCodec,
    );
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockDecodedMessageHandler(channel, (_) async => [true]);
    addTearDown(() => messenger.setMockDecodedMessageHandler(channel, null));
    addTearDown(() => PushFlutterApi.setUp(null));

    final push = await AppPush.init();
    expect(push, isA<HmsPush>());
    expect(push.isHuawei, isTrue);
  });
}
