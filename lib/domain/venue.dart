import 'dart:math' as math;

import 'seat.dart';
import 'tier.dart';

/// Immutable venue snapshot built once from JSON on a background isolate.
final class Venue {
  Venue({
    required this.meta,
    required this.stage,
    required Map<Tier, int> priceByTier,
    required List<Seat> seats,
    required this.skippedRowCount,
  }) : priceByTier = Map.unmodifiable(priceByTier),
       seats = List.unmodifiable(seats),
       seatIndexById = Map.unmodifiable({
         for (final s in seats) s.id: s.index,
       }),
       rowsByKey = _buildRows(seats),
       sections = _buildSections(seats),
       bounds = _computeBounds(stage, seats);

  final VenueMeta meta;
  final StageRect stage;
  final Map<Tier, int> priceByTier;
  final List<Seat> seats;
  final Map<String, int> seatIndexById;
  final Map<String, List<int>> rowsByKey;
  final List<SectionBounds> sections;
  final ({double minX, double minY, double maxX, double maxY}) bounds;
  final int skippedRowCount;

  int priceFor(Tier tier) => priceByTier[tier] ?? 0;

  int get minPriceBdt =>
      priceByTier.values.isEmpty ? 0 : priceByTier.values.reduce(math.min);

  int get maxPriceBdt =>
      priceByTier.values.isEmpty ? 0 : priceByTier.values.reduce(math.max);

  Seat? seatById(String id) {
    final idx = seatIndexById[id];
    if (idx == null || idx < 0 || idx >= seats.length) return null;
    return seats[idx];
  }

  double get canvasMinX => bounds.minX - 28;
  double get canvasMinY => bounds.minY - 12;
  double get canvasWidth => (bounds.maxX - bounds.minX) + 56;
  double get canvasHeight => (bounds.maxY - bounds.minY) + 40;

  static Map<String, List<int>> _buildRows(List<Seat> seats) {
    final map = <String, List<Seat>>{};
    for (final s in seats) {
      map.putIfAbsent(s.rowKey, () => <Seat>[]).add(s);
    }
    final result = <String, List<int>>{};
    for (final entry in map.entries) {
      entry.value.sort((a, b) => a.number.compareTo(b.number));
      result[entry.key] = List.unmodifiable([
        for (final s in entry.value) s.index,
      ]);
    }
    return Map.unmodifiable(result);
  }

  static List<SectionBounds> _buildSections(List<Seat> seats) {
    final minX = <String, double>{};
    final minY = <String, double>{};
    final maxX = <String, double>{};
    final maxY = <String, double>{};
    for (final s in seats) {
      final k = s.section;
      minX[k] = math.min(minX[k] ?? s.x, s.x);
      minY[k] = math.min(minY[k] ?? s.y, s.y);
      maxX[k] = math.max(maxX[k] ?? s.x, s.x);
      maxY[k] = math.max(maxY[k] ?? s.y, s.y);
    }
    return List.unmodifiable([
      for (final k in minX.keys)
        SectionBounds(
          section: k,
          minX: minX[k]!,
          minY: minY[k]!,
          maxX: maxX[k]!,
          maxY: maxY[k]!,
        ),
    ]);
  }

  static ({double minX, double minY, double maxX, double maxY}) _computeBounds(
    StageRect stage,
    List<Seat> seats,
  ) {
    var minX = stage.x;
    var minY = stage.y;
    var maxX = stage.x + stage.width;
    var maxY = stage.y + stage.height;
    for (final s in seats) {
      if (s.x < minX) minX = s.x;
      if (s.y < minY) minY = s.y;
      if (s.x > maxX) maxX = s.x;
      if (s.y > maxY) maxY = s.y;
    }
    return (minX: minX, minY: minY, maxX: maxX, maxY: maxY);
  }
}
