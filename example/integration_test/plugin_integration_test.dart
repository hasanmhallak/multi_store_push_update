import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:multi_store_push_update/multi_store_push_update.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('compiled provider is fcm or hms', (WidgetTester tester) async {
    final MultiStorePushUpdate plugin = MultiStorePushUpdate();
    final PushProvider provider = await plugin.compiledProvider();
    expect(
      provider == PushProvider.fcm || provider == PushProvider.hms,
      isTrue,
    );
    await plugin.dispose();
  });
}
