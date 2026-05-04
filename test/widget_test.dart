import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investment_simulator_app/app.dart';

void main() {
  testWidgets('simulator screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: App()));
    expect(find.text('積立投資シミュレーター'), findsOneWidget);
  });
}
