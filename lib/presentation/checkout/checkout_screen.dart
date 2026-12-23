import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/haptic_theme.dart';
import '../../app/theme/stage_colors.dart';
import '../../app/theme/stage_shapes.dart';
import '../../app/theme/stage_typography.dart';
import '../../core/constants.dart';
import '../../core/utils/formatters.dart';
import '../state/checkout_notifier.dart';
import '../state/selection_notifier.dart';
import '../state/venue_providers.dart';
import 'payment_screen.dart';

/// Sealed outcome for the checkout conflict confirmation dialog so a null
/// dismissal is handled explicitly instead of `?? true`.
sealed class ConfirmOutcome {
  const ConfirmOutcome();
}

final class ConfirmBack extends ConfirmOutcome {
  const ConfirmBack();
}

final class ConfirmContinue extends ConfirmOutcome {
  const ConfirmContinue();
}

final class ConfirmDismissed extends ConfirmOutcome {
  const ConfirmDismissed();
}

/// Checkout summary screen with atomic all-or-nothing booking confirmation,
/// inline button progress (no full-screen spinner), and PopScope preservation.
final class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    final venue = ref.watch(loadedVenueProvider);
    final summary = ref.watch(pricingProvider);
    final checkout = ref.watch(checkoutProvider);

    return PopScope(
      canPop: !checkout.isConfirming,
      child: Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.readableMaxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(s.space24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            StageFormatters.cleanDisplayTitle(
                              venue?.meta.event ?? AppConstants.fallbackEventTitle,
                            ),
                            style: textTheme.headlineSmall,
                          ),
                          SizedBox(height: s.space4),
                          if (venue != null)
                            Text(
                              '${StageFormatters.eventDateTime(venue.meta.dateUtc)} · '
                              '${StageFormatters.cleanDisplayTitle(venue.meta.venue)}',
                              style: textTheme.bodyMedium?.copyWith(
                                color: c.inkSecondary,
                              ),
                            ),
                          SizedBox(height: s.space24),
                          if (summary.subtotals.isEmpty)
                            DecoratedBox(
                              decoration: ShapeDecoration(
                                color: c.surfaceBase,
                                shape: s.cardShape(
                                  side: BorderSide(color: c.lineDecorative),
                                ),
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(s.space20),
                                child: Text(
                                  'No seats selected. Return to the map to pick '
                                  'your seats.',
                                  style: textTheme.bodyMedium,
                                ),
                              ),
                            )
                          else
                            DecoratedBox(
                              decoration: ShapeDecoration(
                                color: c.surfaceBase,
                                shape: s.cardShape(
                                  side: BorderSide(color: c.lineDecorative),
                                ),
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(s.space20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    for (final line in summary.subtotals) ...[
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '${line.tier.label} × ${line.seats.length}',
                                            style: StageTypography.tabular(
                                              textTheme.titleMedium,
                                            ),
                                          ),
                                          Text(
                                            StageFormatters.bdt(
                                              line.subtotalBdt,
                                            ),
                                            style: StageTypography.tabular(
                                              textTheme.titleMedium,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: s.space8),
                                      for (final seat in line.seats) ...[
                                        Text(
                                          StageFormatters.seatShortLabel(
                                            seat.section,
                                            seat.row,
                                            seat.number,
                                          ),
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: c.inkSecondary,
                                          ),
                                        ),
                                        SizedBox(height: s.space4),
                                      ],
                                      Divider(height: s.space24),
                                    ],
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Total',
                                          style: textTheme.headlineSmall,
                                        ),
                                        Text(
                                          StageFormatters.bdt(summary.totalBdt),
                                          style: StageTypography.tabular(
                                            textTheme.headlineSmall?.copyWith(
                                              color: c.accentText,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      s.space24,
                      s.space12,
                      s.space24,
                      s.space20,
                    ),
                    child: FilledButton(
                      onPressed: summary.seatCount > 0 && !checkout.isConfirming
                          ? () {
                              HapticTheme.of(context).fire(
                                StageHapticEvent.select,
                                enabled: ref.read(hapticsEnabledProvider),
                              );
                              unawaited(
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const PaymentScreen(),
                                  ),
                                ),
                              );
                            }
                          : null,
                      child: Text(
                        'Confirm booking · '
                        '${StageFormatters.bdt(summary.totalBdt)}',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
