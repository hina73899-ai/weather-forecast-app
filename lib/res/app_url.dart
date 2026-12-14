class AppUrl {
  // Base domains
  static const String baseUrl = 'https://api.open-meteo.com';
  static const String openMeteoAirQualityBase = 'https://air-quality-api.open-meteo.com/v1/air-quality';
  static const String nominatimBase = 'https://nominatim.openstreetmap.org/reverse';

  // Weather Endpoints
  static const String loginEndpoint = '$baseUrl/v1/forecast';
  static const String registeredApiEndpoints = '$baseUrl/v1/forecast';
  static const String forecastEndpoint = '$baseUrl/v1/forecast';

  // 1. Current AQI Endpoint
  static String getCurrentAQIUrl(double lat, double lng) {
    return '$openMeteoAirQualityBase?latitude=$lat&longitude=$lng&current=us_aqi,pm10,pm2_5';
  }

  // 2. AQI History & Forecast Endpoint
  static String getAQIHistoryUrl(double lat, double lng) {
    return '$openMeteoAirQualityBase?latitude=$lat&longitude=$lng&hourly=us_aqi,pm2_5&daily=us_aqi_max&timezone=auto';
  }

  // 3. Reverse Geocoding Endpoint
  static String getReverseGeocodeUrl(double lat, double lng) {
    return '$nominatimBase?format=json&lat=$lat&lon=$lng';
  }
}