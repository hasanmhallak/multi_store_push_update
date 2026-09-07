import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multi_store_push_update/multi_store_push_update.dart';
import 'package:multi_store_push_update/src/hms_push_adapter.dart';
import 'package:multi_store_push_update/src/messages.g.dart';
import 'package:multi_store_push_update/src/provider_selection.dart';

import 'support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('iOS always selects FCM without asking native', () async {
    final host = FakeNativeHost(provider: NativePushProvider.hms);
    final provider = await resolveCompiledProvider(
      nativeHost: host,
      platform: TargetPlatform.iOS,
    );
    expect(provider, PushProvider.fcm);
  });

  test('Android uses the compiled native provider', () async {
    final host = FakeNativeHost(provider: NativePushProvider.hms);
    final provider = await resolveCompiledProvider(
      nativeHost: host,
      platform: TargetPlatform.android,
    );
    expect(provider, PushProvider.hms);
  });

  test('web is unsupported', () async {
    expect(
      () => resolveCompiledProvider(nativeHost: FakeNativeHost(), isWeb: true),
      throwsA(isA<PushException>()),
    );
  });

  test('tokens are typed by provider', () {
    const fcm = PushToken(provider: PushProvider.fcm, value: 'aaa');
    const hms = PushToken(provider: PushProvider.hms, value: 'aaa');
    expect(fcm, isNot(hms));
  });

  test('FCM getToken never calls native HMS token', () async {
    final native = FakeNativeHost(
      provider: NativePushProvider.fcm,
      token: 'hms-token',
    );
    final fcm = FakeFcmGateway(token: 'fcm-token');
    final plugin = buildPlugin(nativeHost: native, fcmGateway: fcm);
    final token = await plugin.getToken();
    expect(token?.provider, PushProvider.fcm);
    expect(token?.value, 'fcm-token');
    expect(fcm.getTokenCalled, isTrue);
    await plugin.dispose();
  });

  test('HMS path never uses the FCM gateway', () async {
    final fcm = FakeFcmGateway(token: 'should-not-be-used');
    final native = FakeNativeHost(
      provider: NativePushProvider.hms,
      token: 'hms-token',
    );
    final plugin = buildPlugin(
      provider: NativePushProvider.hms,
      nativeHost: native,
      fcmGateway: fcm,
    );
    final token = await plugin.getToken();
    expect(token?.provider, PushProvider.hms);
    expect(token?.value, 'hms-token');
    expect(fcm.getTokenCalled, isFalse);
    await plugin.dispose();
  });

  test('empty HMS token becomes null', () async {
    final plugin = buildPlugin(
      provider: NativePushProvider.hms,
      nativeHost: FakeNativeHost(provider: NativePushProvider.hms, token: ''),
    );
    expect(await plugin.getToken(), isNull);
    await plugin.dispose();
  });

  test('duplicate token values are not re-emitted', () async {
    final adapter = HmsPushAdapter(
      nativeHost: FakeNativeHost(provider: NativePushProvider.hms),
    );
    final events = <PushToken>[];
    final sub = adapter.onTokenChange.listen(events.add);
    adapter.onHmsToken('abc');
    adapter.onHmsToken('abc');
    adapter.onHmsToken('def');
    await Future<void>.delayed(Duration.zero);
    expect(events.map((token) => token.value), ['abc', 'def']);
    await sub.cancel();
    await adapter.dispose();
  });

  test('initial notification is one-shot', () async {
    final native = FakeNativeHost(
      provider: NativePushProvider.hms,
      initial: NativePushMessage(id: 'cold'),
    );
    final plugin = buildPlugin(
      provider: NativePushProvider.hms,
      nativeHost: native,
    );
    expect((await plugin.getInitialNotification())?.id, 'cold');
    expect(await plugin.getInitialNotification(), isNull);
    expect(native.consumeInitialCount, 1);
    await plugin.dispose();
  });

  test('dispose closes streams', () async {
    final plugin = buildPlugin();
    await plugin.compiledProvider();
    await plugin.dispose();
    expect(plugin.onTokenChange, emitsDone);
  });
}
