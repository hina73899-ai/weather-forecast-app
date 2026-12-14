import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/weather_model.dart'; // Apni model file ka path check karein

class MoonPhaseCalendarScreen extends StatefulWidget {
  final DailyWeather daily;

  const MoonPhaseCalendarScreen({super.key, required this.daily});

  @override
  State<MoonPhaseCalendarScreen> createState() => _MoonPhaseCalendarScreenState();
}

class _MoonPhaseCalendarScreenState extends State<MoonPhaseCalendarScreen> {
  late DateTime _selectedDate;
  late DateTime _currentMonth;

  // ---------------- MOON PHASE CALCULATOR ENGINE ----------------
  static final DateTime _refFullMoon = DateTime.utc(2026, 8, 27, 13, 1);
  static const double _synodicMonth = 29.53058867;

  double _getMoonPhase(DateTime date) {
    double diffDays = date.difference(_refFullMoon).inSeconds / 86400.0;
    double cycles = diffDays / _synodicMonth;
    double phase = (cycles - cycles.floor()) + 0.5;
    return phase - phase.floor();
  }

  int _getIllumination(double phase) {
    double angle = phase * 2 * math.pi;
    double illumin = (1 - math.cos(angle)) / 2.0;
    return (illumin * 100).round();
  }

  String _getMoonPhaseName(double phase) {
    if (phase >= 0.97 || phase < 0.03) return "New Moon";
    if (phase >= 0.03 && phase < 0.22) return "Waxing Crescent";
    if (phase >= 0.22 && phase < 0.28) return "First Quarter";
    if (phase >= 0.28 && phase < 0.47) return "Waxing Gibbous";
    if (phase >= 0.47 && phase < 0.53) return "Full Moon";
    if (phase >= 0.53 && phase < 0.72) return "Waning Gibbous";
    if (phase >= 0.72 && phase < 0.78) return "Last Quarter";
    return "Waning Crescent";
  }

  int _daysToNextPhase(DateTime currentDate, double targetPhase) {
    double currentPhase = _getMoonPhase(currentDate);
    double phaseDiff = targetPhase - currentPhase;
    if (phaseDiff <= 0) phaseDiff += 1.0;
    return (phaseDiff * _synodicMonth).round();
  }

  dynamic _getProp(dynamic Function() getter, dynamic defaultValue) {
    try {
      final val = getter();
      if (val != null) return val;
    } catch (_) {}
    return defaultValue;
  }

  String _formatTimeString(dynamic rawTime, String fallback) {
    if (rawTime == null) return fallback;
    try {
      DateTime dt = DateTime.parse(rawTime.toString());
      return DateFormat('hh:mm a').format(dt);
    } catch (_) {
      return rawTime.toString().isNotEmpty ? rawTime.toString() : fallback;
    }
  }

  @override
  void initState() {
    super.initState();
    // Default selected date: Initialized from model or Current Date
    String rawDate = widget.daily.time.isNotEmpty
        ? widget.daily.time[0]
        : DateTime.now().toIso8601String();
    _selectedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    _currentMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
  }

