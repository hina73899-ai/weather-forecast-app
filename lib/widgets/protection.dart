// =========================================================
// FILE: protection.dart
// =========================================================
import 'package:material_ui/material_ui.dart';
import '../services/uv_api_services.dart';
import 'top_right_notched_badge.dart';
import 'uv_detail_screen.dart'; // Import detail screen

class HourlyUV {
  final DateTime time;
  final double uv;

  const HourlyUV({required this.time, required this.uv});
}

class Protection extends StatefulWidget {
  final double latitude;
  final double longitude;
  final bool isDetailScreen;

  const Protection({
    super.key,
    required this.latitude,
    required this.longitude,
    this.isDetailScreen = false,
  });

  @override
  State<Protection> createState() => _ProtectionState();
}

class _ProtectionState extends State<Protection> {
  int? selectedPoint;
  List<HourlyUV>? data;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await UvApiService.fetchHourlyUV(
        latitude: widget.latitude,
        longitude: widget.longitude,
      );
      setState(() {
        data = result;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Could not load UV data. Pull to retry.';
        isLoading = false;
      });
    }
  }

  int get displayIndex => selectedPoint ?? 0;

  void selectPoint(int index) => setState(() => selectedPoint = index);

  String _getUVLevel(double uv) {
    if (uv < 3) return 'Low';
    if (uv < 6) return 'Moderate';
    if (uv < 8) return 'High';
    if (uv < 11) return 'Very high';
    return 'Extreme';
  }

  Color _getUVColor(double uv) {
    if (uv < 3) return const Color(0xFF3DBE5B);
    if (uv < 6) return const Color(0xFFF2B705);
    if (uv < 8) return const Color(0xFFFF681F);
    if (uv < 11) return const Color(0xFFE53935);
    return const Color(0xFF9C27B0);
  }

  List<String> _getUVBulletPoints(double uv) {
    final level = _getUVLevel(uv);
    switch (level) {
      case 'Low':
        return [
          'Wear sunglasses on bright days & In winter, reflection off snow can double UV exposure.',
        ];
      case 'Moderate':
        return [
          'Stay in shade during midday hours & Wear protective clothing and sunglasses outdoors.',
        ];
      case 'High':
      case 'Very high':
      default:
        return [
          'Protection against sunburn is needed. & Reduce time in the sun between 11 a.m. and 4 p.m & Cover up, wear a hat and sunglasses, and use sunscreen.'
        ];
    }
  }

  void _navigateToDetail() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => UvDetailScreen(
          latitude: widget.latitude,
          longitude: widget.longitude,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: widget.isDetailScreen
          ? const EdgeInsets.all(0)
          : const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: BoxDecoration(
        color: widget.isDetailScreen ? Colors.transparent : const Color(0xFF2B2D3B),
        borderRadius: BorderRadius.circular(18),
      ),
      child: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return const SizedBox(
        height: 260,
        child: Center(child: CircularProgressIndicator(color: Colors.orange, strokeWidth: 2.5)),
      );
    }

    if (errorMessage != null || data == null || data!.isEmpty) {
      return SizedBox(
        height: 260,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, color: Colors.white38, size: 32),
              const SizedBox(height: 8),
              Text(errorMessage ?? 'No UV data available.', style: const TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: _loadData,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(color: const Color(0xFF3A3C4B), borderRadius: BorderRadius.circular(8)),
                  child: const Text('Retry', style: TextStyle(color: Colors.white, fontSize: 12)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final list = data!;
    final safeIndex = displayIndex.clamp(0, list.length - 1);
    final currentValue = list[safeIndex].uv;
    final currentColor = _getUVColor(currentValue);
    final currentLevel = _getUVLevel(currentValue);
    final bulletPoints = _getUVBulletPoints(currentValue);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topRight,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12.0),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3A3C4B),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text('☀', style: TextStyle(color: Colors.white, fontSize: 23)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: currentColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      currentValue.toStringAsFixed(1),
                      style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    currentLevel,
                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),

            // Detail Badge only shown in widget view (Not on detail screen)
            if (!widget.isDetailScreen)
              Positioned(
                top: 0,
                right: -12,
                child: TopRightNotchedBadge(
                  onTap: _navigateToDetail,
                  backgroundColor: const Color(0xFF3A3C4B),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Detail', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      SizedBox(width: 3),
                      Icon(Icons.chevron_right, color: Colors.white70, size: 16),
                    ],
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(height: 14),

        // Chart View
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 198,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) {
                    final width = constraints.maxWidth;
                    final x = details.localPosition.dx;
                    const chartLeft = 20.0;
                    final chartRight = width - 20;
                    final chartWidth = chartRight - chartLeft;

                    double relativeX = (x - chartLeft) / chartWidth;
                    relativeX = relativeX.clamp(0.0, 1.0);

                    final index = (relativeX * (list.length - 1)).round();
                    selectPoint(index);
                  },
                  child: CustomPaint(painter: UVChartPainter(data: list)),
                );
              },
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Multiple Bullet Points like the detail screen UI
        ...bulletPoints.map(
              (point) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('• ', style: TextStyle(color: Colors.white, fontSize: 16)),
                Expanded(
                  child: Text(
                    point,
                    style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ),

        if (!widget.isDetailScreen) ...[
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _navigateToDetail,
            child: const Align(
              alignment: Alignment.centerRight,
              child: Text(
                'More protection guides',
                style: TextStyle(color: Colors.white70, fontSize: 12, decoration: TextDecoration.underline),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// =========================================================
// UV CHART PAINTER
// =========================================================
class UVChartPainter extends CustomPainter {
  final List<HourlyUV> data;

  UVChartPainter({required this.data});

  String _formatLabel(DateTime t) {
    final period = t.hour >= 12 ? 'PM' : 'AM';
    int hour12 = t.hour % 12;
    if (hour12 == 0) hour12 = 12;
    return '${hour12.toString().padLeft(2, '0')} $period';
  }

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    const left = 20.0;
    final right = width - 20.0;
    const top = 10.0;
    final bottom = height - 28.0;
    final chartWidth = right - left;
    final chartHeight = bottom - top;
    const maxUV = 10.0;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, width, height),
      Paint()..color = const Color(0xFF171820),
    );

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha:0.12)
      ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final y = top + (chartHeight / 4) * i;
      canvas.drawLine(Offset(left, y), Offset(right, y), gridPaint);
    }

    final n = data.length;
    if (n < 2) return;

    final xs = List<double>.generate(n, (i) => left + (chartWidth / (n - 1)) * i);
    final ys = List<double>.generate(n, (i) => bottom - (data[i].uv / maxUV) * chartHeight);

    final delta = List<double>.generate(n - 1, (i) => (ys[i + 1] - ys[i]) / (xs[i + 1] - xs[i]));
    final m = List<double>.filled(n, 0);
    m[0] = delta[0];
    m[n - 1] = delta[n - 2];
    for (int i = 1; i < n - 1; i++) {
      if (delta[i - 1] == 0 || delta[i] == 0 || (delta[i - 1] > 0) != (delta[i] > 0)) {
        m[i] = 0;
      } else {
        m[i] = (delta[i - 1] + delta[i]) / 2;
      }
    }

    final path = Path()..moveTo(xs[0], ys[0]);
    for (int i = 0; i < n - 1; i++) {
      final dx = xs[i + 1] - xs[i];
      final cp1x = xs[i] + dx / 3;
      final cp1y = ys[i] + m[i] * dx / 3;
      final cp2x = xs[i + 1] - dx / 3;
      final cp2y = ys[i + 1] - m[i + 1] * dx / 3;
      path.cubicTo(cp1x, cp1y, cp2x, cp2y, xs[i + 1], ys[i + 1]);
    }

    final fillPath = Path.from(path)
      ..lineTo(right, bottom)
      ..lineTo(left, bottom)
      ..close();

    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Colors.orange.withValues(alpha: 0.85),
        Colors.yellow.withValues(alpha: 0.50),
        Colors.green.withValues(alpha: 0.20),
      ],
    );

    canvas.drawPath(
      fillPath,
      Paint()..shader = gradient.createShader(Rect.fromLTWH(left, top, chartWidth, chartHeight)),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.orange
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    final labelIndices = [0, (n - 1) ~/ 4, (n - 1) ~/ 2, (3 * (n - 1)) ~/ 4, n - 1];

    for (final i in labelIndices) {
      final label = _formatLabel(data[i].time);
      final textPainter = TextPainter(
        text: TextSpan(text: label, style: const TextStyle(color: Colors.white70, fontSize: 9.5)),
        textDirection: TextDirection.ltr,
      )..layout();

      double drawX = xs[i] - textPainter.width / 2;
      if (drawX < 2) drawX = 2;
      if (drawX + textPainter.width > width - 2) drawX = width - textPainter.width - 2;

      textPainter.paint(canvas, Offset(drawX, bottom + 4));
    }
  }

  @override
  bool shouldRepaint(covariant UVChartPainter oldDelegate) => oldDelegate.data != data;
}