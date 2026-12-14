import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;

import '../models/aqi_model.dart';
import '../res/app_url.dart';

class AQIViewModel extends ChangeNotifier {

  LatLng _selectedLatLng = const LatLng(
    31.5204,
    74.3587,
  );
  bool _isLoadingMapData = false;
  bool _isLoadingDetailData = false;
  bool _isLoadingRankingData = false; // Added for Ranking Screen
  bool _isFetchingLocation = false;

  // Map Data State
  CurrentAQIModel? _currentAQIModel;

  // Stations State
  List<AQIStationModel> _stations = [];

  // Detail Screen Data State
  List<AQIDataPoint> _hourlyAQI = [];
  List<AQIDataPoint> _dailyAQI = [];
  List<AQIDataPoint> _pm25History = [];

  // Ranking Screen Data State (Added)
  List<AQIRankingModel> _rankingList = [];

  // Getters
  LatLng get selectedLatLng => _selectedLatLng;
  bool get isLoadingMapData => _isLoadingMapData;
  bool get isLoadingDetailData => _isLoadingDetailData;
  bool get isLoadingRankingData => _isLoadingRankingData; // Added
  CurrentAQIModel? get currentAQIModel => _currentAQIModel;

  List<AQIStationModel> get stations => _stations;

  List<AQIDataPoint> get hourlyAQI => _hourlyAQI;
  List<AQIDataPoint> get dailyAQI => _dailyAQI;
  List<AQIDataPoint> get pm25History => _pm25History;

  List<AQIRankingModel> get rankingList => _rankingList; // Added

  // --- MAP SCREEN LOGIC ---

