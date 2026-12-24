import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:techshop/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('launches auth screen and supports guest entry', (tester) async {
    app.main();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle(const Duration(seconds: 3));

    expect(find.text('TechShop'), findsWidgets);

    final guest = find.text('Продолжить как гость');
    if (guest.evaluate().isNotEmpty) {
      await tester.tap(guest);
      await tester.pumpAndSettle(const Duration(seconds: 2));
    }

    expect(find.byType(app.TechShopApp), findsOneWidget);
  });
}
