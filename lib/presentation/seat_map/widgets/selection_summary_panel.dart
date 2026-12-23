import 'package:flutter/material.dart';

import '../../../app/theme/stage_colors.dart';
import '../../../app/theme/stage_motion.dart';
import '../../../app/theme/stage_shapes.dart';
import '../../../app/theme/stage_typography.dart';
import '../../../core/constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/pricing.dart';
import '../../seat_map/seat_map_buffers.dart';

/// Shared order summary panel used both inside the phone bottom bar/sheet
/// and as the persistent right pane on expanded/tablet widths (>= 840 dp).
final class SelectionSummaryPanel extends StatelessWidget {
  const SelectionSummaryPanel({
    required this.summary,
    required this.maxSeats,
    required this.isVenueSoldOut,
    required this.onRemoveSeat,
    required this.onBestSeats,
    required this.onOpenSeatList,
    required this.onCheckout,
    this.inlineFeedback,
    this.expandSeats = true,
    super.key,
  });

  final PricingSummary summary;
  final int maxSeats;
  final bool isVenueSoldOut;
  final ValueChanged<String> onRemoveSeat;
  final VoidCallback onBestSeats;
  final VoidCallback onOpenSeatList;
  final VoidCallback onCheckout;
  final String? inlineFeedback;
  final bool expandSeats;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final motion = StageMotion.of(context);
    final textTheme = Theme.of(context).textTheme;
    final dur = StageMotion.resolve(context, motion.short);

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.surfaceBase,
        shape: s.cardShape(side: BorderSide(color: c.lineDecorative)),
      ),
      child: Padding(
        padding: EdgeInsets.all(s.space16),
        child: Column(
          mainAxisSize: expandSeats ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Your seats (${summary.seatCount}/$maxSeats)',
                    style: StageTypography.tabular(textTheme.titleMedium),
                  ),
                ),
                AnimatedSwitcher(
                  duration: dur,
                  child: Text(
                    StageFormatters.bdt(summary.totalBdt),
                    key: ValueKey<int>(summary.totalBdt),
                    style: StageTypography.tabular(
                      textTheme.headlineSmall?.copyWith(color: c.accentText),
                    ),
                  ),
                ),
              ],
            ),
            if (inlineFeedback != null) ...[
              SizedBox(height: s.space8),
              Semantics(
                liveRegion: true,
                child: Text(
                  inlineFeedback!,
                  style: textTheme.labelMedium?.copyWith(color: c.danger),
                ),
              ),
            ],
            if (expandSeats) ...[
              SizedBox(height: s.space12),
              Expanded(
                child: summary.selectedSeats.isEmpty
                    ? Center(
                        child: Text(
                          isVenueSoldOut
                              ? AppConstants.venueSoldOutMessage
                              : 'Tap any available seat on the map, or try '
                                    'Best seats together.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: c.inkMuted,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: summary.selectedSeats.length,
                        itemBuilder: (context, index) {
                          final seat = summary.selectedSeats[index];
                          final tierColor = SeatMapBuffers.colorForTier(
                            c,
                            seat.tier,
                          );
                          return Padding(
                            padding: EdgeInsets.only(bottom: s.space8),
                            child: Row(
                              children: [
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: tierColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const SizedBox(width: 10, height: 10),
                                ),
                                SizedBox(width: s.space8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        StageFormatters.seatShortLabel(
                                          seat.section,
                                          seat.row,
                                          seat.number,
                                        ),
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: c.inkPrimary,
                                        ),
                                      ),
                                      Text(
                                        seat.tier.label,
                                        style: textTheme.labelMedium?.copyWith(
                                          color: c.inkMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => onRemoveSeat(seat.id),
                                  tooltip: 'Remove seat ${seat.id}',
                                  icon: Icon(
                                    Icons.close,
                                    color: c.inkSecondary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
            if (!expandSeats && summary.selectedSeats.isNotEmpty) ...[
              SizedBox(height: s.space8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final seat in summary.selectedSeats) ...[
                      InputChip(
                        label: Text(
                          '${StageFormatters.sectionShortLabel(seat.section)} '
                          '${seat.row}-${seat.number}',
                        ),
                        onDeleted: () => onRemoveSeat(seat.id),
                      ),
                      SizedBox(width: s.space4),
                    ],
                  ],
                ),
              ),
            ],
            SizedBox(height: s.space12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isVenueSoldOut ? null : onBestSeats,
                    icon: const Icon(Icons.auto_awesome, size: 18),
                    label: const Text('Best together'),
                  ),
                ),
                SizedBox(width: s.space8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isVenueSoldOut ? null : onOpenSeatList,
                    icon: const Icon(Icons.list_alt, size: 18),
                    label: const Text('Seat list'),
                  ),
                ),
              ],
            ),
            SizedBox(height: s.space12),
            FilledButton(
              onPressed: summary.seatCount > 0 ? onCheckout : null,
              child: Text(
                summary.seatCount > 0
                    ? 'Checkout · ${StageFormatters.bdt(summary.totalBdt)}'
                    : 'Select seats to continue',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
