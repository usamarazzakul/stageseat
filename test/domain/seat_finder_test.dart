import 'package:flutter_test/flutter_test.dart';
import 'package:stageseat/domain/seat.dart';
import 'package:stageseat/domain/seat_finder.dart';
import 'package:stageseat/domain/seat_status.dart';
import 'package:stageseat/domain/tier.dart';
import 'package:stageseat/domain/venue.dart';

Venue _aisleVenue() => Venue(
  meta: VenueMeta(
    event: 'Test',
    venue: 'Arena',
    dateUtc: DateTime.utc(2027, 2, 12, 13),
    currency: 'BDT',
    maxSeatsPerOrder: 6,
    note: '',
  ),
  stage: const StageRect(x: 400, y: 20, width: 400, height: 70),
  priceByTier: const {
    Tier.platinum: 8000,
    Tier.gold: 5000,
    Tier.silver: 3000,
    Tier.bronze: 1500,
  },
  seats: const [
    // Section A ends at 16; Section B starts at 1 across an aisle.
    Seat(
      index: 0,
      id: 'FLOOR-L-1-15',
      section: 'FLOOR-L',
      row: 1,
      number: 15,
      x: 470,
      y: 130,
      tier: Tier.gold,
      initialStatus: SeatStatus.available,
    ),
    Seat(
      index: 1,
      id: 'FLOOR-L-1-16',
      section: 'FLOOR-L',
      row: 1,
      number: 16,
      x: 480,
      y: 130,
      tier: Tier.gold,
      initialStatus: SeatStatus.available,
    ),
    Seat(
      index: 2,
      id: 'FLOOR-C-1-1',
      section: 'FLOOR-C',
      row: 1,
      number: 1,
      x: 520,
      y: 130,
      tier: Tier.platinum,
      initialStatus: SeatStatus.available,
    ),
    Seat(
      index: 3,
      id: 'FLOOR-C-1-2',
      section: 'FLOOR-C',
      row: 1,
      number: 2,
      x: 530,
      y: 130,
      tier: Tier.platinum,
      initialStatus: SeatStatus.available,
    ),
    Seat(
      index: 4,
      id: 'FLOOR-C-1-3',
      section: 'FLOOR-C',
      row: 1,
      number: 3,
      x: 540,
      y: 130,
      tier: Tier.platinum,
      initialStatus: SeatStatus.available,
    ),
  ],
  skippedRowCount: 0,
);

void main() {
  final venue = _aisleVenue();

  test('adjacency never crosses aisles between sections', () {
    expect(
      venue.seatById('FLOOR-L-1-16')!.isRowNeighborOf(
        venue.seatById('FLOOR-C-1-1')!,
      ),
      isFalse,
    );
    expect(
      venue.seatById('FLOOR-C-1-1')!.isRowNeighborOf(
        venue.seatById('FLOOR-C-1-2')!,
      ),
      isTrue,
    );
  });

  test('findBestBlocks picks contiguous seats closest to stage center', () {
    final blocks = SeatFinder.findBestBlocks(
      venue: venue,
      statusCodeOf: (_) => SeatStatus.available.code,
      partySize: 3,
    );
    expect(blocks, hasLength(1));
    expect(blocks.first.ids, ['FLOOR-C-1-1', 'FLOOR-C-1-2', 'FLOOR-C-1-3']);
  });

  test('findSimilar falls back to nearest tier with price delta when sold out', () {
    // Only Gold seats (0, 1) are available; Platinum seat 2 was lost.
    final similar = SeatFinder.findSimilar(
      venue: venue,
      statusCodeOf: (i) => i < 2 ? SeatStatus.available.code : SeatStatus.sold.code,
      lostSeats: [venue.seats[2]],
      remainingSeats: const [],
    );
    expect(similar, isNotEmpty);
    expect(similar.first.isSameTier, isFalse);
    expect(similar.first.tier, Tier.gold);
    expect(similar.first.priceDeltaBdt, -3000);
  });
}
