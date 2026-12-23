import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stageseat/core/result.dart';
import 'package:stageseat/data/demand_simulator.dart';
import 'package:stageseat/data/venue_status_store.dart';
import 'package:stageseat/domain/seat.dart';
import 'package:stageseat/domain/seat_status.dart';
import 'package:stageseat/domain/tier.dart';
import 'package:stageseat/domain/venue.dart';

Venue _smallVenue() => Venue(
  meta: VenueMeta(
    event: 'Test',
    venue: 'Arena',
    dateUtc: DateTime.utc(2027, 2, 12, 13),
    currency: 'BDT',
    maxSeatsPerOrder: 6,
    note: '',
  ),
  stage: const StageRect(x: 0, y: 0, width: 100, height: 20),
  priceByTier: const {
    Tier.platinum: 8000,
    Tier.gold: 5000,
    Tier.silver: 3000,
    Tier.bronze: 1500,
  },
  seats: const [
    Seat(index: 0, id: 'A-1', section: 'A', row: 1, number: 1, x: 10, y: 40, tier: Tier.gold, initialStatus: SeatStatus.available),
    Seat(index: 1, id: 'A-2', section: 'A', row: 1, number: 2, x: 20, y: 40, tier: Tier.gold, initialStatus: SeatStatus.available),
    Seat(index: 2, id: 'A-3', section: 'A', row: 1, number: 3, x: 30, y: 40, tier: Tier.gold, initialStatus: SeatStatus.blocked),
    Seat(index: 3, id: 'A-4', section: 'A', row: 1, number: 4, x: 40, y: 40, tier: Tier.gold, initialStatus: SeatStatus.sold),
  ],
  skippedRowCount: 0,
);

void main() {
  test('simulator sells only available seats, never blocked, and stops when empty', () {
    final store = VenueStatusStore(_smallVenue());
    addTearDown(store.dispose);
    final sim = DemandSimulator(
      store: store,
      random: math.Random(42),
      clock: Clock.fixed(DateTime.utc(2027, 1, 1, 12)),
    );
    addTearDown(sim.dispose);

    final first = sim.tickOnce();
    final second = sim.tickOnce();
    final third = sim.tickOnce();

    expect(first, isNotNull);
    expect(second, isNotNull);
    expect(third, isNull);
    expect(store.statusOf(2), SeatStatus.blocked);
    expect(store.isSoldOut, isTrue);
  });

  test('confirmBookingAtomic is strictly all-or-nothing', () {
    final store = VenueStatusStore(_smallVenue());
    addTearDown(store.dispose);
    final now = DateTime.utc(2027, 1, 1, 12);

    // One seat is already sold -> entire booking rejected with zero mutation.
    final failRes = store.confirmBookingAtomic(const ['A-1', 'A-4'], now);
    expect(failRes, isA<Err<List<String>>>());
    expect(store.statusOf(0), SeatStatus.available);

    // Both available -> both atomically marked sold.
    final okRes = store.confirmBookingAtomic(const ['A-1', 'A-2'], now);
    expect(okRes, isA<Ok<List<String>>>());
    expect(store.statusOf(0), SeatStatus.sold);
    expect(store.statusOf(1), SeatStatus.sold);
    expect(store.isSoldOut, isTrue);
  });
}
