import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

class AQIDetailScreen extends StatefulWidget {
  final String location;
  final double lat;
  final double lng;

  const AQIDetailScreen({
    super.key,
    this.location = "Selected Location",
    this.lat = 31.4485,
    this.lng = 74.2720,
  });

  @override
  State<AQIDetailScreen> createState() => _AQIDetailScreenState();
}

class _AQIDetailScreenState extends State<AQIDetailScreen> {
  bool _isLoading = true;

  List<AQIDataPoint> _hourlyAQI = [];
  List<AQIDataPoint> _dailyAQI = [];
  List<AQIDataPoint> _pm25History = [];

  @override
  void initState() {
    super.initState();
    _fetchLiveAQIHistory();
  }

  // Live Open-Meteo API Integration for Detailed Graph Data
  Future<void> _fetchLiveAQIHistory() async {
    try {
      final String url =
          'https://air-quality-api.open-meteo.com/v1/air-quality?latitude=${widget.lat}&longitude=${widget.lng}&hourly=us_aqi,pm2_5&daily=us_aqi_max&timezone=auto';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // 1. Process Hourly AQI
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

        // 2. Process Daily AQI Forecast
        List<dynamic> dailyTime = data['daily']['time'] ?? [];
        List<dynamic> dailyAqiMax = data['daily']['us_aqi_max'] ?? [];

        List<AQIDataPoint> tempDaily = [];
        for (int i = 0; i < dailyTime.length && i < 7; i++) {
          String dateStr = dailyTime[i].toString(); // YYYY-MM-DD
          List<String> parts = dateStr.split('-');
          String shortDate = "${parts[1]}/${parts[2]}";

          double maxAqi = (dailyAqiMax[i] ?? 50).toDouble();
          tempDaily.add(AQIDataPoint(label: shortDate, value: maxAqi));
        }

        setState(() {
          _hourlyAQI = tempHourly.isNotEmpty ? tempHourly : _getFallbackHourly();
          _pm25History = tempPm25.isNotEmpty ? tempPm25 : _getFallbackPM25();
          _dailyAQI = tempDaily.isNotEmpty ? tempDaily : _getFallbackDaily();
          _isLoading = false;
        });
      } else {
        _loadFallbackData();
      }
    } catch (_) {
      _loadFallbackData();
    }
  }

  void _loadFallbackData() {
    setState(() {
      _hourlyAQI = _getFallbackHourly();
      _dailyAQI = _getFallbackDaily();
      _pm25History = _getFallbackPM25();
      _isLoading = false;
    });
  }

  List<AQIDataPoint> _getFallbackHourly() => const [
    AQIDataPoint(label: "10:00", value: 45),
    AQIDataPoint(label: "11:00", value: 52),
    AQIDataPoint(label: "12:00", value: 60),
    AQIDataPoint(label: "13:00", value: 58),
    AQIDataPoint(label: "14:00", value: 50),
  ];

  List<AQIDataPoint> _getFallbackDaily() => const [
    AQIDataPoint(label: "MON", value: 48),
    AQIDataPoint(label: "TUE", value: 65),
    AQIDataPoint(label: "WED", value: 70),
    AQIDataPoint(label: "THU", value: 55),
    AQIDataPoint(label: "FRI", value: 80),
  ];

  List<AQIDataPoint> _getFallbackPM25() => const [
    AQIDataPoint(label: "10:00", value: 18),
    AQIDataPoint(label: "11:00", value: 22),
    AQIDataPoint(label: "12:00", value: 25),
    AQIDataPoint(label: "13:00", value: 20),
    AQIDataPoint(label: "14:00", value: 16),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E202C),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          "AQI Details",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Location Header
            Row(
              children: [
                const Icon(Icons.location_on_outlined, color: Colors.white, size: 20),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    widget.location,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 1. Hourly AQI Card
            _ChartContainerCard(
              title: "Hourly AQI",
              child: SizedBox(
                width: double.infinity,
                height: 220,
                child: CustomPaint(
                  painter: AQIGraphPainter(dataPoints: _hourlyAQI),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 2. Daily AQI Card
            _ChartContainerCard(
              title: "Daily AQI Forecast",
              child: SizedBox(
                width: double.infinity,
                height: 230,
                child: CustomPaint(
                  painter: AQIGraphPainter(dataPoints: _dailyAQI),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 3. Pollutant History Card
            _ChartContainerCard(
              title: "Pollutant history",
              headerExtra: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF009EA9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  "PM2.5",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              child: SizedBox(
                height: 220,
                width: double.infinity,
                child: CustomPaint(
                  painter: AQIGraphPainter(
                    dataPoints: _pm25History,
                    maxScaleValue: 100,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================
// HELPER MODELS & CUSTOM PAINTER
// =========================================================

class AQIDataPoint {
  final String label;
  final double value;

  const AQIDataPoint({required this.label, required this.value});
}

class _ChartContainerCard extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? headerExtra;

  const _ChartContainerCard({
    required this.title,
    required this.child,
    this.headerExtra,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2B2D3B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (headerExtra != null) ...[
            const SizedBox(height: 10),
            headerExtra!,
          ],
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class AQIGraphPainter extends CustomPainter {
  final List<AQIDataPoint> dataPoints;
  final double maxScaleValue;

  AQIGraphPainter({
    required this.dataPoints,
    this.maxScaleValue = 200,
  });

  Color _getAQIColor(double value) {
    if (value < 50) return const Color(0xFF3DBE5B);
    if (value < 100) return const Color(0xFFF2B705);
    if (value < 150) return const Color(0xFFFF681F);
    return const Color(0xFFE53935);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    const left = 20.0;
    final right = width - 20.0;
    const top = 30.0;
    final bottom = height - 35.0;
    final chartWidth = right - left;
    final chartHeight = bottom - top;

    // Grid Background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width, height),
      Paint()..color = const Color(0xFF171820),
    );

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final y = top + (chartHeight / 4) * i;
      canvas.drawLine(Offset(left, y), Offset(right, y), gridPaint);
    }

    final n = dataPoints.length;
    if (n < 2) return;

    for (int i = 0; i < n; i++) {
      final x = left + (chartWidth / (n - 1)) * i;
      canvas.drawLine(Offset(x, top), Offset(x, bottom), gridPaint);
    }

    // Points mapping
    final xs = List<double>.generate(n, (i) => left + (chartWidth / (n - 1)) * i);
    final ys = List<double>.generate(
      n,
          (i) => bottom - (dataPoints[i].value / maxScaleValue).clamp(0.0, 1.0) * chartHeight,
    );

    // Smooth Curve Path
    final path = Path()..moveTo(xs[0], ys[0]);
    for (int i = 0; i < n - 1; i++) {
      final controlX1 = xs[i] + (xs[i + 1] - xs[i]) / 2;
      final controlY1 = ys[i];
      final controlX2 = xs[i] + (xs[i + 1] - xs[i]) / 2;
      final controlY2 = ys[i + 1];

      path.cubicTo(
        controlX1,
        controlY1,
        controlX2,
        controlY2,
        xs[i + 1],
        ys[i + 1],
      );
    }

    // Gradient Fill
    final fillPath = Path.from(path)
      ..lineTo(right, bottom)
      ..lineTo(left, bottom)
      ..close();

    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        _getAQIColor(dataPoints.last.value).withValues(alpha: 0.85),
        Colors.yellow.withValues(alpha: 0.50),
        Colors.green.withValues(alpha: 0.20),
      ],
    );

    canvas.drawPath(
      fillPath,
      Paint()..shader = gradient.createShader(Rect.fromLTWH(left, top, chartWidth, chartHeight)),
    );

    // Stroke
    canvas.drawPath(
      path,
      Paint()
        ..color = _getAQIColor(dataPoints.last.value)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // Dots & Labels
    for (int i = 0; i < n; i++) {
      final ptColor = _getAQIColor(dataPoints[i].value);

      canvas.drawCircle(Offset(xs[i], ys[i]), 5, Paint()..color = ptColor);
      canvas.drawCircle(Offset(xs[i], ys[i]), 3, Paint()..color = Colors.white);

      // Value Text
      final valPainter = TextPainter(
        text: TextSpan(
          text: dataPoints[i].value.toInt().toString(),
          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      double valX = xs[i] - valPainter.width / 2;
      valX = valX.clamp(2.0, width - valPainter.width - 2);
      valPainter.paint(canvas, Offset(valX, ys[i] - 18));

      // Date/Time Text
      final labelLines = dataPoints[i].label.split('\n');
      double currentY = bottom + 4;

      for (var line in labelLines) {
        final labelPainter = TextPainter(
          text: TextSpan(
            text: line,
            style: const TextStyle(color: Colors.white70, fontSize: 8.5),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        double labelX = xs[i] - labelPainter.width / 2;
        labelX = labelX.clamp(2.0, width - labelPainter.width - 2);
        labelPainter.paint(canvas, Offset(labelX, currentY));
        currentY += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant AQIGraphPainter oldDelegate) => true;
}