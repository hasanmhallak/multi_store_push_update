import 'package:flutter_test/flutter_test.dart';
import 'package:multi_store_push_update_example/main.dart';

void main() {
  testWidgets('shows compiled provider label', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.textContaining('Compiled provider:'), findsOneWidget);
  });
}
