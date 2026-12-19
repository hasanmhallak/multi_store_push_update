import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multi_store_push_update/src/notification/app_push.dart';
import 'package:multi_store_push_update/src/notification/fcm_push.dart';
import 'package:multi_store_push_update/src/notification/push_api.g.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();

  test(
    'Android Play selects FCM when the native host reports no HMS',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await Firebase.initializeApp();

      const channel = BasicMessageChannel<Object?>(
        'dev.flutter.pigeon.multi_store_push_update.PushHostApi.hasHmsPush',
        PushHostApi.pigeonChannelCodec,
      );
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockDecodedMessageHandler(channel, (_) async => [false]);
      addTearDown(() => messenger.setMockDecodedMessageHandler(channel, null));

      final push = await AppPush.init();
      expect(push, isA<FcmPush>());
      expect(push.isHuawei, isFalse);
    },
  );
}