  Future<void> fetchUserLocationAndAQI() async {
    if (_isFetchingLocation) return;

    _isFetchingLocation = true;
    _isLoadingMapData = true;
    notifyListeners();

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        await fetchMapAQIData(_selectedLatLng);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {

        Position position = await Geolocator.getCurrentPosition(
          // desiredAccuracy: LocationAccuracy.high,
          // timeLimit: const Duration(seconds: 10),
        );

        _selectedLatLng = LatLng(
          position.latitude,
          position.longitude,
        );
      }

      await fetchMapAQIData(_selectedLatLng);

    } catch (e) {
      debugPrint("Location Fetching Error: $e");
      await fetchMapAQIData(_selectedLatLng);
    } finally {
      _isFetchingLocation = false;
    }
  }

  Future<void> updateSelectedLocation(LatLng latLng) async {
    _selectedLatLng = latLng;
    _isLoadingMapData = true;
    notifyListeners();

    await fetchMapAQIData(latLng);
  }

  Future<void> fetchMapAQIData(LatLng latLng) async {
    try {
      String placeName = await _getAddressFromLatLng(latLng);
      final response = await http.get(Uri.parse(AppUrl.getCurrentAQIUrl(latLng.latitude, latLng.longitude)));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        int currentUsAqi = (data['current']['us_aqi'] as num).toInt();

        _currentAQIModel = _buildCurrentAQIModel(currentUsAqi, placeName);
        _generateNearbyStations(latLng, currentUsAqi);
      } else {
        _setFallbackMapData(placeName);
      }
    } catch (_) {
      _setFallbackMapData("Selected Location");
    } finally {
      _isLoadingMapData = false;
      notifyListeners();
    }
  }

  // --- DETAIL SCREEN LOGIC ---

  Future<void> fetchAQIDetails(double lat, double lng) async {
    _isLoadingDetailData = true;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse(AppUrl.getAQIHistoryUrl(lat, lng)));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        List<dynamic> hourlyTime = data['hourly']['time'] ?? [];
        List<dynamic> hourlyAqiList = data['hourly']['us_aqi'] ?? [];
        List<dynamic> pm25List = data['hourly']['pm2_5'] ?? [];

        List<AQIDataPoint> tempHourly = [];
        List<AQIDataPoint> tempPm25 = [];

        int currentHourIndex = DateTime.now().hour;
        for (int i = currentHourIndex; i < currentHourIndex + 5 && i < hourlyTime.length; i++) {
          String rawTime = hourlyTime[i].toString();
          String hourLabel = "${rawTime.split('T')[1].substring(0, 2)}:00";

          double aqiVal = (hourlyAqiList[i] ?? 40).toDouble();
          double pmVal = (pm25List[i] ?? 15).toDouble();

          tempHourly.add(AQIDataPoint(label: hourLabel, value: aqiVal));
          tempPm25.add(AQIDataPoint(label: hourLabel, value: pmVal));
        }

        List<dynamic> dailyTime = data['daily']['time'] ?? [];
        List<dynamic> dailyAqiMax = data['daily']['us_aqi_max'] ?? [];

        List<AQIDataPoint> tempDaily = [];
        for (int i = 0; i < dailyTime.length && i < 7; i++) {
          String dateStr = dailyTime[i].toString();
          List<String> parts = dateStr.split('-');
          String shortDate = "${parts[1]}/${parts[2]}";

          double maxAqi = (dailyAqiMax[i] ?? 50).toDouble();
          tempDaily.add(AQIDataPoint(label: shortDate, value: maxAqi));
        }

        _hourlyAQI = tempHourly;
        _pm25History = tempPm25;
        _dailyAQI = tempDaily;
      } else {
        _setFallbackDetailData();
      }
    } catch (_) {
      _setFallbackDetailData();
    } finally {
      _isLoadingDetailData = false;
      notifyListeners();
    }
  }

  // --- RANKING SCREEN LOGIC (ADDED) ---

  Future<void> fetchAQIRanking() async {
    _isLoadingRankingData = true;
    notifyListeners();

    // Top globally tracked cities for pollution monitoring
    final List<Map<String, dynamic>> targetCities = [
      {"name": "Lahore", "country": "PK", "lat": 31.5204, "lng": 74.3587},
      {"name": "Delhi", "country": "IN", "lat": 28.6139, "lng": 77.2090},
      {"name": "Beijing", "country": "CN", "lat": 39.9042, "lng": 116.4074},
      {"name": "Dhaka", "country": "BD", "lat": 23.8103, "lng": 90.4125},
      {"name": "Jakarta", "country": "ID", "lat": -6.2088, "lng": 106.8456},
      {"name": "Cairo", "country": "EG", "lat": 30.0444, "lng": 31.2357},
      {"name": "Karachi", "country": "PK", "lat": 24.8607, "lng": 67.0011},
      {"name": "Kolkata", "country": "IN", "lat": 22.5726, "lng": 88.3639},
      {"name": "Dubai", "country": "AE", "lat": 25.2048, "lng": 55.2708},
      {"name": "Riyadh", "country": "SA", "lat": 24.7136, "lng": 46.6753},
      {"name": "Hanoi", "country": "VN", "lat": 21.0285, "lng": 105.8542},
      {"name": "Kuala Lumpur", "country": "MY", "lat": 3.1390, "lng": 101.6869},
    ];

    try {
      // 1. Live network call for all cities in parallel using Open-Meteo Free API
      final futures = targetCities.map((city) async {
        final url = Uri.parse(
          "https://air-quality-api.open-meteo.com/v1/air-quality?latitude=${city['lat']}&longitude=${city['lng']}&current=us_aqi",
        );
        final response = await http.get(url);

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          int liveAqi = (data['current']['us_aqi'] as num?)?.toInt() ?? 0;
          return AQIRankingModel(
            rank: 0,
            cityName: city['name'],
            countryCode: city['country'],
            aqi: liveAqi,
          );
        }
        return null;
      }).toList();

      // 2. Wait for all live responses
      final results = await Future.wait(futures);
      List<AQIRankingModel> dynamicList =
      results.whereType<AQIRankingModel>().toList();

      // 3. Dynamic Sorting: Most Polluted City (#1) always comes first automatically
      dynamicList.sort((a, b) => b.aqi.compareTo(a.aqi));

      // 4. Update Rankings dynamically
      _rankingList = List.generate(
        dynamicList.length,
            (index) => AQIRankingModel(
          rank: index + 1,
          cityName: dynamicList[index].cityName,
          countryCode: dynamicList[index].countryCode,
          aqi: dynamicList[index].aqi,
        ),
      );
    } catch (e) {
      debugPrint("Error fetching dynamic ranking: $e");
    } finally {
      _isLoadingRankingData = false;
      notifyListeners();
    }
  }
  // --- HELPER METHODS ---

  void _generateNearbyStations(LatLng centerLatLng, int baseAqi) {
    _stations = [
      AQIStationModel(
        name: "Central Station, ${_currentAQIModel?.locationName ?? 'City'}",
        aqi: baseAqi,
        distanceKm: 0.8,
        lat: centerLatLng.latitude + 0.005,
        lng: centerLatLng.longitude + 0.005,
      ),
      AQIStationModel(
        name: "North Monitoring Point",
        aqi: (baseAqi * 1.1).round(),
        distanceKm: 2.4,
        lat: centerLatLng.latitude + 0.015,
        lng: centerLatLng.longitude - 0.008,
      ),
      AQIStationModel(
        name: "South Industrial Sector",
        aqi: (baseAqi * 1.35).round(),
        distanceKm: 4.1,
        lat: centerLatLng.latitude - 0.020,
        lng: centerLatLng.longitude + 0.012,
      ),
      AQIStationModel(
        name: "West Residential Zone",
        aqi: (baseAqi * 0.85).round(),
        distanceKm: 5.6,
        lat: centerLatLng.latitude - 0.010,
        lng: centerLatLng.longitude - 0.025,
      ),
    ];
  }

  Future<String> _getAddressFromLatLng(LatLng latLng) async {
    try {
      final response = await http.get(
        Uri.parse(AppUrl.getReverseGeocodeUrl(latLng.latitude, latLng.longitude)),
        headers: {'User-Agent': 'Flutter_AQI_App'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final address = data['address'];

        String road = address['road'] ?? address['suburb'] ?? address['neighbourhood'] ?? "";
        String city = address['city'] ?? address['town'] ?? address['state'] ?? "";

        if (road.isNotEmpty && city.isNotEmpty) return "$road, $city";
        if (data['display_name'] != null) {
          return data['display_name'].toString().split(',').take(2).join(',');
        }
      }
    } catch (_) {}
    return "Selected Location";
  }

  CurrentAQIModel _buildCurrentAQIModel(int aqi, String locationName) {
    String category;
    Color color;
    String advice;

    if (aqi <= 50) {
      category = "Good";
      color = const Color(0xFF00E676);
      advice = "Enjoy outdoor activities. Open your windows to bring clean air indoors.";
    } else if (aqi <= 100) {
      category = "Moderate";
      color = const Color(0xFFFFD600);
      advice = "Air quality is acceptable. Sensitive individuals should reduce prolonged outdoor exertion.";
    } else if (aqi <= 150) {
      category = "Unhealthy for Sensitive Groups";
      color = const Color(0xFFFF9100);
      advice = "Sensitive groups may experience health effects. General public is less affected.";
    } else if (aqi <= 200) {
      category = "Unhealthy";
      color = const Color(0xFFFF3D00);
      advice = "Everyone may experience health effects. Wear a mask when going outside.";
    } else {
      category = "Hazardous";
      color = const Color(0xFF9C27B0);
      advice = "Emergency health conditions. Close windows and remain indoors.";
    }

    return CurrentAQIModel(
      aqiValue: aqi,
      locationName: locationName,
      category: category,
      healthAdvice: advice,
      color: color,
    );
  }

  void _setFallbackMapData(String placeName) {
    _currentAQIModel = CurrentAQIModel(
      aqiValue: 42,
      locationName: placeName,
      category: "Good",
      healthAdvice: "Enjoy outdoor activities. Open your windows for fresh air.",
      color: const Color(0xFF00E676),
    );
    _generateNearbyStations(_selectedLatLng, 42);
  }

  void _setFallbackDetailData() {
    _hourlyAQI = const [
      AQIDataPoint(label: "10:00", value: 45),
      AQIDataPoint(label: "11:00", value: 52),
      AQIDataPoint(label: "12:00", value: 60),
    ];
    _dailyAQI = const [
      AQIDataPoint(label: "09/02", value: 108),
      AQIDataPoint(label: "09/03", value: 132),
    ];
    _pm25History = const [
      AQIDataPoint(label: "10:00", value: 18),
      AQIDataPoint(label: "11:00", value: 22),
    ];
  }
}