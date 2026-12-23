import 'package:flutter_test/flutter_test.dart';
import 'package:stageseat/core/result.dart';
import 'package:stageseat/domain/seat.dart';
import 'package:stageseat/domain/seat_status.dart';
import 'package:stageseat/domain/selection_rules.dart';
import 'package:stageseat/domain/tier.dart';
import 'package:stageseat/domain/venue.dart';

Venue _buildVenue({int maxSeats = 6}) => Venue(
  meta: VenueMeta(
    event: 'Test',
    venue: 'Arena',
    dateUtc: DateTime.utc(2027, 2, 12, 13),
    currency: 'BDT',
    maxSeatsPerOrder: maxSeats,
    note: '',
  ),
  stage: const StageRect(x: 400, y: 20, width: 400, height: 70),
  priceByTier: const {
    Tier.platinum: 8000,
    Tier.gold: 5000,
    Tier.silver: 3000,
    Tier.bronze: 1500,
  },
  seats: [
    for (var i = 0; i < 8; i++)
      Seat(
        index: i,
        id: 'S-$i',
        section: 'FLOOR-C',
        row: 1,
        number: i + 1,
        x: 520.0 + i * 10,
        y: 130,
        tier: Tier.platinum,
        initialStatus: SeatStatus.available,
      ),
  ],
  skippedRowCount: 0,
);

void main() {
  final venue = _buildVenue(maxSeats: 6);

  test('adds available seat and toggles it off on second tap', () {
    final added = SelectionRules.toggle(
      venue: venue,
      currentIds: const [],
      seatId: 'S-0',
      liveStatus: SeatStatus.available,
    );
    expect(added, isA<SeatAdded>());
    final ids = (added as SeatAdded).nextIds;
    expect(ids, ['S-0']);

    final removed = SelectionRules.toggle(
      venue: venue,
      currentIds: ids,
      seatId: 'S-0',
      liveStatus: SeatStatus.available,
    );
    expect(removed, isA<SeatRemoved>());
    expect((removed as SeatRemoved).nextIds, isEmpty);
  });

  test('rejects sold and blocked seats with typed Failure codes', () {
    final sold = SelectionRules.toggle(
      venue: venue,
      currentIds: const [],
      seatId: 'S-0',
      liveStatus: SeatStatus.sold,
    );
    expect((sold as SeatToggleRejected).failure, Failure.seatTaken);

    final blocked = SelectionRules.toggle(
      venue: venue,
      currentIds: const [],
      seatId: 'S-1',
      liveStatus: SeatStatus.blocked,
    );
    expect((blocked as SeatToggleRejected).failure, Failure.seatBlocked);
  });

  test('enforces maxSeatsPerOrder read from venue JSON', () {
    final seventh = SelectionRules.toggle(
      venue: venue,
      currentIds: const ['S-0', 'S-1', 'S-2', 'S-3', 'S-4', 'S-5'],
      seatId: 'S-6',
      liveStatus: SeatStatus.available,
    );
    expect((seventh as SeatToggleRejected).failure, Failure.limitReached);
  });

  test('reconcileSold removes lost seats and preserves remaining', () {
    final res = SelectionRules.reconcileSold(
      currentIds: const ['S-0', 'S-1', 'S-2'],
      soldIds: const {'S-1'},
    );
    expect(res.kept, ['S-0', 'S-2']);
    expect(res.lost, ['S-1']);
  });
}
