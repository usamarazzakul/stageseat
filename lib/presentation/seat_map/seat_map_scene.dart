import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../../app/theme/stage_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/tier.dart';
import '../../domain/venue.dart';
import 'canvas_transform.dart';

/// Precomputed compact geometry arrays built once per venue load so painters
/// perform zero allocations per frame inside [paint()].
final class SeatMapGeometry {
  SeatMapGeometry(this.venue)
    : count = venue.seats.length,
      logicalX = Float32List(venue.seats.length),
      logicalY = Float32List(venue.seats.length),
      tierCodes = Uint8List(venue.seats.length),
      accessible = Uint8List(venue.seats.length),
      sectionLabels = List.unmodifiable([
        for (final sec in venue.sections)
          (
            section: sec.section,
            label: StageFormatters.sectionShortLabel(sec.section),
            rect: Rect.fromLTRB(
              sec.minX - 5,
              sec.minY - 5,
              sec.maxX + 5,
              sec.maxY + 5,
            ),
          ),
      ]) {
    for (final seat in venue.seats) {
      final i = seat.index;
      logicalX[i] = seat.x;
      logicalY[i] = seat.y;
      tierCodes[i] = seat.tier.rank;
      accessible[i] = seat.accessible ? 1 : 0;
    }
  }

  final Venue venue;
  final int count;
  final Float32List logicalX;
  final Float32List logicalY;
  final Uint8List tierCodes;
  final Uint8List accessible;
  final List<({String section, String label, Rect rect})> sectionLabels;

  Rect get logicalRect => Rect.fromLTWH(
    venue.canvasMinX,
    venue.canvasMinY,
    venue.canvasWidth,
    venue.canvasHeight,
  );
}

/// Immutable scene value for the static seat map layer.
@immutable
final class SeatMapStaticScene {
  const SeatMapStaticScene({
    required this.geometry,
    required this.transform,
    required this.colors,
    required this.lodBucket,
    required this.textDirection,
    required this.highlightedTier,
    required this.accessibleOnly,
    required this.labelStyle,
    required this.stageLabelStyle,
  });

  final SeatMapGeometry geometry;
  final CanvasTransform transform;
  final StageColors colors;
  final int lodBucket;
  final TextDirection textDirection;
  final Tier? highlightedTier;
  final bool accessibleOnly;
  final TextStyle labelStyle;
  final TextStyle stageLabelStyle;

  @override
  bool operator ==(Object other) =>
      other is SeatMapStaticScene &&
      identical(other.geometry, geometry) &&
      other.transform == transform &&
      other.colors == colors &&
      other.lodBucket == lodBucket &&
      other.textDirection == textDirection &&
      other.highlightedTier == highlightedTier &&
      other.accessibleOnly == accessibleOnly;

  @override
  int get hashCode => Object.hash(
    geometry.count,
    transform,
    colors,
    lodBucket,
    textDirection,
    highlightedTier,
    accessibleOnly,
  );
}

/// Immutable scene value for the dynamic overlay layer.
@immutable
final class SeatMapDynamicScene {
  const SeatMapDynamicScene({
    required this.geometry,
    required this.transform,
    required this.colors,
    required this.selectedIndices,
    required this.previewIndices,
    required this.lostIndices,
    required this.justSoldIndices,
    required this.reduceMotion,
    required this.pulsePhase,
    required this.popPhase,
  });

  final SeatMapGeometry geometry;
  final CanvasTransform transform;
  final StageColors colors;
  final List<int> selectedIndices;
  final List<int> previewIndices;
  final List<int> lostIndices;
  final Map<int, double> justSoldIndices;
  final bool reduceMotion;
  final ValueListenable<double> pulsePhase;
  final ValueListenable<double> popPhase;

  @override
  bool operator ==(Object other) =>
      other is SeatMapDynamicScene &&
      identical(other.geometry, geometry) &&
      other.transform == transform &&
      other.colors == colors &&
      listEquals(other.selectedIndices, selectedIndices) &&
      listEquals(other.previewIndices, previewIndices) &&
      listEquals(other.lostIndices, lostIndices) &&
      mapEquals(other.justSoldIndices, justSoldIndices) &&
      other.reduceMotion == reduceMotion;

  @override
  int get hashCode => Object.hash(
    geometry.count,
    transform,
    colors,
    Object.hashAll(selectedIndices),
    Object.hashAll(previewIndices),
    Object.hashAll(lostIndices),
    reduceMotion,
  );
}
