import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/weather_model.dart';
import 'moon_phase_calendar_screen.dart';
import 'top_right_notched_badge.dart'; // Apni badge widget import file path check karein

class MoonPhaseSection extends StatelessWidget {
  final DailyWeather daily;
  const MoonPhaseSection({super.key, required this.daily});

  // ---------------- MOON PHASE CALCULATOR ENGINE ----------------
  // Known reference Full Moon: Aug 27, 2026 13:01 UTC
  static final DateTime _refFullMoon = DateTime.utc(2026, 8, 27, 13, 1);
  static const double _synodicMonth = 29.53058867; // Days in a lunar cycle

  /// Returns phase ratio between 0.0 and 1.0
  /// 0.0 = New Moon, 0.25 = First Quarter, 0.5 = Full Moon, 0.75 = Last Quarter
  double _getMoonPhase(DateTime date) {
    double diffDays = date.difference(_refFullMoon).inSeconds / 86400.0;
    double cycles = diffDays / _synodicMonth;
    double phase = (cycles - cycles.floor()) + 0.5;
    return phase - phase.floor();
  }

  /// Calculates moon illumination percentage (0% to 100%)
  int _getIllumination(double phase) {
    double angle = phase * 2 * math.pi;
    double illumin = (1 - math.cos(angle)) / 2.0;
    return (illumin * 100).round();
  }

  /// Map phase decimal to standard astronomical name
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

  // ---------------- DATE FORMATTING HELPERS ----------------
  String _getDayName(String rawDate) {
    try {
      DateTime dt = DateTime.parse(rawDate);
      return DateFormat('E').format(dt);
    } catch (_) {
      return '';
    }
  }

  String _getDayNum(String rawDate) {
    try {
      DateTime dt = DateTime.parse(rawDate);
      return DateFormat('d').format(dt);
    } catch (_) {
      return '';
    }
  }

  String _formatFullDateTime(String rawDate) {
    try {
      DateTime dt = DateTime.parse(rawDate);
      return DateFormat('MMM dd, yyyy - hh:mm a').format(dt);
    } catch (_) {
      return DateFormat('MMM dd, yyyy - hh:mm a').format(DateTime.now());
    }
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

  // Safe Property Fetcher
  dynamic _getProp(dynamic Function() getter, dynamic defaultValue) {
    try {
      final val = getter();
      if (val != null) return val;
    } catch (_) {}
    return defaultValue;
  }

  @override
  Widget build(BuildContext context) {
    final int count = daily.time.length;

    // Today / Primary Selection Date
    final String rawDate = count > 0 ? daily.time[0] : DateTime.now().toIso8601String();
    final DateTime currentDate = DateTime.tryParse(rawDate) ?? DateTime.now();

    // Calculate dynamic moon parameters for primary view
    final double mainPhase = _getMoonPhase(currentDate);
    final String phaseName = _getMoonPhaseName(mainPhase);
    final int illumination = _getIllumination(mainPhase);
    final int daysToNewMoon = _daysToNextPhase(currentDate, 0.0);
    final int daysToFullMoon = _daysToNextPhase(currentDate, 0.5);

    // Dynamic Moonrise & Moonset from daily model (Fallback defaults if API model lacks property)
    final rawMoonrise = _getProp(() => (daily as dynamic).moonrise[0], null);
    final rawMoonset = _getProp(() => (daily as dynamic).moonset[0], null);

    final String moonriseStr = _formatTimeString(rawMoonrise, "06:37 PM");
    final String moonsetStr = _formatTimeString(rawMoonset, "05:31 AM");

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF222532),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          // Top-Right Curved Badge Call
          Positioned(
            top: 0,
            right: 0,
            child: TopRightNotchedBadge(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MoonPhaseCalendarScreen(daily: daily),
                  ),
                );              },
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Detail",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: 2),
                  Icon(
                    Icons.keyboard_double_arrow_right_rounded,
                    color: Colors.white70,
                    size: 14,
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Title
                const Text(
                  "Moon phase",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Dynamic Moon Title & Dynamic Date-Time
                Text(
                  phaseName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatFullDateTime(rawDate),
                  style: const TextStyle(color: Colors.white54, fontSize: 13),
                ),
                const SizedBox(height: 16),

                // Info Grid & Dynamic Canvas Moon
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _MoonInfoRow(
                              label: "Illumination:",
                              value: "$illumination%"),
                          const SizedBox(height: 6),
                          _MoonInfoRow(
                              label: "Moon rise:", value: moonriseStr),
                          const SizedBox(height: 6),
                          _MoonInfoRow(
                              label: "Moon set:", value: moonsetStr),
                          const SizedBox(height: 6),
                          _MoonInfoRow(
                              label: "Next new moon:",
                              value: "$daysToNewMoon days"),
                          const SizedBox(height: 6),
                          _MoonInfoRow(
                              label: "Next full moon:",
                              value: "$daysToFullMoon days"),
                        ],
                      ),
                    ),

                    // Realistic Custom Painted Dynamic Moon
                    CustomPaint(
                      size: const Size(100, 100),
                      painter: RealisticMoonPainter(phaseRatio: mainPhase),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                const Divider(color: Colors.white12, thickness: 1),
                const SizedBox(height: 12),

                // Dynamic Horizontal List for Upcoming Days
                SizedBox(
                  height: 110,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: count,
                    itemBuilder: (context, index) {
                      final itemDateStr = daily.time[index];
                      final DateTime itemDate =
                          DateTime.tryParse(itemDateStr) ?? DateTime.now();

                      final double itemPhase = _getMoonPhase(itemDate);
                      final String itemPhaseName = _getMoonPhaseName(itemPhase);

                      return Container(
                        width: 68,
                        margin: const EdgeInsets.only(right: 8),
                        child: Column(
                          children: [
                            Text(
                              _getDayName(itemDateStr),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _getDayNum(itemDateStr),
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 12),
                            ),
                            const SizedBox(height: 8),

                            // Dynamic Miniature Moon Widget
                            CustomPaint(
                              size: const Size(28, 28),
                              painter: RealisticMoonPainter(phaseRatio: itemPhase),
                            ),

                            const SizedBox(height: 6),
                            Text(
                              itemPhaseName,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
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
          ),
        ],
      ),
    );
  }
}

