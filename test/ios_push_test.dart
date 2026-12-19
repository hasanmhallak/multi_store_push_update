import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multi_store_push_update/src/notification/app_push.dart';
import 'package:multi_store_push_update/src/notification/fcm_push.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();

  test('iOS selects FCM without an Android push host', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await Firebase.initializeApp();

    final push = await AppPush.init();
    expect(push, isA<FcmPush>());
    expect(push.isHuawei, isFalse);
  });
}
