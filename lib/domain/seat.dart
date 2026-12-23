import 'seat_status.dart';
import 'tier.dart';

/// Immutable event metadata parsed from stageseat-venue.json.
final class VenueMeta {
  const VenueMeta({
    required this.event,
    required this.venue,
    required this.dateUtc,
    required this.currency,
    required this.maxSeatsPerOrder,
    required this.note,
  });

  final String event;
  final String venue;
  final DateTime dateUtc;
  final String currency;
  final int maxSeatsPerOrder;
  final String note;
}

/// Abstract stage rectangle on the venue coordinate plane.
final class StageRect {
  const StageRect({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  final double x;
  final double y;
  final double width;
  final double height;

  double get centerX => x + width / 2;
  double get centerY => y + height / 2;
}

/// Bounding box computed from parsed seats belonging to one section.
final class SectionBounds {
  const SectionBounds({
    required this.section,
    required this.minX,
    required this.minY,
    required this.maxX,
    required this.maxY,
  });

  final String section;
  final double minX;
  final double minY;
  final double maxX;
  final double maxY;

  double get centerX => (minX + maxX) / 2;
  double get centerY => (minY + maxY) / 2;
}

/// Immutable seat definition. Live availability lives separately in
/// VenueStatusStore so parsed venue geometry never mutates.
final class Seat {
  const Seat({
    required this.index,
    required this.id,
    required this.section,
    required this.row,
    required this.number,
    required this.x,
    required this.y,
    required this.tier,
    required this.initialStatus,
    this.accessible = false,
  });

  final int index;
  final String id;
  final String section;
  final int row;
  final int number;
  final double x;
  final double y;
  final Tier tier;
  final SeatStatus initialStatus;
  final bool accessible;

  String get rowKey => '$section|$row';

  bool isRowNeighborOf(Seat other) =>
      section == other.section &&
      row == other.row &&
      (number - other.number).abs() == 1;
}
