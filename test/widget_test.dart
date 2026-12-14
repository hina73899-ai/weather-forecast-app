import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:weather_forcast/main.dart';
import 'package:weather_forcast/view_models/location_view_model.dart';
import 'package:weather_forcast/view_models/aqi_view_model.dart';

void main() {
  testWidgets('Splash screen is displayed', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => LocationViewModel(),
          ),
          ChangeNotifierProvider(
            create: (_) => AQIViewModel(),
          ),
        ],
        child: const MyApp(),
      ),
    );

    // Check Splash Screen text
    expect(find.text('Weather Forecast'), findsOneWidget);
    expect(find.text('We track weather'), findsOneWidget);

    // Complete the 3-second Splash Timer
    await tester.pump(const Duration(seconds: 3));
  });
}