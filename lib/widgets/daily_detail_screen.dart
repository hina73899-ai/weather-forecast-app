import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/weather_model.dart';
import 'monthly_calendar_detail_screen.dart';

class DailyDetailScreen extends StatefulWidget {
  final DailyWeather daily;
  final String locationName;
  final int initialIndex;

  const DailyDetailScreen({
    super.key,
    required this.daily,
    this.locationName =
    "53c, PIA Housing Society, Revenue Employees Cooperative Housing So...",
    this.initialIndex = 0,
  });

  @override
  State<DailyDetailScreen> createState() => _DailyDetailScreenState();
}

class _DailyDetailScreenState extends State<DailyDetailScreen> {
  late int selectedIndex;

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialIndex;
  }

  String _getDayShort(String rawDate) {
    try {
      DateTime dt = DateTime.parse(rawDate);
      return DateFormat('E').format(dt);
    } catch (_) {
      return '';
    }
  }

  String _getDayFull(String rawDate) {
    try {
      DateTime dt = DateTime.parse(rawDate);
      return DateFormat('EEEE').format(dt);
    } catch (_) {
      return 'Wednesday';
    }
  }

  String _getMonthDate(String rawDate) {
    try {
      DateTime dt = DateTime.parse(rawDate);
      return DateFormat('MMM dd').format(dt);
    } catch (_) {
      return rawDate;
    }
  }

  String _getFullDate(String rawDate) {
    try {
      DateTime dt = DateTime.parse(rawDate);
      return DateFormat('MMM dd, yyyy').format(dt);
    } catch (_) {
      return 'Sep 02, 2026';
    }
  }

  IconData _getWeatherIcon(int code) {
    switch (code) {
      case 0:
        return Icons.wb_sunny_outlined;
      case 1:
      case 2:
      case 3:
        return Icons.cloud_outlined;
      default:
        return Icons.grain_outlined;
    }
  }

  dynamic _getProp(dynamic Function() getter, dynamic defaultValue) {
    try {
      final value = getter();
      if (value != null) return value;
    } catch (_) {}
    return defaultValue;
  }

  @override
  Widget build(BuildContext context) {
    final int count = widget.daily.time.length;
    const double itemWidth = 85.0;
    final double totalWidth = count * itemWidth;

    List<FlSpot> maxSpots = [];
    List<FlSpot> minSpots = [];

    for (int i = 0; i < count; i++) {
      maxSpots.add(FlSpot(i.toDouble(), widget.daily.maxTemp[i]));
      minSpots.add(FlSpot(i.toDouble(), widget.daily.minTemp[i]));
    }

    double globalMin = widget.daily.minTemp.reduce((a, b) => a < b ? a : b);
    double globalMax = widget.daily.maxTemp.reduce((a, b) => a > b ? a : b);

    // Selected Day Data
    final selectedDateStr = widget.daily.time[selectedIndex];
    final selectedMax = widget.daily.maxTemp[selectedIndex].round();
    final selectedMin = widget.daily.minTemp[selectedIndex].round();

    // Safe Property Fallbacks
    final rainChance = _getProp(
            () => (widget.daily as dynamic).precipitationMax[selectedIndex], 0);
    final humidity =
    _getProp(() => (widget.daily as dynamic).humidity[selectedIndex], 55);
    final dewPoint = _getProp(
            () => (widget.daily as dynamic).dewPoint[selectedIndex], 75);
    final windSpeed = _getProp(
            () => (widget.daily as dynamic).windSpeed[selectedIndex], 12.3);
    final cloudCover = _getProp(
            () => (widget.daily as dynamic).cloudCover[selectedIndex], 40);
    final uvIndex =
    _getProp(() => (widget.daily as dynamic).uvIndex[selectedIndex], 6.0);
    final pressure = _getProp(
            () => (widget.daily as dynamic).pressure[selectedIndex], 1012);
    final precipitation = _getProp(
            () => (widget.daily as dynamic).precipitationSum[selectedIndex], 0.0);

    return Scaffold(
      backgroundColor: const Color(0xFF1B1D28),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.locationName,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 2,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // ---------------- TOP SCROLLABLE GRAPH CONTAINER ----------------
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF282A3A),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: SizedBox(
                      width: totalWidth,
                      child: Column(
                        children: [
                          // Day Selection Buttons
                          Row(
                            children: List.generate(count, (index) {
                              final isSelected = index == selectedIndex;
                              return SizedBox(
                                width: itemWidth,
                                child: Center(
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        selectedIndex = index;
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? const Color(0xFF3F4257)
                                            : const Color(0xFF202230),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: isSelected
                                              ? Colors.white54
                                              : Colors.transparent,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Text(
                                            _getDayShort(widget.daily.time[index]),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            _getMonthDate(widget.daily.time[index]),
                                            style: const TextStyle(
                                              color: Colors.white54,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 16),

                          // Weather Icons Row
                          Row(
                            children: List.generate(count, (index) {
                              final code = widget.daily.weatherCode.length > index
                                  ? widget.daily.weatherCode[index]
                                  : 0;
                              return SizedBox(
                                width: itemWidth,
                                child: Icon(
                                  _getWeatherIcon(code),
                                  color: Colors.white70,
                                  size: 26,
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 10),

                          // Temp Overlay Graph Block
                          SizedBox(
                            height: 150,
                            width: totalWidth,
                            child: Stack(
                              children: [
                                // Dual Line Area Chart
                                Positioned.fill(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 24.0),
                                    child: LineChart(
                                      LineChartData(
                                        gridData: const FlGridData(show: false),
                                        titlesData:
                                        const FlTitlesData(show: false),
                                        borderData: FlBorderData(show: false),
                                        minX: 0,
                                        maxX: (count - 1).toDouble(),
                                        minY: globalMin - 10,
                                        maxY: globalMax + 10,
                                        betweenBarsData: [
                                          BetweenBarsData(
                                            fromIndex: 0,
                                            toIndex: 1,
                                            gradient: LinearGradient(
                                              colors: [
                                                Colors.orangeAccent
                                                    .withValues(alpha: 0.45),
                                                Colors.orangeAccent
                                                    .withValues(alpha: 0.05),
                                              ],
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                            ),
                                          )
                                        ],
                                        lineBarsData: [
                                          LineChartBarData(
                                            spots: maxSpots,
                                            isCurved: true,
                                            color: Colors.orangeAccent,
                                            barWidth: 2,
                                            dotData: FlDotData(
                                              show: true,
                                              getDotPainter: (spot, percent,
                                                  barData, index) =>
                                                  FlDotCirclePainter(
                                                    radius:
                                                    index == selectedIndex ? 5 : 3,
                                                    color: index == selectedIndex
                                                        ? Colors.white
                                                        : Colors.orangeAccent,
                                                    strokeWidth: 2,
                                                    strokeColor: Colors.orangeAccent,
                                                  ),
                                            ),
                                          ),
                                          LineChartBarData(
                                            spots: minSpots,
                                            isCurved: true,
                                            color: Colors.orange,
                                            barWidth: 2,
                                            dotData: FlDotData(
                                              show: true,
                                              getDotPainter: (spot, percent,
                                                  barData, index) =>
                                                  FlDotCirclePainter(
                                                    radius:
                                                    index == selectedIndex ? 5 : 3,
                                                    color: index == selectedIndex
                                                        ? Colors.white
                                                        : Colors.orange,
                                                    strokeWidth: 2,
                                                    strokeColor: Colors.orange,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                // Max & Min Temperature Texts Above/Below Chart Dots
                                Positioned.fill(
                                  child: Row(
                                    children: List.generate(count, (index) {
                                      final max =
                                      widget.daily.maxTemp[index].round();
                                      final min =
                                      widget.daily.minTemp[index].round();
                                      return SizedBox(
                                        width: itemWidth,
                                        child: Column(
                                          mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "$max°",
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                            Text(
                                              "$min°",
                                              style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Rain Chance Row
                          Row(
                            children: List.generate(count, (index) {
                              final rain = widget.daily.precipitationMax.length >
                                  index
                                  ? widget.daily.precipitationMax[index]
                                  : 0;
                              return SizedBox(
                                width: itemWidth,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.grain,
                                        color: Colors.white54, size: 14),
                                    const SizedBox(width: 4),
                                    Text(
                                      "$rain%",
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 12),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 16),

                          // Rain Amount Row
                          Row(
                            children: List.generate(count, (index) {
                              return SizedBox(
                                width: itemWidth,
                                child: const Center(
                                  child: Text(
                                    "0 in",
                                    style: TextStyle(
                                      color: Colors.white54,
                                      fontSize: 12,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Button inside top container
// ---------------- TOP CONTAINER FOOTER BUTTON ----------------
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00A8B5),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              onPressed: () {
                // Direct Context Push with MaterialPageRoute
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => MonthlyCalendarDetailScreen(
                      daily: widget.daily,
                      locationName: widget.locationName,
                    ),
                  ),
                );
              },
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Show next 30 days",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward,
                    color: Colors.white,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ---------------- BOTTOM SELECTED DAY DETAILS ----------------
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF282A3A),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Detail Card Top Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getDayFull(selectedDateStr),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _getFullDate(selectedDateStr),
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.arrow_drop_up,
                                      color: Colors.deepOrangeAccent, size: 18),
                                  Text(
                                    "$selectedMax°F",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.arrow_drop_down,
                                      color: Colors.lightBlueAccent, size: 18),
                                  Text(
                                    "$selectedMin°F",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                "Scattered clouds",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.cloud,
                            color: Colors.white70,
                            size: 38,
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  const Divider(color: Colors.white12, thickness: 1),
                  const SizedBox(height: 12),

                  // 2-Column Metrics Grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 2.35,
                    children: [
                      _DetailItem(
                        icon: Icons.grain,
                        value: '$rainChance%',
                        title: 'Chance of rain',
                      ),
                      _DetailItem(
                        icon: Icons.water_drop_outlined,
                        value: '$humidity%',
                        title: 'Humidity',
                      ),
                      _DetailItem(
                        icon: Icons.thermostat_outlined,
                        value: '$dewPoint°F',
                        title: 'Dew point',
                      ),
                      _DetailItem(
                        icon: Icons.air,
                        value: '$windSpeed mph',
                        title: 'Wind speed',
                      ),
                      _DetailItem(
                        icon: Icons.cloud_outlined,
                        value: '$cloudCover%',
                        title: 'Cloud cover',
                      ),
                      _DetailItem(
                        icon: Icons.wb_sunny_outlined,
                        value: '$uvIndex',
                        title: 'UV Index',
                      ),
                      _DetailItem(
                        icon: Icons.speed_outlined,
                        value: '$pressure hPa',
                        title: 'Pressure',
                      ),
                      _DetailItem(
                        icon: Icons.thunderstorm_outlined,
                        value: '$precipitation in',
                        title: 'Precipitation',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String title;

  const _DetailItem({
    required this.icon,
    required this.value,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF383A4B),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white38, width: 1),
            ),
            child: Icon(icon, color: Colors.white70, size: 19),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}