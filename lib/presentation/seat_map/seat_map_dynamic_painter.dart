import 'package:flutter/material.dart';

import 'seat_map_scene.dart';

/// Dynamic overlay layer isolated behind its own [RepaintBoundary]:
/// draws selected seats (scale pop + ring + glow), ghost previews, just-sold
/// flashes, and lost-seat conflict pulse rings without repainting the 2,880
/// static seats underneath.
final class SeatMapDynamicPainter extends CustomPainter {
  SeatMapDynamicPainter({
    required this.scene,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final SeatMapDynamicScene scene;

  final Paint _glowPaint = Paint()..style = PaintingStyle.fill;
  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _ringPaint = Paint()..style = PaintingStyle.stroke;
  final Paint _checkPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    final g = scene.geometry;
    final t = scene.transform;
    final c = scene.colors;
    final scale = t.scale;
    final baseRadius = (scale * 3.1).clamp(2.2, 6.2);
    final pop = scene.reduceMotion ? 1.0 : scene.popPhase.value;
    final pulse = scene.reduceMotion ? 0.5 : scene.pulsePhase.value;

    // 1. Just-sold live flash fade.
    if (scene.justSoldIndices.isNotEmpty) {
      for (final entry in scene.justSoldIndices.entries) {
        final i = entry.key;
        final cx = t.origin.dx + (g.logicalX[i] - t.logicalOrigin.dx) * scale;
        final cy = t.origin.dy + (g.logicalY[i] - t.logicalOrigin.dy) * scale;
        final alpha = scene.reduceMotion ? 0.0 : (1.0 - entry.value).clamp(0.0, 1.0);
        if (alpha <= 0.01) continue;
        _ringPaint
          ..color = c.warning.withValues(alpha: alpha)
          ..strokeWidth = (scale * 1.1).clamp(1.0, 2.2);
        canvas.drawCircle(
          Offset(cx, cy),
          baseRadius * (1.1 + entry.value * 1.1),
          _ringPaint,
        );
      }
    }

    // 2. Ghost preview (Best seats together / Find similar) — sized strictly
    // inside seat pitch (dx = 10) so neighboring rings never overlap.
    if (scene.previewIndices.isNotEmpty) {
      final pr = (scale * 3.9).clamp(2.6, 8.2);
      _fillPaint.color = c.previewFill;
      _ringPaint
        ..color = c.inkPrimary
        ..strokeWidth = (scale * 0.85).clamp(0.9, 1.6);
      for (final i in scene.previewIndices) {
        final cx = t.origin.dx + (g.logicalX[i] - t.logicalOrigin.dx) * scale;
        final cy = t.origin.dy + (g.logicalY[i] - t.logicalOrigin.dy) * scale;
        final center = Offset(cx, cy);
        canvas.drawCircle(center, pr, _fillPaint);
        canvas.drawCircle(center, pr, _ringPaint);
      }
    }

    // 3. Lost-by-me conflict pulsing ring.
    if (scene.lostIndices.isNotEmpty) {
      final expand = 1.05 + pulse * 0.85;
      final ringAlpha = (1.0 - pulse * 0.65).clamp(0.25, 1.0);
      _ringPaint
        ..color = c.danger.withValues(alpha: ringAlpha)
        ..strokeWidth = (scale * 1.3).clamp(1.2, 2.4);
      for (final i in scene.lostIndices) {
        final cx = t.origin.dx + (g.logicalX[i] - t.logicalOrigin.dx) * scale;
        final cy = t.origin.dy + (g.logicalY[i] - t.logicalOrigin.dy) * scale;
        canvas.drawCircle(Offset(cx, cy), baseRadius * expand, _ringPaint);
      }
    }

    // 4. Selected seats: glow + magenta fill + thin chalk ring + check mark.
    // Resting diameter stays under dx=10 so adjacent selected seats keep clear spacing.
    if (scene.selectedIndices.isNotEmpty) {
      final popBoost = pop < 1.0 ? (1.0 - (pop - 0.5).abs() * 2) * 0.14 : 0.0;
      final r = (scale * 3.85 * (1.0 + popBoost)).clamp(2.5, 8.2);
      _glowPaint.color = c.accentGlow;
      _fillPaint.color = c.accent;
      _ringPaint
        ..color = c.inkPrimary
        ..strokeWidth = (scale * 0.85).clamp(0.9, 1.5);
      _checkPaint
        ..color = c.onAccent
        ..strokeWidth = (r * 0.24).clamp(0.9, 1.7);
      for (final i in scene.selectedIndices) {
        final cx = t.origin.dx + (g.logicalX[i] - t.logicalOrigin.dx) * scale;
        final cy = t.origin.dy + (g.logicalY[i] - t.logicalOrigin.dy) * scale;
        final center = Offset(cx, cy);
        canvas.drawCircle(center, r * 1.32, _glowPaint);
        canvas.drawCircle(center, r, _fillPaint);
        canvas.drawCircle(center, r, _ringPaint);
        if (r >= 2.8) {
          canvas.drawLine(
            Offset(cx - r * 0.38, cy + r * 0.03),
            Offset(cx - r * 0.10, cy + r * 0.32),
            _checkPaint,
          );
          canvas.drawLine(
            Offset(cx - r * 0.10, cy + r * 0.32),
            Offset(cx + r * 0.42, cy - r * 0.28),
            _checkPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(SeatMapDynamicPainter oldDelegate) =>
      oldDelegate.scene != scene;
}
