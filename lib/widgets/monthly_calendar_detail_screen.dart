import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/weather_model.dart';

class MonthlyCalendarDetailScreen extends StatefulWidget {
  final DailyWeather daily;
  final String locationName;

  const MonthlyCalendarDetailScreen({
    super.key,
    required this.daily,
    required this.locationName,
  });

  @override
  State<MonthlyCalendarDetailScreen> createState() =>
      _MonthlyCalendarDetailScreenState();
}

class _MonthlyCalendarDetailScreenState
    extends State<MonthlyCalendarDetailScreen> {
  DateTime currentMonth = DateTime(2026, 9, 1);
  int selectedDateIndex = 1; // Default selected date: Sep 02
  int selectedMetricIndex = 0; // 0: Temp, 1: Rain, 2: Humidity, etc.

  final List<String> daysOfWeek = [
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat'
  ];

  final List<IconData> metricIcons = [
    Icons.thermostat_outlined,
    Icons.grain,
    Icons.water_drop_outlined,
    Icons.air,
    Icons.cloud_outlined,
    Icons.wb_sunny_outlined,
    Icons.speed_outlined,
  ];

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

  @override
  Widget build(BuildContext context) {
    // Calendar layout calculations
    final firstDayOfMonth =
    DateTime(currentMonth.year, currentMonth.month, 1);
    final daysInMonth =
        DateTime(currentMonth.year, currentMonth.month + 1, 0).day;
    final startingWeekday = firstDayOfMonth.weekday % 7; // Sun = 0

    return Scaffold(
      backgroundColor: const Color(0xFF091236),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.locationName,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Month Navigation Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, color: Colors.white54),
                    onPressed: () {
                      setState(() {
                        currentMonth = DateTime(
                            currentMonth.year, currentMonth.month - 1, 1);
                      });
                    },
                  ),
                  Text(
                    DateFormat('MMMM yyyy').format(currentMonth),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon:
                    const Icon(Icons.chevron_right, color: Colors.white54),
                    onPressed: () {
                      setState(() {
                        currentMonth = DateTime(
                            currentMonth.year, currentMonth.month + 1, 1);
                      });
                    },
                  ),
                ],
              ),
            ),

            // 2. Weekday Labels Row
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 2.2,
              ),
              itemCount: 7,
              itemBuilder: (context, index) {
                return Center(
                  child: Text(
                    daysOfWeek[index],
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              },
            ),

            // 3. Calendar Grid (30 Days with weather details)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 0.72,
              ),
              itemCount: startingWeekday + daysInMonth,
              itemBuilder: (context, index) {
                if (index < startingWeekday) {
                  return const SizedBox.shrink();
                }

                final dayNumber = index - startingWeekday + 1;
                final dataIndex = dayNumber - 1;

                // Safe fallback checking
                final bool hasData = dataIndex < widget.daily.time.length;
                final int maxTemp = hasData
                    ? widget.daily.maxTemp[dataIndex].round()
                    : 100;
                final int minTemp = hasData
                    ? widget.daily.minTemp[dataIndex].round()
                    : 80;
                final int weatherCode = hasData &&
                    widget.daily.weatherCode.length > dataIndex
                    ? widget.daily.weatherCode[dataIndex]
                    : 0;

                final isSelected = dataIndex == selectedDateIndex;

                return GestureDetector(
                  onTap: () {
                    if (hasData) {
                      setState(() {
                        selectedDateIndex = dataIndex;
                      });
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF1D2F6F)
                          : const Color(0xFF0F1843),
                      border: Border.all(
                        color: isSelected
                            ? Colors.cyanAccent
                            : Colors.white.withValues(alpha: 0.08),
                        width: isSelected ? 1.5 : 0.5,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Day Number & Icon
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$dayNumber',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              _getWeatherIcon(weatherCode),
                              color: Colors.white70,
                              size: 11,
                            ),
                          ],
                        ),
                        // Max ~ Min Temp Text
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '$maxTemp° ~ $minTemp°',
                            style: TextStyle(
                              color: maxTemp >= 100
                                  ? Colors.orangeAccent
                                  : Colors.lightBlueAccent,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        // Precipitation / Rain Chance
                        const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.grain,
                                  color: Colors.white38, size: 9),
                              SizedBox(width: 1),
                              Text(
                                '0%',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                "Choose a date to view detail",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // 4. Metric Selector Bar (Temperature, Rain, Humidity, etc.)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: const BoxDecoration(
                color: Color(0xFF1B2349),
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Column(
                children: [
                  Padding(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(metricIcons.length, (index) {
                        final isSelected = selectedMetricIndex == index;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedMetricIndex = index;
                            });
                          },
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF00A8B5)
                                  : const Color(0xFF283158),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              metricIcons[index],
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        );
                      }),
                    ),
                  ),

                  // 5. Selected Days Temperature Chart
                  _buildBottomDetailChart(),
                ],
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomDetailChart() {
    // Generate 5 days data chunk starting from selected index
    int start = selectedDateIndex;
    int count = widget.daily.time.length;

    List<FlSpot> maxSpots = [];
    List<FlSpot> minSpots = [];
    List<String> days = [];
    List<String> dates = [];

    for (int i = 0; i < 5; i++) {
      int currIndex = (start + i) < count ? (start + i) : count - 1;
      maxSpots.add(FlSpot(i.toDouble(), widget.daily.maxTemp[currIndex]));
      minSpots.add(FlSpot(i.toDouble(), widget.daily.minTemp[currIndex]));

      try {
        DateTime dt = DateTime.parse(widget.daily.time[currIndex]);
        days.add(DateFormat('E').format(dt));
        dates.add(DateFormat('MMM dd').format(dt));
      } catch (_) {
        days.add('Wed');
        dates.add('Sep 02');
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: const BoxDecoration(
        color: Color(0xFF141C3E),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      child: Column(
        children: [
          // Dynamic Headers for dates
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(5, (index) {
              return Column(
                children: [
                  Text(
                    days[index],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dates[index],
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 11,
                    ),
                  ),
                ],
              );
            }),
          ),

          const SizedBox(height: 20),

          // Dual Line FlChart Graph
          SizedBox(
            height: 140,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: 4,
                betweenBarsData: [
                  BetweenBarsData(
                    fromIndex: 0,
                    toIndex: 1,
                    gradient: LinearGradient(
                      colors: [
                        Colors.deepOrange.withValues(alpha: 0.4),
                        Colors.orangeAccent.withValues(alpha: 0.1),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ],
                lineBarsData: [
                  LineChartBarData(
                    spots: maxSpots,
                    isCurved: true,
                    color: Colors.deepOrangeAccent,
                    barWidth: 2,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) =>
                          FlDotCirclePainter(
                            radius: 4,
                            color: Colors.white,
                            strokeWidth: 2,
                            strokeColor: Colors.deepOrangeAccent,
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
                      getDotPainter: (spot, percent, barData, index) =>
                          FlDotCirclePainter(
                            radius: 4,
                            color: Colors.white,
                            strokeWidth: 2,
                            strokeColor: Colors.orange,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}