import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:weather_forcast/data/response/api_response.dart';
import 'package:weather_forcast/models/weather_model.dart';
import 'package:weather_forcast/view_models/aqi_view_model.dart';
import 'package:weather_forcast/view_models/location_view_model.dart';
import 'package:weather_forcast/views/home_screen.dart';

class _TestLocationViewModel extends LocationViewModel {
  @override
  Future<void> fetchWeatherApi(String cityName, double lat, double long) async {}
}

void main() {
  testWidgets('home page has no layout overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final locationViewModel = _TestLocationViewModel()
      ..setWeatherList(
        ApiResponse.completed(
          WeatherModel(
            currentTemp: 28,
            apparentTemp: 30,
            uvIndex: 7,
            rainChance: 40,
            hourly: HourlyWeather(
              time: List.generate(
                24,
                (index) =>
                    '2026-12-12T${index.toString().padLeft(2, '0')}:00',
              ),
              temperature: List.generate(24, (index) => 20 + index / 2),
              precipitation: List.generate(24, (index) => index % 100),
            ),
            daily: DailyWeather(
              time: List.generate(
                7,
                (index) =>
                    '2026-12-${(12 + index).toString().padLeft(2, '0')}',
              ),
              maxTemp: List.generate(7, (index) => 30 + index / 2),
              minTemp: List.generate(7, (index) => 20 + index / 2),
              weatherCode: List.generate(7, (index) => index % 4),
              precipitationMax: List.generate(7, (index) => 20 + index * 5),
            ),
          ),
        ),
      );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<LocationViewModel>.value(
            value: locationViewModel,
          ),
          ChangeNotifierProvider(create: (_) => AQIViewModel()),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pump();

    final listView = find.byWidgetPredicate(
      (widget) => widget is ListView && widget.scrollDirection == Axis.vertical,
    );
    for (var i = 0; i < 6; i++) {
      await tester.drag(listView, const Offset(0, -700));
      await tester.pumpAndSettle();
    }
  });
}