class RealisticMoonPainter extends CustomPainter {
  final double phaseRatio;

  RealisticMoonPainter({this.phaseRatio = 0.5});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // 1. Atmosphere Glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.35),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.7, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.25));

    canvas.drawCircle(center, radius * 1.25, glowPaint);

    // 2. Base Moon Texture
    final moonBasePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        colors: const [
          Color(0xFFFFFFFF),
          Color(0xFFE2E4EA),
          Color(0xFFB0B5C3),
          Color(0xFF717788),
        ],
        stops: const [0.0, 0.4, 0.8, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, moonBasePaint);

    // 3. Surface Craters
    final craterPaint = Paint()
      ..color = const Color(0xFF535866).withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(center.dx - radius * 0.25, center.dy - radius * 0.2), radius * 0.18, craterPaint);
    canvas.drawCircle(Offset(center.dx + radius * 0.2, center.dy - radius * 0.3), radius * 0.14, craterPaint);
    canvas.drawCircle(Offset(center.dx + radius * 0.1, center.dy + radius * 0.25), radius * 0.22, craterPaint);
    canvas.drawCircle(Offset(center.dx - radius * 0.35, center.dy + radius * 0.15), radius * 0.12, craterPaint);
    canvas.drawCircle(Offset(center.dx - radius * 0.05, center.dy - radius * 0.05), radius * 0.28, craterPaint);

    // 4. Dynamic Shadow Painting for Phases
    // phaseRatio: 0.0 = New Moon (Full Shadow), 0.5 = Full Moon (No Shadow)
    double illumination = (1 - math.cos(phaseRatio * 2 * math.pi)) / 2.0;

    if (illumination < 0.98) {
      final shadowPaint = Paint()
        ..color = const Color(0xFF161822).withValues(alpha: 0.88)
        ..style = PaintingStyle.fill;

      Path shadowPath = Path();
      shadowPath.addOval(Rect.fromCircle(center: center, radius: radius));

      Path shadowCut = Path();

      // Waxing vs Waning Shadow Orientation
      if (phaseRatio < 0.5) {
        // Waxing: Shadow recedes from Right to Left
        double offset = (1.0 - (phaseRatio * 2)) * (radius * 2);
        shadowCut.addOval(Rect.fromLTWH(
          center.dx - radius + offset,
          center.dy - radius,
          radius * 2,
          radius * 2,
        ));
      } else {
        // Waning: Shadow grows from Left to Right
        double offset = ((phaseRatio - 0.5) * 2) * (radius * 2);
        shadowCut.addOval(Rect.fromLTWH(
          center.dx - radius - offset,
          center.dy - radius,
          radius * 2,
          radius * 2,
        ));
      }

      Path finalShadow = Path.combine(PathOperation.difference, shadowPath, shadowCut);
      canvas.drawPath(finalShadow, shadowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant RealisticMoonPainter oldDelegate) {
    return oldDelegate.phaseRatio != phaseRatio;
  }
}

class _MoonInfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _MoonInfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white60, fontSize: 13),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}