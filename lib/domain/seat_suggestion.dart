import 'seat.dart';
import 'tier.dart';

/// A suggested contiguous block of seats or individual replacement seat(s).
final class SeatSuggestion {
  const SeatSuggestion({
    required this.seats,
    required this.score,
    required this.priceDeltaBdt,
    required this.isSameTier,
  });

  final List<Seat> seats;
  final double score;
  final int priceDeltaBdt;
  final bool isSameTier;

  String get section => seats.first.section;
  int get row => seats.first.row;
  Tier get tier => seats.first.tier;
  List<String> get ids => [for (final s in seats) s.id];
}
