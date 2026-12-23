import 'seat.dart';
import 'seat_status.dart';
import 'tier.dart';
import 'venue.dart';

/// Immutable subtotal line for one seating tier.
final class TierSubtotal {
  const TierSubtotal({
    required this.tier,
    required this.seats,
    required this.unitPriceBdt,
    required this.subtotalBdt,
  });

  final Tier tier;
  final List<Seat> seats;
  final int unitPriceBdt;
  final int subtotalBdt;
}

/// Derived pricing breakdown for the user's current seat selection.
final class PricingSummary {
  const PricingSummary({
    required this.selectedSeats,
    required this.subtotals,
    required this.totalBdt,
  });

  static const empty = PricingSummary(
    selectedSeats: <Seat>[],
    subtotals: <TierSubtotal>[],
    totalBdt: 0,
  );

  final List<Seat> selectedSeats;
  final List<TierSubtotal> subtotals;
  final int totalBdt;

  int get seatCount => selectedSeats.length;
}

/// Computes derived tier subtotals and grand total from selected seat IDs.
PricingSummary computePricing(Venue venue, List<String> selectedIds) {
  if (selectedIds.isEmpty) return PricingSummary.empty;

  final byTier = <Tier, List<Seat>>{};
  final orderedSeats = <Seat>[];
  for (final id in selectedIds) {
    final seat = venue.seatById(id);
    if (seat == null) continue;
    orderedSeats.add(seat);
    byTier.putIfAbsent(seat.tier, () => <Seat>[]).add(seat);
  }

  final subtotals = <TierSubtotal>[];
  var total = 0;
  for (final tier in Tier.values) {
    final group = byTier[tier];
    if (group == null || group.isEmpty) continue;
    group.sort((a, b) {
      final sec = a.section.compareTo(b.section);
      if (sec != 0) return sec;
      final row = a.row.compareTo(b.row);
      return row != 0 ? row : a.number.compareTo(b.number);
    });
    final unit = venue.priceFor(tier);
    final subtotal = unit * group.length;
    total += subtotal;
    subtotals.add(
      TierSubtotal(
        tier: tier,
        seats: List.unmodifiable(group),
        unitPriceBdt: unit,
        subtotalBdt: subtotal,
      ),
    );
  }

  return PricingSummary(
    selectedSeats: List.unmodifiable(orderedSeats),
    subtotals: List.unmodifiable(subtotals),
    totalBdt: total,
  );
}

  // Derived availability counts per tier and venue-wide.
final class TierAvailability {
  const TierAvailability({
    required this.availableByTier,
    required this.totalByTier,
    required this.accessibleByTier,
    required this.totalAvailable,
    required this.totalSold,
    required this.totalBlocked,
  });

  final Map<Tier, int> availableByTier;
  final Map<Tier, int> totalByTier;
  final Map<Tier, int> accessibleByTier;
  final int totalAvailable;
  final int totalSold;
  final int totalBlocked;

  int availableFor(Tier tier) => availableByTier[tier] ?? 0;
  int totalFor(Tier tier) => totalByTier[tier] ?? 0;
  int accessibleFor(Tier tier) => accessibleByTier[tier] ?? 0;
  double fillFractionFor(Tier tier) {
    final total = totalFor(tier);
    if (total <= 0) return 0;
    return ((total - availableFor(tier)) / total).clamp(0.0, 1.0);
  }
  bool isTierSoldOut(Tier tier) => availableFor(tier) == 0;
  bool get isVenueSoldOut => totalAvailable == 0;

  factory TierAvailability.compute(
    Venue venue,
    int Function(int index) statusCodeOf,
  ) {
    final avail = {for (final t in Tier.values) t: 0};
    final totals = {for (final t in Tier.values) t: 0};
    final access = {for (final t in Tier.values) t: 0};
    var totalAvail = 0;
    var totalSold = 0;
    var totalBlocked = 0;

    for (final s in venue.seats) {
      totals[s.tier] = (totals[s.tier] ?? 0) + 1;
      final st = SeatStatus.fromCode(statusCodeOf(s.index));
      switch (st) {
        case SeatStatus.available:
          totalAvail++;
          avail[s.tier] = (avail[s.tier] ?? 0) + 1;
          if (s.accessible) {
            access[s.tier] = (access[s.tier] ?? 0) + 1;
          }
        case SeatStatus.sold:
          totalSold++;
        case SeatStatus.blocked:
          totalBlocked++;
      }
    }

    return TierAvailability(
      availableByTier: Map.unmodifiable(avail),
      totalByTier: Map.unmodifiable(totals),
      accessibleByTier: Map.unmodifiable(access),
      totalAvailable: totalAvail,
      totalSold: totalSold,
      totalBlocked: totalBlocked,
    );
  }
}
