import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/weather_model.dart';

class HourlyDetailScreen extends StatefulWidget {
  final HourlyWeather hourly;
  final String locationName;
  final int initialIndex;

  const HourlyDetailScreen({
    super.key,
    required this.hourly,
    this.locationName =
    "53c, PIA Housing Society, Revenue Employees Cooperative Housing So.",
    this.initialIndex = 0,
  });

  @override
  State<HourlyDetailScreen> createState() => _HourlyDetailScreenState();
}

class _HourlyDetailScreenState extends State<HourlyDetailScreen> {
  late int selectedIndex;

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialIndex;
  }

  // Time format updated to correctly handle AM/PM transition (e.g. 12 PM, 1 PM)
  String _formatTime(String rawTime) {
    try {
      DateTime dt = DateTime.parse(rawTime);
      return DateFormat('h:mm').format(dt);
    } catch (_) {
      return rawTime;
    }
  }

  String _getPeriod(String rawTime) {
    try {
      DateTime dt = DateTime.parse(rawTime);
      return DateFormat('a').format(dt); // Returns 'AM' or 'PM' dynamically
    } catch (_) {
      return '';
    }
  }

  String _formatFullDate(String rawTime) {
    try {
      DateTime dt = DateTime.parse(rawTime);
      return DateFormat('MMM dd, yyyy').format(dt);
    } catch (_) {
      return 'Sep 02, 2026';
    }
  }

  // Safe dynamic accessor to prevent app crashes if model fields are missing
  dynamic _getProp(dynamic Function() getter, dynamic defaultValue) {
    try {
      final value = getter();
      if (value != null) return value;
    } catch (_) {}
    return defaultValue;
  }

  @override
  Widget build(BuildContext context) {
    final int count =
    widget.hourly.time.length > 24 ? 24 : widget.hourly.time.length;
    const double itemWidth = 85.0;
    final double totalWidth = count * itemWidth;

    List<FlSpot> spots = [];
    for (int i = 0; i < count; i++) {
      spots.add(FlSpot(i.toDouble(), widget.hourly.temperature[i]));
    }

    double minTemp = widget.hourly.temperature.reduce((a, b) => a < b ? a : b);
    double maxTemp = widget.hourly.temperature.reduce((a, b) => a > b ? a : b);

    // Selected Hour Dynamic Data
    final selectedTimeStr = widget.hourly.time[selectedIndex];
    final selectedTemp = widget.hourly.temperature[selectedIndex].round();

    // Safe Dynamic Access
    final rainChance = _getProp(
            () => (widget.hourly as dynamic).precipitation[selectedIndex], 0);
    final humidity =
    _getProp(() => (widget.hourly as dynamic).humidity[selectedIndex], 60);
    final dewPoint = _getProp(
            () => (widget.hourly as dynamic).dewPoint[selectedIndex], 77);
    final windSpeed = _getProp(
            () => (widget.hourly as dynamic).windSpeed[selectedIndex], 4.7);
    final cloudCover = _getProp(
            () => (widget.hourly as dynamic).cloudCover[selectedIndex], 41);
    final uvIndex =
    _getProp(() => (widget.hourly as dynamic).uvIndex[selectedIndex], 5.4);
    final pressure = _getProp(
            () => (widget.hourly as dynamic).pressure[selectedIndex], 1005);
    final precipitationAmount = _getProp(
            () => (widget.hourly as dynamic).precipitationAmount[selectedIndex],
        0);

    return Scaffold(
      backgroundColor: const Color(0xFF191B26),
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
            // ---------------- TOP SCROLLABLE FORECAST CONTAINER ----------------
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF292B3A),
                borderRadius: BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: SizedBox(
                  width: totalWidth,
                  child: Column(
                    children: [
                      // Time Buttons Row (Proper 12 PM / 1 PM handling)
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
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0xFF3F4357)
                                        : const Color(0xFF212330),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isSelected
                                          ? Colors.white54
                                          : Colors.transparent,
                                    ),
                                  ),
                                  child: RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: _formatTime(
                                              widget.hourly.time[index]),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        TextSpan(
                                          text:
                                          " ${_getPeriod(widget.hourly.time[index])}",
                                          style: const TextStyle(
                                            color: Colors.white54,
                                            fontSize: 9,
                                          ),
                                        ),
                                      ],
                                    ),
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
                          return const SizedBox(
                            width: itemWidth,
                            child: Icon(
                              Icons.cloud_outlined,
                              color: Colors.white70,
                              size: 26,
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 12),

                      // Temperature Values Row
                      Row(
                        children: List.generate(count, (index) {
                          final temp =
                          widget.hourly.temperature[index].round();
                          return SizedBox(
                            width: itemWidth,
                            child: Center(
                              child: Text(
                                "$temp°",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 4),

                      // Area Line Chart
                      SizedBox(
                        height: 70,
                        width: totalWidth,
                        child: LineChart(
                          LineChartData(
                            gridData: const FlGridData(show: false),
                            titlesData: const FlTitlesData(show: false),
                            borderData: FlBorderData(show: false),
                            minX: 0,
                            maxX: (count - 1).toDouble(),
                            minY: minTemp - 3,
                            maxY: maxTemp + 3,
                            lineBarsData: [
                              LineChartBarData(
                                spots: spots,
                                isCurved: true,
                                color: Colors.orangeAccent,
                                barWidth: 2,
                                belowBarData: BarAreaData(
                                  show: true,
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.orangeAccent.withValues(alpha: 0.35),
                                      Colors.orangeAccent.withValues(alpha: 0.0),
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                ),
                                dotData: FlDotData(
                                  show: true,
                                  getDotPainter:
                                      (spot, percent, barData, index) =>
                                      FlDotCirclePainter(
                                        radius: index == selectedIndex ? 5 : 3,
                                        color: index == selectedIndex
                                            ? Colors.white
                                            : Colors.orangeAccent,
                                        strokeWidth: 2,
                                        strokeColor: Colors.orangeAccent,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Rain Chance Row
                      Row(
                        children: List.generate(count, (index) {
                          final rain = _getProp(
                                  () => (widget.hourly as dynamic)
                                  .precipitation[index],
                              0);
                          return SizedBox(
                            width: itemWidth,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.umbrella_outlined,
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
                          final pAmount = _getProp(
                                  () => (widget.hourly as dynamic)
                                  .precipitationAmount[index],
                              0);
                          return SizedBox(
                            width: itemWidth,
                            child: Center(
                              child: Text(
                                "$pAmount in",
                                style: const TextStyle(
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
            ),

            const SizedBox(height: 12),

            // ---------------- BOTTOM HOUR DETAIL CONTAINER ----------------
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF292B3A),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Detail Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${_formatTime(selectedTimeStr)} ${_getPeriod(selectedTimeStr)}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatFullDate(selectedTimeStr),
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
                              Text(
                                "$selectedTemp°F",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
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
                            size: 40,
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  const Divider(color: Colors.white12, thickness: 1),
                  const SizedBox(height: 12),

                  // Detail Grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 2.35,
                    children: [
                      _WeatherDetailItem(
                        icon: Icons.umbrella_outlined,
                        value: '$rainChance%',
                        title: 'Chance of rain',
                      ),
                      _WeatherDetailItem(
                        icon: Icons.water_drop_outlined,
                        value: '$humidity%',
                        title: 'Humidity',
                      ),
                      _WeatherDetailItem(
                        icon: Icons.thermostat_outlined,
                        value: '$dewPoint°F',
                        title: 'Dew point',
                      ),
                      _WeatherDetailItem(
                        icon: Icons.air,
                        value: '$windSpeed mph',
                        title: 'Wind speed',
                      ),
                      _WeatherDetailItem(
                        icon: Icons.cloud_outlined,
                        value: '$cloudCover%',
                        title: 'Cloud cover',
                      ),
                      _WeatherDetailItem(
                        icon: Icons.wb_sunny_outlined,
                        value: '$uvIndex',
                        title: 'UV Index',
                      ),
                      _WeatherDetailItem(
                        icon: Icons.speed_outlined,
                        value: '$pressure hPa',
                        title: 'Pressure',
                      ),
                      _WeatherDetailItem(
                        icon: Icons.thunderstorm_outlined,
                        value: '$precipitationAmount in',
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

class _WeatherDetailItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String title;

  const _WeatherDetailItem({
    required this.icon,
    required this.value,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF3A3C4B),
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