  void _changeMonth(int increment) {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + increment, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Phase calculation for current selected date
    final double phase = _getMoonPhase(_selectedDate);
    final String phaseName = _getMoonPhaseName(phase);
    final int illumination = _getIllumination(phase);
    final int daysToNewMoon = _daysToNextPhase(_selectedDate, 0.0);
    final int daysToFullMoon = _daysToNextPhase(_selectedDate, 0.5);

    // Fetch dynamic times or apply fallback
    final rawMoonrise = _getProp(() => (widget.daily as dynamic).moonrise[0], null);
    final rawMoonset = _getProp(() => (widget.daily as dynamic).moonset[0], null);

    final String moonriseStr = _formatTimeString(rawMoonrise, "09:16 PM");
    final String moonsetStr = _formatTimeString(rawMoonset, "10:43 AM");

    return Scaffold(
      backgroundColor: const Color(0xFF09102B), // Dark Blue night background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          "Moon phase calendar",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          children: [
            const SizedBox(height: 10),

            // 1. HERO MOON GRAPHIC
            Center(
              child: CustomPaint(
                size: const Size(200, 200),
                painter: ExtendedMoonPainter(phaseRatio: phase),
              ),
            ),
            const SizedBox(height: 20),

            // 2. SELECTED MOON TITLE & DATE
            Text(
              phaseName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('MMM dd, yyyy').format(_selectedDate),
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),

            // 3. DETAILS CARD VIEW
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF192244),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  _DetailRow(label: "Illumination", value: "$illumination%"),
                  const Divider(color: Colors.white12, height: 1),
                  _DetailRow(label: "Moon rise", value: moonriseStr),
                  const Divider(color: Colors.white12, height: 1),
                  _DetailRow(label: "Moon set", value: moonsetStr),
                  const Divider(color: Colors.white12, height: 1),
                  _DetailRow(label: "Next new moon", value: "$daysToNewMoon days"),
                  const Divider(color: Colors.white12, height: 1),
                  _DetailRow(label: "Next full moon", value: "$daysToFullMoon days"),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 4. MONTHLY CALENDAR CARD
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF131B3B),
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Month Navigator Header (< September 2026 >)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: Colors.lightBlueAccent, size: 18),
                        onPressed: () => _changeMonth(-1),
                      ),
                      Text(
                        DateFormat('MMMM yyyy').format(_currentMonth),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.arrow_forward_ios_rounded,
                            color: Colors.lightBlueAccent, size: 18),
                        onPressed: () => _changeMonth(1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Weekday Header Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: const [
                      _DayHeader(title: "Sun"),
                      _DayHeader(title: "Mon"),
                      _DayHeader(title: "Tue"),
                      _DayHeader(title: "Wed"),
                      _DayHeader(title: "Thu"),
                      _DayHeader(title: "Fri"),
                      _DayHeader(title: "Sat"),
                    ],
                  ),
                  const Divider(color: Colors.white12, height: 24),

                  // Dynamic Moon Calendar Grid
                  _buildCalendarGrid(),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ---------------- CALENDAR GRID GENERATOR ----------------
  Widget _buildCalendarGrid() {
    final int daysInMonth =
    DateUtils.getDaysInMonth(_currentMonth.year, _currentMonth.month);
    final DateTime firstDayOfMonth =
    DateTime(_currentMonth.year, _currentMonth.month, 1);
    final int startingWeekday = firstDayOfMonth.weekday % 7; // Sunday = 0

    List<Widget> gridItems = [];

    // Empty spaces before 1st date
    for (int i = 0; i < startingWeekday; i++) {
      gridItems.add(const SizedBox());
    }

    // Days 1 to DaysInMonth
    for (int day = 1; day <= daysInMonth; day++) {
      final DateTime date =
      DateTime(_currentMonth.year, _currentMonth.month, day);
      final double dayPhase = _getMoonPhase(date);
      final String dayPhaseName = _getMoonPhaseName(dayPhase);

      final bool isSelected = DateUtils.isSameDay(date, _selectedDate);

      gridItems.add(
        GestureDetector(
          onTap: () {
            setState(() {
              _selectedDate = date;
            });
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Date Badge (Highlighted if selected)
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? Colors.orangeAccent : Colors.transparent,
                ),
                child: Center(
                  child: Text(
                    "$day",
                    style: TextStyle(
                      color: isSelected ? Colors.black : Colors.white,
                      fontSize: 13,
                      fontWeight:
                      isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),

              // Dynamic Moon Painting for each day
              CustomPaint(
                size: const Size(26, 26),
                painter: ExtendedMoonPainter(phaseRatio: dayPhase),
              ),
              const SizedBox(height: 4),

              // Phase Subtitle Name
              Text(
                dayPhaseName,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isSelected ? Colors.orangeAccent : Colors.white60,
                  fontSize: 8.5,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 14,
      crossAxisSpacing: 4,
      childAspectRatio: 0.40,
      children: gridItems,
    );
  }
}

// ---------------- HELPER WIDGETS ----------------

class _DayHeader extends StatelessWidget {
  final String title;
  const _DayHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white54,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 13.5),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- REALISTIC CANVAS MOON PAINTER ----------------

class ExtendedMoonPainter extends CustomPainter {
  final double phaseRatio;

  ExtendedMoonPainter({required this.phaseRatio});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Outer Atmosphere Glow Effect
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.2),
          Colors.transparent,
        ],
        stops: const [0.75, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.2));

    canvas.drawCircle(center, radius * 1.15, glowPaint);

    // Realistic Base Moon Texture Shader
    final moonBasePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        colors: const [
          Color(0xFFFFFFFF),
          Color(0xFFD3D6DF),
          Color(0xFF9EA3B2),
          Color(0xFF636878),
        ],
        stops: const [0.0, 0.35, 0.75, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, moonBasePaint);

    // Moon Craters
    final craterPaint = Paint()
      ..color = const Color(0xFF424755).withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
        Offset(center.dx - radius * 0.25, center.dy - radius * 0.2),
        radius * 0.18,
        craterPaint);
    canvas.drawCircle(
        Offset(center.dx + radius * 0.22, center.dy - radius * 0.28),
        radius * 0.14,
        craterPaint);
    canvas.drawCircle(
        Offset(center.dx + radius * 0.12, center.dy + radius * 0.25),
        radius * 0.22,
        craterPaint);
    canvas.drawCircle(
        Offset(center.dx - radius * 0.32, center.dy + radius * 0.18),
        radius * 0.12,
        craterPaint);

    // Phase Shadow Overlay Calculation
    double illumination = (1 - math.cos(phaseRatio * 2 * math.pi)) / 2.0;

    if (illumination < 0.98) {
      final shadowPaint = Paint()
        ..color = const Color(0xFF09102B).withValues(alpha: 0.88)
        ..style = PaintingStyle.fill;

      Path shadowPath = Path();
      shadowPath.addOval(Rect.fromCircle(center: center, radius: radius));

      Path shadowCut = Path();

      if (phaseRatio < 0.5) {
        // Waxing Phase
        double offset = (1.0 - (phaseRatio * 2)) * (radius * 2);
        shadowCut.addOval(Rect.fromLTWH(
          center.dx - radius + offset,
          center.dy - radius,
          radius * 2,
          radius * 2,
        ));
      } else {
        // Waning Phase
        double offset = ((phaseRatio - 0.5) * 2) * (radius * 2);
        shadowCut.addOval(Rect.fromLTWH(
          center.dx - radius - offset,
          center.dy - radius,
          radius * 2,
          radius * 2,
        ));
      }

      Path finalShadow =
      Path.combine(PathOperation.difference, shadowPath, shadowCut);
      canvas.drawPath(finalShadow, shadowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant ExtendedMoonPainter oldDelegate) {
    return oldDelegate.phaseRatio != phaseRatio;
  }
}