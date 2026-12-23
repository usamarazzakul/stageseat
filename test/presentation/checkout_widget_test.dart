import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stageseat/app/theme/stage_theme.dart';
import 'package:stageseat/core/result.dart';
import 'package:stageseat/domain/seat.dart';
import 'package:stageseat/domain/seat_status.dart';
import 'package:stageseat/domain/tier.dart';
import 'package:stageseat/domain/venue.dart';
import 'package:stageseat/presentation/checkout/checkout_screen.dart';
import 'package:stageseat/presentation/state/selection_notifier.dart';
import 'package:stageseat/presentation/state/venue_providers.dart';

Venue _testVenue() => Venue(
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
    Seat(index: 1, id: 'FLOOR-L-2-2', section: 'FLOOR-L', row: 2, number: 2, x: 340, y: 142, tier: Tier.gold, initialStatus: SeatStatus.available),
  ],
  skippedRowCount: 0,
);

void main() {
  testWidgets('checkout displays grouped seats and exact BDT total', (tester) async {
    final venue = _testVenue();
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [venueProvider.overrideWith((_) async => Ok(venue))],
        child: MaterialApp(
          theme: buildStageTheme(),
          home: const _SeededCheckout(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Platinum × 1'), findsOneWidget);
    expect(find.text('Gold × 1'), findsOneWidget);
    expect(find.text('BDT 13,000'), findsOneWidget);
    expect(find.text('Confirm booking · BDT 13,000'), findsOneWidget);
  });
}

class _SeededCheckout extends ConsumerStatefulWidget {
  const _SeededCheckout();

  @override
  ConsumerState<_SeededCheckout> createState() => _SeededCheckoutState();
}

class _SeededCheckoutState extends ConsumerState<_SeededCheckout> {
  bool _seeded = false;

  @override
  Widget build(BuildContext context) {
    final loaded = ref.watch(loadedVenueProvider);
    if (loaded != null && !_seeded) {
      _seeded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(selectionProvider.notifier).applyBlock(const ['FLOOR-C-1-1', 'FLOOR-L-2-2']);
      });
    }
    return const CheckoutScreen();
  }
}
