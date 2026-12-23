import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/haptic_theme.dart';
import '../../app/theme/stage_colors.dart';
import '../../app/theme/stage_shapes.dart';
import '../../app/theme/stage_typography.dart';
import '../../core/constants.dart';
import '../../core/utils/formatters.dart';
import '../seat_map/seat_map_buffers.dart';
import '../state/checkout_notifier.dart';
import '../state/selection_notifier.dart';
import '../state/venue_providers.dart';
import 'payment_screen.dart';

/// Sealed outcome for conflict confirmation dialogs so null dismissal is
/// handled explicitly instead of `?? true`.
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

/// Clean editorial checkout summary separated by hairlines (no heavy box
/// nesting) with a grounded confirmation dock.
final class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    final hairline = StageShapes.hairlineWidth(context);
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
                              venue?.meta.event ??
                                  AppConstants.fallbackEventTitle,
                            ),
                            style: textTheme.headlineSmall,
                          ),
                          SizedBox(height: s.space4),
                          if (venue != null)
                            Text(
                              '${StageFormatters.eventDateTime(venue.meta.dateUtc)}\n'
                              '${StageFormatters.cleanDisplayTitle(venue.meta.venue)}',
                              style: textTheme.bodyMedium?.copyWith(
                                color: c.inkSecondary,
                              ),
                            ),
                          SizedBox(height: s.space24),
                          Divider(height: hairline, color: c.lineDecorative),
                          if (summary.subtotals.isEmpty)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: s.space24),
                              child: Text(
                                'No seats selected. Return to the map to pick your seats.',
                                style: textTheme.bodyMedium,
                              ),
                            )
                          else ...[
                            for (final line in summary.subtotals) ...[
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: s.space16,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        DecoratedBox(
                                          decoration: BoxDecoration(
                                            color: SeatMapBuffers.colorForTier(
                                              c,
                                              line.tier,
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const SizedBox(
                                            width: 8,
                                            height: 8,
                                          ),
                                        ),
                                        SizedBox(width: s.space8),
                                        Expanded(
                                          child: Text(
                                            '${line.tier.label} × ${line.seats.length}',
                                            style: StageTypography.tabular(
                                              textTheme.titleMedium,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          StageFormatters.bdt(line.subtotalBdt),
                                          style: StageTypography.tabular(
                                            textTheme.titleMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: s.space8),
                                    for (final seat in line.seats) ...[
                                      Padding(
                                        padding: EdgeInsetsDirectional.only(
                                          start: s.space16,
                                          bottom: s.space4,
                                        ),
                                        child: Text(
                                          StageFormatters.seatShortLabel(
                                            seat.section,
                                            seat.row,
                                            seat.number,
                                          ),
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: c.inkSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              Divider(height: hairline, color: c.lineDecorative),
                            ],
                            SizedBox(height: s.space16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Total', style: textTheme.titleMedium),
                                Text(
                                  StageFormatters.bdt(summary.totalBdt),
                                  style: StageTypography.tabular(
                                    textTheme.headlineSmall?.copyWith(
                                      color: c.inkPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.surfaceBase,
                      border: Border(
                        top: BorderSide(color: c.lineDecorative, width: hairline),
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        s.space24,
                        s.space12,
                        s.space24,
                        s.space16,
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
