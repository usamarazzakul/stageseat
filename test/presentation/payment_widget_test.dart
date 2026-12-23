import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stageseat/app/theme/stage_theme.dart';
import 'package:stageseat/core/result.dart';
import 'package:stageseat/domain/seat.dart';
import 'package:stageseat/domain/seat_status.dart';
import 'package:stageseat/domain/tier.dart';
import 'package:stageseat/domain/venue.dart';
import 'package:stageseat/presentation/checkout/payment_screen.dart';
import 'package:stageseat/presentation/state/selection_notifier.dart';
import 'package:stageseat/presentation/state/venue_providers.dart';

Venue _venue() => Venue(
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
    Seat(
      index: 0,
      id: 'FLOOR-C-1-1',
      section: 'FLOOR-C',
      row: 1,
      number: 1,
      x: 520,
      y: 130,
      tier: Tier.platinum,
      initialStatus: SeatStatus.available,
    ),
  ],
  skippedRowCount: 0,
);

void main() {
  testWidgets('payment screen switches mock methods and updates CTA', (tester) async {
    final container = ProviderContainer.test(
      overrides: [venueProvider.overrideWith((_) async => Ok(_venue()))],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: buildStageTheme(), home: const PaymentScreen()),
      ),
    );
    await tester.pumpAndSettle();

    container.read(selectionProvider.notifier).applyBlock(const ['FLOOR-C-1-1']);
    await tester.pump();

    expect(find.text('bKash'), findsOneWidget);
    expect(find.text('Nagad'), findsOneWidget);
    expect(find.text('Rocket'), findsOneWidget);
    expect(find.text('Card'), findsOneWidget);
    expect(find.text('Continue with bKash · BDT 8,000'), findsOneWidget);

    await tester.tap(find.text('Nagad'));
    await tester.pump();

    expect(find.text('Continue with Nagad · BDT 8,000'), findsOneWidget);
  });
}
