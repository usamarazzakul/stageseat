import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../core/constants.dart';
import '../../domain/venue.dart';

/// O(1) spatial hash grid bucketing seats into 20x20 abstract unit cells.
/// Avoids linear scans over all 2,880 seats on every tap.
final class SeatHitTester {
  SeatHitTester(
    this.venue, {
    this.cellSize = AppConstants.spatialGridCellSize,
  }) : _minX = venue.bounds.minX,
       _minY = venue.bounds.minY,
       _cols =
           ((venue.bounds.maxX - venue.bounds.minX) / cellSize).ceil() + 2,
       _rows =
           ((venue.bounds.maxY - venue.bounds.minY) / cellSize).ceil() + 2 {
    for (final seat in venue.seats) {
      final key = _cellKey(_col(seat.x), _row(seat.y));
      _buckets.putIfAbsent(key, () => <int>[]).add(seat.index);
    }
  }

  final Venue venue;
  final double cellSize;
  final double _minX;
  final double _minY;
  final int _cols;
  final int _rows;
  final Map<int, List<int>> _buckets = <int, List<int>>{};

  /// Returns the nearest seat index within [maxRadius] logical units, or null.
  int? hitTestLogical(
    Offset logicalPoint, {
    double maxRadius = AppConstants.seatHitRadiusUnits,
  }) {
    final c = _col(logicalPoint.dx);
    final r = _row(logicalPoint.dy);
    final maxDistSq = maxRadius * maxRadius;
    int? bestIdx;
    var bestDistSq = maxDistSq;

    for (var dr = -1; dr <= 1; dr++) {
      final nr = r + dr;
      if (nr < 0 || nr >= _rows) continue;
      for (var dc = -1; dc <= 1; dc++) {
        final nc = c + dc;
        if (nc < 0 || nc >= _cols) continue;
        final bucket = _buckets[_cellKey(nc, nr)];
        if (bucket == null) continue;
        for (final idx in bucket) {
          final seat = venue.seats[idx];
          final dx = seat.x - logicalPoint.dx;
          final dy = seat.y - logicalPoint.dy;
          final distSq = dx * dx + dy * dy;
          if (distSq <= bestDistSq) {
            bestDistSq = distSq;
            bestIdx = idx;
          }
        }
      }
    }
    return bestIdx;
  }

  int _col(double x) =>
      ((x - _minX) / cellSize).floor().clamp(0, math.max(0, _cols - 1));

  int _row(double y) =>
      ((y - _minY) / cellSize).floor().clamp(0, math.max(0, _rows - 1));

  int _cellKey(int col, int row) => row * _cols + col;
}
