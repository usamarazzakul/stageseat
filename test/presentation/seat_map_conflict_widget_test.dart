import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stageseat/app/theme/stage_theme.dart';
import 'package:stageseat/core/clock_provider.dart';
import 'package:stageseat/core/result.dart';
import 'package:stageseat/domain/seat.dart';
import 'package:stageseat/domain/seat_status.dart';
import 'package:stageseat/domain/tier.dart';
import 'package:stageseat/domain/venue.dart';
import 'package:stageseat/presentation/seat_map/seat_map_screen.dart';
import 'package:stageseat/presentation/state/selection_notifier.dart';
import 'package:stageseat/presentation/state/venue_providers.dart';

Venue _conflictVenue() => Venue(
  meta: VenueMeta(
    event: 'Echoes of Dhaka Live',
    venue: 'Bashundhara Arena',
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
    Seat(index: 0, id: 'FLOOR-C-1-1', section: 'FLOOR-C', row: 1, number: 1, x: 520, y: 130, tier: Tier.platinum, initialStatus: SeatStatus.available),
    Seat(index: 1, id: 'FLOOR-C-1-2', section: 'FLOOR-C', row: 1, number: 2, x: 530, y: 130, tier: Tier.platinum, initialStatus: SeatStatus.available),
    Seat(index: 2, id: 'FLOOR-C-1-3', section: 'FLOOR-C', row: 1, number: 3, x: 540, y: 130, tier: Tier.platinum, initialStatus: SeatStatus.available),
  ],
  skippedRowCount: 0,
);

void main() {
  testWidgets('selling a selected seat removes it and shows conflict banner', (tester) async {
    final venue = _conflictVenue();
    final container = ProviderContainer.test(
      overrides: [
        clockProvider.overrideWithValue(Clock.fixed(DateTime.utc(2027, 1, 1, 12))),
        venueProvider.overrideWith((_) async => Ok(venue)),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildStageTheme(),
          home: const SeatMapScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    container.read(selectionProvider.notifier).applyBlock(const ['FLOOR-C-1-1', 'FLOOR-C-1-2']);
    await tester.pump();

    // Pause automatic timer so test stays strictly deterministic.
    container.read(demandSimulatorProvider)?.pause();
    container.read(venueStatusStoreProvider)!.sellSeat(0, DateTime.utc(2027, 1, 1, 12));
    await tester.pump();
    await tester.pump();

    expect(container.read(selectionProvider).selectedIds, ['FLOOR-C-1-2']);
    expect(find.text('Find similar'), findsOneWidget);
    expect(find.textContaining('Row 1, Seat 1 in Floor Center'), findsOneWidget);
  });
}
