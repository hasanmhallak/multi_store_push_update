import 'package:flutter_test/flutter_test.dart';
import 'package:multi_store_push_update/multi_store_push_update.dart';
import 'package:multi_store_push_update/multi_store_push_update_platform_interface.dart';
import 'package:multi_store_push_update/multi_store_push_update_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockMultiStorePushUpdatePlatform
    with MockPlatformInterfaceMixin
    implements MultiStorePushUpdatePlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final MultiStorePushUpdatePlatform initialPlatform = MultiStorePushUpdatePlatform.instance;

  test('$MethodChannelMultiStorePushUpdate is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelMultiStorePushUpdate>());
  });

  test('getPlatformVersion', () async {
    MultiStorePushUpdate multiStorePushUpdatePlugin = MultiStorePushUpdate();
    MockMultiStorePushUpdatePlatform fakePlatform = MockMultiStorePushUpdatePlatform();
    MultiStorePushUpdatePlatform.instance = fakePlatform;

    expect(await multiStorePushUpdatePlugin.getPlatformVersion(), '42');
  });
}
