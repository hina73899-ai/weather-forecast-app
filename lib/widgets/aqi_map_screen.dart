import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/aqi_model.dart';
import '../view_models/aqi_view_model.dart';
// import 'aqi_detail_screen.dart';

class AQIMapScreen extends StatefulWidget {
  const AQIMapScreen({super.key});

  @override
  State<AQIMapScreen> createState() => _AQIMapScreenState();
}

class _AQIMapScreenState extends State<AQIMapScreen> {
  final MapController _mapController = MapController();

  // Track selected station for showing bottom detail card (Figma Image 3)
  AQIStationModel? _selectedStation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AQIViewModel>().fetchUserLocationAndAQI();
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AQIViewModel>();
    // final model = viewModel.currentAQIModel;

    return Scaffold(
      backgroundColor: const Color(0xFF1B1D29),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B1D29),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          children: [
            Text(
              "AQI Map",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 2),
            Text(
              "Tap a station to view full AQI data",
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white),
            onPressed: () {},
          )
        ],
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // =====================================================
          // FLUTTER MAP
          // =====================================================
          Positioned.fill(
            bottom: MediaQuery.of(context).size.height * 0.42,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: viewModel.selectedLatLng,
                    initialZoom: 12,
                    onTap: (tapPosition, latLng) {
                      viewModel.updateSelectedLocation(latLng);
                      setState(() {
                        _selectedStation = null; // Reset selection on blank map tap
                      });
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.your_app',
                    ),

                    // Display Markers for Stations
                    MarkerLayer(
                      markers: viewModel.stations.map((station) {
                        return Marker(
                          point: LatLng(station.lat, station.lng),
                          width: 60,
                          height: 60,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedStation = station;
                              });
                              _mapController.move(LatLng(station.lat, station.lng), 14);
                            },
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _getAqiColor(station.aqi),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${station.aqi}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.location_on, color: Colors.red, size: 28),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),

                // My Location Button
                Positioned(
                  top: 12,
                  left: 12,
                  child: FloatingActionButton.small(
                    backgroundColor: Colors.white,
                    onPressed: () async {
                      await viewModel.fetchUserLocationAndAQI();
                      _mapController.move(viewModel.selectedLatLng, 12);
                    },
                    child: const Icon(Icons.my_location, color: Color(0xFF009EA9)),
                  ),
                ),
              ],
            ),
          ),

          // =========================================================
          // BOTTOM CONTAINER (Stations List OR Selected Dialog/Card)
          // =========================================================
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.45,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFF1E2235),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: _selectedStation == null
                  ? _buildStationsList(viewModel)
                  : _buildSelectedStationCard(_selectedStation!),
            ),
          ),
        ],
      ),
    );
  }

  // FIGMA IMAGE 2: List of Nearby Stations
  Widget _buildStationsList(AQIViewModel viewModel) {
    if (viewModel.isLoadingMapData) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Monitoring stations (${viewModel.stations.length}):",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.separated(
              itemCount: viewModel.stations.length,
              separatorBuilder: (_, _) => const Divider(color: Colors.white12),
              itemBuilder: (context, index) {
                final station = viewModel.stations[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: _getAqiColor(station.aqi),
                    child: Text(
                      '${station.aqi}',
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    station.name,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.near_me_outlined, color: Colors.white54, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        "${station.distanceKm}km",
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                  onTap: () {
                    setState(() {
                      _selectedStation = station;
                    });
                    _mapController.move(LatLng(station.lat, station.lng), 14);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // FIGMA IMAGE 3: Selected Station Bottom Dialogue
  Widget _buildSelectedStationCard(AQIStationModel station) {
    Color color = _getAqiColor(station.aqi);

    return Container(
      height: 500,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Color(0xFF2B438E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Air quality index taken from meteorological\nstation:",
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white70, size: 20),
                onPressed: () {
                  setState(() {
                    _selectedStation = null;
                  });
                },
              )
            ],
          ),
          Text(
            station.name,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            "📍 ${station.distanceKm} km away",
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.face, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        "${station.aqi}",
                        style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "AQI (US Standard)",
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                  Text(
                    _getAqiCategory(station.aqi),
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Gradient progress bar like Figma 3
          Container(
            height: 6,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              gradient: const LinearGradient(
                colors: [Colors.green, Colors.yellow, Colors.orange, Colors.red, Colors.purple],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _getAqiAdvice(station.aqi),
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // Helper Methods for AQI Colors & Advice
  Color _getAqiColor(int aqi) {
    if (aqi <= 50) return Colors.greenAccent;
    if (aqi <= 100) return Colors.amber;
    if (aqi <= 150) return Colors.orange;
    return Colors.redAccent;
  }

  String _getAqiCategory(int aqi) {
    if (aqi <= 50) return "Good";
    if (aqi <= 100) return "Moderate";
    if (aqi <= 150) return "Unhealthy for Sensitive Groups";
    return "Unhealthy";
  }

  String _getAqiAdvice(int aqi) {
    if (aqi <= 50) {
      return "Enjoy outdoor activities. Open your windows to bring clean, fresh air indoors.";
    }
    return "Sensitive groups should reduce outdoor exercise.";
  }
}