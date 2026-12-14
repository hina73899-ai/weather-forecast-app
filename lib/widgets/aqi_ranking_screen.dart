import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:country_flags/country_flags.dart';

// import '../models/aqi_model.dart';
import '../view_models/aqi_view_model.dart';

class AqiRankingScreen extends StatefulWidget {
  const AqiRankingScreen({super.key});

  @override
  State<AqiRankingScreen> createState() => _AqiRankingScreenState();
}

class _AqiRankingScreenState extends State<AqiRankingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AQIViewModel>().fetchAQIRanking();
    });
  }

  Color _getAqiBadgeColor(int aqi) {
    if (aqi <= 50) return const Color(0xFF00E676); // Good (Green)
    if (aqi <= 100) return const Color(0xFFD4E157); // Moderate (Yellow)
    if (aqi <= 150) return const Color(0xFFFF9800); // Unhealthy Sensitive (Orange)
    if (aqi <= 200) return const Color(0xFFFF1744); // Unhealthy (Red)
    return const Color(0xFF8E24AA); // Hazardous (Purple)
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AQIViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFF1F212E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F212E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Most Polluted Cities",
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: viewModel.isLoadingRankingData
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : Column(
        children: [
          // Table Headers
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Row(
              children: [
                SizedBox(
                  width: 30,
                  child: Text(
                    "#",
                    style: TextStyle(color: Colors.white54, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: Text(
                    "Major City",
                    style: TextStyle(color: Colors.white54, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  "US AQI",
                  style: TextStyle(color: Colors.white54, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          // City Ranking List
          Expanded(
            child: ListView.builder(
              itemCount: viewModel.rankingList.length,
              itemBuilder: (context, index) {
                final item = viewModel.rankingList[index];
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                  child: Row(
                    children: [
                      // Rank Number
                      SizedBox(
                        width: 30,
                        child: Text(
                          "${item.rank}",
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),

                      // Country Flag
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: CountryFlag.fromCountryCode(
                          item.countryCode,
                          height: 32,
                          width: 32,
                          shape: const Circle(),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // City Name
                      Expanded(
                        child: Text(
                          item.cityName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      // AQI Value Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: _getAqiBadgeColor(item.aqi),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "${item.aqi}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}