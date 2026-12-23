import 'package:flutter_test/flutter_test.dart';
import 'package:stageseat/domain/pricing.dart';
import 'package:stageseat/domain/seat.dart';
import 'package:stageseat/domain/seat_status.dart';
import 'package:stageseat/domain/tier.dart';
import 'package:stageseat/domain/venue.dart';

Venue _sampleVenue() {
  final seats = <Seat>[
    for (var i = 0; i < 6; i++)
      Seat(
        index: i,
        id: 'P-$i',
        section: 'FLOOR-C',
        row: 1,
        number: i + 1,
        x: 520.0 + i * 10,
        y: 130,
        tier: Tier.platinum,
        initialStatus: SeatStatus.available,
      ),
    const Seat(
      index: 6,
      id: 'G-1',
      section: 'FLOOR-L',
      row: 1,
      number: 1,
      x: 330,
      y: 130,
      tier: Tier.gold,
      initialStatus: SeatStatus.available,
    ),
    const Seat(
      index: 7,
      id: 'S-1',
      section: 'LOWER-L',
      row: 1,
      number: 1,
      x: 100,
      y: 140,
      tier: Tier.silver,
      initialStatus: SeatStatus.available,
    ),
    const Seat(
      index: 8,
      id: 'B-1',
      section: 'UPPER-L',
      row: 1,
      number: 1,
      x: 60,
      y: 340,
      tier: Tier.bronze,
      initialStatus: SeatStatus.available,
    ),
  ];
  return Venue(
    meta: VenueMeta(
      event: 'Test Live',
      venue: 'Test Arena',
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
    seats: seats,
    skippedRowCount: 0,
  );
}

void main() {
  final venue = _sampleVenue();

  test('empty selection totals 0', () {
    final p = computePricing(venue, const []);
    expect(p.totalBdt, 0);
    expect(p.seatCount, 0);
    expect(p.subtotals, isEmpty);
  });

  test('6 platinum seats total 48,000 BDT', () {
    final p = computePricing(venue, [for (var i = 0; i < 6; i++) 'P-$i']);
    expect(p.totalBdt, 48000);
    expect(p.seatCount, 6);
    expect(p.subtotals.single.subtotalBdt, 48000);
  });

  test('mixed tier subtotals sum cleanly to total', () {
    final p = computePricing(venue, const ['P-0', 'G-1', 'S-1', 'B-1']);
    expect(p.totalBdt, 8000 + 5000 + 3000 + 1500);
    final sum = p.subtotals.fold<int>(0, (acc, line) => acc + line.subtotalBdt);
    expect(sum, p.totalBdt);
    expect(p.subtotals.map((l) => l.tier), Tier.values);
  });
}
