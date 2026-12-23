import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Zero-allocation feathered volumetric concert spotlight beams and soft rising
/// dust motes. Driven directly by a repaint [AnimationController].
final class StageSpotlightPainter extends CustomPainter {
  StageSpotlightPainter({
    required this.phase,
    required this.magenta,
    required this.iris,
    required this.amber,
    required this.moteColor,
  }) : super(repaint: phase);

  final ValueListenable<double> phase;
  final Color magenta;
  final Color iris;
  final Color amber;
  final Color moteColor;

  final Paint _beamPaint = Paint()..style = PaintingStyle.fill;
  final Paint _motePaint = Paint()..style = PaintingStyle.fill;
  final Path _beamPath = Path();

  static const _moteSeeds = <({double x, double y, double r, double speed})>[
    (x: 0.12, y: 0.20, r: 1.4, speed: 1.0),
    (x: 0.24, y: 0.55, r: 1.8, speed: 0.7),
    (x: 0.36, y: 0.32, r: 1.2, speed: 1.2),
    (x: 0.48, y: 0.68, r: 1.6, speed: 0.8),
    (x: 0.61, y: 0.26, r: 1.5, speed: 1.1),
    (x: 0.73, y: 0.48, r: 1.9, speed: 0.6),
    (x: 0.84, y: 0.18, r: 1.3, speed: 0.9),
    (x: 0.91, y: 0.62, r: 1.1, speed: 1.3),
    (x: 0.18, y: 0.78, r: 1.2, speed: 0.8),
    (x: 0.54, y: 0.12, r: 1.7, speed: 0.75),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = phase.value * math.pi * 2;
    final w = size.width;
    final h = size.height;

    _drawFeatheredBeam(
      canvas,
      originX: w * 0.14,
      targetX: w * (0.34 + math.sin(t) * 0.16),
      topWidth: w * 0.04,
      bottomWidth: w * 0.38,
      height: h * 0.78,
      color: magenta,
    );
    _drawFeatheredBeam(
      canvas,
      originX: w * 0.50,
      targetX: w * (0.50 + math.cos(t * 0.8) * 0.12),
      topWidth: w * 0.05,
      bottomWidth: w * 0.44,
      height: h * 0.74,
      color: iris,
    );
    _drawFeatheredBeam(
      canvas,
      originX: w * 0.86,
      targetX: w * (0.64 + math.sin(t + 1.8) * 0.15),
      topWidth: w * 0.04,
      bottomWidth: w * 0.36,
      height: h * 0.76,
      color: amber,
    );

    for (final m in _moteSeeds) {
      final mx = w * m.x + math.sin(t * m.speed + m.y * 6) * 8.0;
      final my = h * ((m.y - phase.value * 0.25 * m.speed) % 1.0);
      final alpha = 0.14 + 0.18 * (0.5 + 0.5 * math.sin(t * m.speed + m.x * 10));
      _motePaint.color = moteColor.withValues(alpha: alpha);
      canvas.drawCircle(Offset(mx, my), m.r, _motePaint);
    }
  }

  void _drawFeatheredBeam(
    Canvas canvas, {
    required double originX,
    required double targetX,
    required double topWidth,
    required double bottomWidth,
    required double height,
    required Color color,
  }) {
    _beamPath
      ..reset()
      ..moveTo(originX - topWidth / 2, 0)
      ..lineTo(originX + topWidth / 2, 0)
      ..lineTo(targetX + bottomWidth / 2, height)
      ..lineTo(targetX - bottomWidth / 2, height)
      ..close();
    final transparent = color.withValues(alpha: 0);
    _beamPaint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [color, color.withValues(alpha: color.a * 0.45), transparent],
      stops: const [0.0, 0.48, 1.0],
    ).createShader(Rect.fromLTWH(0, 0, math.max(originX, targetX) + bottomWidth, height));
    canvas.drawPath(_beamPath, _beamPaint);
  }

  @override
  bool shouldRepaint(StageSpotlightPainter oldDelegate) =>
      oldDelegate.magenta != magenta ||
      oldDelegate.iris != iris ||
      oldDelegate.amber != amber ||
      oldDelegate.moteColor != moteColor;
}
