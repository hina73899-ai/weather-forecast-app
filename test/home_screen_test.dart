import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:weather_forcast/views/home_screen.dart';
import 'package:weather_forcast/view_models/location_view_model.dart';
import 'package:weather_forcast/view_models/aqi_view_model.dart';

void main() {
  testWidgets('User can swipe to Add Location page',
          (WidgetTester tester) async {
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
            child: const MaterialApp(
              home: HomeScreen(),
            ),
          ),
        );

        // HomeScreen is initially on Page 0
        expect(find.byType(PageView), findsOneWidget);

        // Swipe left
        await tester.drag(
          find.byType(PageView),
          const Offset(-500, 0),
        );

        // Give the PageView time to move
        await tester.pumpAndSettle();

        // Check that Add Location page is now present
        expect(find.text('Add location'), findsWidgets);
      });
}