import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:weather_forcast/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Full app navigation flow test', (WidgetTester tester) async {
    // 1. App start karein
    app.main();
    await tester.pumpAndSettle();

    // 2. Verify karein ke app launch hone par initial UI present hai
    expect(find.byType(app.MyApp), findsOneWidget);

    // 3. Example: HomeScreen swipe ya screen transition test karein
    // await tester.drag(find.byType(PageView), const Offset(-500, 0));
    // await tester.pumpAndSettle();
  });
}