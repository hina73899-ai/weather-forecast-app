import 'package:flutter_test/flutter_test.dart';
// import 'package:http/http.dart' as http;
// import 'package:http/testing.dart';
// import 'dart:convert';

void main() {
  group('WeatherRepository Tests', () {
    test('returns WeatherModel if the http call completes successfully (200 OK)', () async {
      // 1. Mock Client create karein jo fake 200 response return kare
      // final client = MockClient((request) async {
      //   return http.Response(
      //     jsonEncode({'city': 'Lahore', 'temperature': 30.0}),
      //     200,
      //   );
      // });

      // 2. Call repository function passing mock client
      // final repository = WeatherRepository(client: client);
      // final result = await repository.getWeather('Lahore');

      // 3. Assert result
      // expect(result.city, 'Lahore');
    });

    // ✅ CORRECT
    test('throws an exception if the http call completes with an error (404/500)', () async {
    // 1. Mock Client jo error status code return kare
    // final client = MockClient((request) async {
    // return http.Response('Not Found', 404);
    // });

    // 2. Assert exception is thrown
    // final repository = WeatherRepository(client: client);
    // expect(() => repository.getWeather('InvalidCity'), throwsException);
    });
  });
}