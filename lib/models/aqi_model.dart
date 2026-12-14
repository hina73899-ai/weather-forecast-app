import 'package:material_ui/material_ui.dart';

class AQIDataPoint {
  final String label;
  final double value;

  const AQIDataPoint({required this.label, required this.value});
}

class CurrentAQIModel {
  final int aqiValue;
  final String locationName;
  final String category;
  final String healthAdvice;
  final Color color;

  CurrentAQIModel({
    required this.aqiValue,
    required this.locationName,
    required this.category,
    required this.healthAdvice,
    required this.color,
  });

}
class AQIStationModel {
  final String name;
  final int aqi;
  final double distanceKm;
  final double lat;
  final double lng;

  AQIStationModel({
    required this.name,
    required this.aqi,
    required this.distanceKm,
    required this.lat,
    required this.lng,
  });
  factory AQIStationModel.fromJson(Map<String, dynamic> json) {
    return AQIStationModel(
      name: json['station']['name'] ?? '',
      aqi: json['aqi'] ?? 0,
      distanceKm: (json['distance'] ?? 0).toDouble(),
      lat: json['lat'] ?? 0.0,
      lng: json['lon'] ?? 0.0,
    );
  }
}
class AQIRankingModel {
  final int rank;
  final String cityName;
  final String countryCode; // e.g. 'MY', 'ID', 'PK'
  final int aqi;

  AQIRankingModel({
    required this.rank,
    required this.cityName,
    required this.countryCode,
    required this.aqi,
  });
}


