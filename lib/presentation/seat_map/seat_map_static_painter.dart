import 'dart:typed_data';
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';

import '../../app/theme/stage_colors.dart';
import '../../data/venue_status_store.dart';
import '../../domain/seat_status.dart';
import '../../domain/tier.dart';
import 'canvas_transform.dart';
import 'seat_map_buffers.dart';
import 'seat_map_scene.dart';

/// Static venue layer: draws stage, section frames, and all 2,880 seats
/// batched via [Canvas.drawRawPoints]. Repaints on [store.statusRevision] or
/// [scene] value change only.
final class SeatMapStaticPainter extends CustomPainter {
  SeatMapStaticPainter({required this.scene, required this.store})
    : _buf = SeatMapBuffers(scene.geometry.count),
      _sectionText = SeatMapBuffers.buildSectionTextPainters(scene),
      _stageText = SeatMapBuffers.buildStageTextPainter(scene),
      super(repaint: store.statusRevision);

  final SeatMapStaticScene scene;
  final VenueStatusStore store;
  final SeatMapBuffers _buf;
  final List<({TextPainter tp, Rect logicalRect})> _sectionText;
  final TextPainter _stageText;

  final Paint _fill = Paint()..style = PaintingStyle.fill;
  final Paint _stroke = Paint()..style = PaintingStyle.stroke;
  final Paint _seatPaint = Paint()..style = PaintingStyle.stroke;
  final Paint _crossPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    final g = scene.geometry;
    final t = scene.transform;
    final c = scene.colors;
    _paintChrome(canvas, t, c);

    _buf.tierCounts.fillRange(0, 4, 0);
    var soldN = 0, blockedN = 0, dimN = 0, accN = 0;
    final filterTier = scene.highlightedTier;
    final accOnly = scene.accessibleOnly;

    for (var i = 0; i < g.count; i++) {
      final px = t.origin.dx + (g.logicalX[i] - t.logicalOrigin.dx) * t.scale;
      final py = t.origin.dy + (g.logicalY[i] - t.logicalOrigin.dy) * t.scale;
      final code = store.statusCodeOf(i);
      if (code == SeatStatus.sold.code) {
        _buf.soldPoints[soldN++] = px;
        _buf.soldPoints[soldN++] = py;
      } else if (code == SeatStatus.blocked.code) {
        _buf.blockedPoints[blockedN++] = px;
        _buf.blockedPoints[blockedN++] = py;
      } else {
        final rank = g.tierCodes[i];
        final isAcc = g.accessible[i] == 1;
        if ((filterTier != null && rank != filterTier.rank) ||
            (accOnly && !isAcc)) {
          _buf.dimPoints[dimN++] = px;
          _buf.dimPoints[dimN++] = py;
        } else {
          final off = _buf.tierCounts[rank];
          _buf.tierPoints[rank][off] = px;
          _buf.tierPoints[rank][off + 1] = py;
          _buf.tierCounts[rank] = off + 2;
          if (isAcc) {
            _buf.accessPoints[accN++] = px;
            _buf.accessPoints[accN++] = py;
          }
        }
      }
    }

    final sz = (t.scale * 6.4).clamp(2.8, 12.0);
    final cap = scene.lodBucket >= 1 ? StrokeCap.round : StrokeCap.square;
    _drawBatch(canvas, _buf.soldPoints, soldN, sz * 0.85, cap, c.seatSold);
    _drawBatch(canvas, _buf.dimPoints, dimN, sz * 0.85, cap, c.seatSold);
    _drawBatch(
      canvas,
      _buf.blockedPoints,
      blockedN,
      sz,
      StrokeCap.square,
      c.seatBlocked,
    );

    if (blockedN > 0) {
      _crossPaint
        ..color = c.seatBlockedMark
        ..strokeWidth = (t.scale * 1.1).clamp(0.8, 2.0);
      final arm = sz * 0.34;
      for (var j = 0; j < blockedN; j += 2) {
        final bx = _buf.blockedPoints[j], by = _buf.blockedPoints[j + 1];
        canvas.drawLine(Offset(bx - arm, by - arm), Offset(bx + arm, by + arm), _crossPaint);
        canvas.drawLine(Offset(bx + arm, by - arm), Offset(bx - arm, by + arm), _crossPaint);
      }
    }

    for (final tier in Tier.values) {
      _drawBatch(
        canvas,
        _buf.tierPoints[tier.rank],
        _buf.tierCounts[tier.rank],
        sz,
        cap,
        SeatMapBuffers.colorForTier(c, tier),
      );
    }

    if (accN > 0) {
      _stroke
        ..color = c.info
        ..strokeWidth = 1.25;
      final r = sz * 0.62;
      for (var j = 0; j < accN; j += 2) {
        canvas.drawCircle(
          Offset(_buf.accessPoints[j], _buf.accessPoints[j + 1]),
          r,
          _stroke,
        );
      }
    }
  }

  void _drawBatch(
    Canvas canvas,
    Float32List buf,
    int count,
    double width,
    StrokeCap cap,
    Color color,
  ) {
    if (count == 0) return;
    _seatPaint
      ..strokeWidth = width
      ..strokeCap = cap
      ..color = color;
    canvas.drawRawPoints(PointMode.points, Float32List.sublistView(buf, 0, count), _seatPaint);
  }

  void _paintChrome(Canvas canvas, CanvasTransform t, StageColors c) {
    final s = scene.geometry.venue.stage;
    final stageRect = Rect.fromPoints(
      t.toCanvas(Offset(s.x, s.y)),
      t.toCanvas(Offset(s.x + s.width, s.y + s.height)),
    );
    final sr = RRect.fromRectAndRadius(
      stageRect,
      Radius.circular((t.scale * 10).clamp(4.0, 14.0)),
    );
    _fill.color = c.surfaceRaised;
    _stroke
      ..color = c.accent
      ..strokeWidth = 1.5;
    canvas.drawRRect(sr, _fill);
    canvas.drawRRect(sr, _stroke);
    _stageText.paint(
      canvas,
      Offset(
        stageRect.center.dx - _stageText.width / 2,
        stageRect.center.dy - _stageText.height / 2,
      ),
    );
    _fill.color = c.surfaceBase;
    _stroke
      ..color = c.lineDecorative
      ..strokeWidth = 1.0;
    final rad = Radius.circular((t.scale * 6).clamp(3.0, 10.0));
    for (final e in _sectionText) {
      final r = Rect.fromPoints(
        t.toCanvas(e.logicalRect.topLeft),
        t.toCanvas(e.logicalRect.bottomRight),
      );
      final rr = RRect.fromRectAndRadius(r, rad);
      canvas.drawRRect(rr, _fill);
      canvas.drawRRect(rr, _stroke);
      if (scene.lodBucket < 2) {
        final gapOffset = (t.scale * 5.0).clamp(2.5, 8.0);
        e.tp.paint(
          canvas,
          Offset(r.center.dx - e.tp.width / 2, r.top - e.tp.height - gapOffset),
        );
      }
    }
  }

  @override
  bool shouldRepaint(SeatMapStaticPainter oldDelegate) =>
      oldDelegate.scene != scene || !identical(oldDelegate.store, store);
}
