import 'dart:math' as math;
import 'package:flutter/material.dart';

// =====================================================================
// DAY 48: CUSTOM PAINTER & LOW-LEVEL GRAPHICS RENDERING
// ---------------------------------------------------------------------
// When pre-built Flutter widgets (Containers, Cards, Icons) aren't enough
// for rich interactive charting, custom data analytics, or game HUDs,
// Flutter gives you direct access to the Skia / Impeller 2D canvas:
//
// 1. CustomPainter: Overrides `paint(Canvas canvas, Size size)` and
//    `shouldRepaint(covariant CustomPainter oldDelegate)`.
// 2. Canvas APIs: drawLine, drawCircle, drawArc, drawPath, drawRRect.
// 3. Paint objects: Color, strokeWidth, paintingStyle (fill vs stroke),
//    blendMode, and shader gradients.
// 4. Performance: Only repainting when data values actually change
//    (returning false in shouldRepaint prevents useless GPU redraws).
// =====================================================================

class Day48LessonView extends StatefulWidget {
  const Day48LessonView({super.key});

  @override
  State<Day48LessonView> createState() => _Day48LessonViewState();
}

class _Day48LessonViewState extends State<Day48LessonView> with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  final List<double> _chartData = [35.0, 65.0, 45.0, 85.0, 55.0, 95.0, 75.0];
  int _selectedPoint = 3;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _randomizeData() {
    setState(() {
      for (var i = 0; i < _chartData.length; i++) {
        _chartData[i] = 20.0 + (math.Random().nextDouble() * 75.0);
      }
    });
    _animController.reset();
    _animController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.brush, color: Color(0xFFFF7675)),
            SizedBox(width: 12),
            Text('Day 48: CustomPainter & Canvas'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Section 1: Concept summary card
          Card(
            color: const Color(0xFF2D3436),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_graph, color: Color(0xFFFF7675)),
                      SizedBox(width: 8),
                      Text(
                        'Direct 2D Canvas Drawing',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'CustomPainter bypasses the standard widget tree to draw directly '
                    'via Skia/Impeller shaders. Ideal for financial stock charts, audio waves, '
                    'and custom circular dials.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 2: Interactive Animated Chart Canvas
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Interactive Wave Line Chart',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh, color: Color(0xFFFF7675)),
                        onPressed: _randomizeData,
                        tooltip: 'Randomize Chart Data',
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Selected metric: ${_chartData[_selectedPoint].toStringAsFixed(1)} units',
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 20),

                  // The Canvas Area
                  AnimatedBuilder(
                    animation: _animController,
                    builder: (context, child) {
                      return SizedBox(
                        height: 200,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: StockChartPainter(
                            data: _chartData,
                            progress: _animController.value,
                            selectedIndex: _selectedPoint,
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // Data point selector chips
                  Wrap(
                    spacing: 8,
                    children: List.generate(_chartData.length, (index) {
                      return ChoiceChip(
                        label: Text('P${index + 1}'),
                        selected: _selectedPoint == index,
                        selectedColor: const Color(0xFFFF7675).withOpacity(0.3),
                        onSelected: (val) {
                          if (val) setState(() => _selectedPoint = index);
                        },
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 3: Circular Dial Canvas
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Circular Gauge Painter',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: SizedBox(
                      width: 140,
                      height: 140,
                      child: CustomPaint(
                        painter: GaugePainter(percentage: 0.78),
                        child: const Center(
                          child: Text(
                            '78%',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                        ),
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

// 1. Line & Gradient Area Chart Painter
class StockChartPainter extends CustomPainter {
  final List<double> data;
  final double progress;
  final int selectedIndex;

  StockChartPainter({
    required this.data,
    required this.progress,
    required this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final width = size.width;
    final height = size.height;
    final spacing = width / (data.length - 1);

    // Compute coordinate points
    final points = <Offset>[];
    for (int i = 0; i < data.length; i++) {
      final x = i * spacing;
      final normalizedY = height - (data[i] / 100.0 * height * progress);
      points.add(Offset(x, normalizedY));
    }

    // A. Draw Gradient Area Fill below curve
    final path = Path();
    path.moveTo(points.first.x, height);
    path.lineTo(points.first.x, points.first.y);

    for (int i = 1; i < points.length; i++) {
      // Smooth cubic bezier curves between points
      final prev = points[i - 1];
      final current = points[i];
      final midX = (prev.x + current.x) / 2;
      path.cubicTo(midX, prev.y, midX, current.y, current.x, current.y);
    }

    path.lineTo(points.last.x, height);
    path.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFFF7675).withOpacity(0.4),
          const Color(0xFFFF7675).withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, width, height));

    canvas.drawPath(path, fillPaint);

    // B. Draw Main Line Stroke
    final strokePath = Path();
    strokePath.moveTo(points.first.x, points.first.y);
    for (int i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final current = points[i];
      final midX = (prev.x + current.x) / 2;
      strokePath.cubicTo(midX, prev.y, midX, current.y, current.x, current.y);
    }

    final linePaint = Paint()
      ..color = const Color(0xFFFF7675)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(strokePath, linePaint);

    // C. Highlight Selected Data Point Indicator
    if (selectedIndex < points.length) {
      final selectedOffset = points[selectedIndex];

      // Draw dashed vertical guide line
      final guidePaint = Paint()
        ..color = Colors.grey.withOpacity(0.5)
        ..strokeWidth = 1.5;
      canvas.drawLine(Offset(selectedOffset.x, 0), Offset(selectedOffset.x, height), guidePaint);

      // Glowing outer ring
      final glowPaint = Paint()..color = const Color(0xFFFF7675).withOpacity(0.3);
      canvas.drawCircle(selectedOffset, 12, glowPaint);

      // Solid inner dot
      final dotPaint = Paint()..color = const Color(0xFFFF7675);
      canvas.drawCircle(selectedOffset, 6, dotPaint);

      final whiteCenter = Paint()..color = Colors.white;
      canvas.drawCircle(selectedOffset, 2.5, whiteCenter);
    }
  }

  @override
  bool shouldRepaint(covariant StockChartPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.data != data;
  }
}

// 2. Circular Dial Painter
class GaugePainter extends CustomPainter {
  final double percentage;

  GaugePainter({required this.percentage});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    // Background track
    final trackPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, trackPaint);

    // Active progress arc
    final progressPaint = Paint()
      ..color = const Color(0xFFFF7675)
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * percentage;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant GaugePainter oldDelegate) {
    return oldDelegate.percentage != percentage;
  }
}
extension OffsetExtension on Offset {
  double get x => dx;
  double get y => dy;
}
