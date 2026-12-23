import 'package:flutter/material.dart';

import '../../../app/theme/stage_colors.dart';
import '../../../app/theme/stage_motion.dart';
import '../../../app/theme/stage_shapes.dart';
import '../../../app/theme/stage_typography.dart';
import '../../../core/constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/pricing.dart';
import '../../seat_map/seat_map_buffers.dart';

/// Refined StageSeat order dock with a bespoke ticket-slot capacity meter
/// (`● ● ○ ○ ○ ○`), quiet tonal helper actions (no boxed button clutter),
/// and a grounded top hairline on compact widths.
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
    final hairline = StageShapes.hairlineWidth(context);
    final hasSelection = summary.seatCount > 0;

    return DecoratedBox(
      decoration: expandSeats
          ? ShapeDecoration(
              color: c.surfaceBase,
              shape: s.cardShape(
                side: BorderSide(color: c.lineDecorative, width: hairline),
              ),
            )
          : BoxDecoration(
              color: c.surfaceBase,
              border: Border(
                top: BorderSide(color: c.lineDecorative, width: hairline),
              ),
            ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          s.space16,
          s.space16,
          s.space16,
          expandSeats ? s.space16 : s.space12,
        ),
        child: Column(
          mainAxisSize: expandSeats ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SeatCapacityDots(
                        filled: summary.seatCount,
                        total: maxSeats,
                      ),
                      SizedBox(height: s.space4),
                      Text(
                        hasSelection
                            ? '${summary.seatCount} of $maxSeats seats'
                            : 'Pick up to $maxSeats seats',
                        style: StageTypography.tabular(
                          textTheme.labelMedium?.copyWith(color: c.inkSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedSwitcher(
                  duration: dur,
                  child: Text(
                    StageFormatters.bdt(summary.totalBdt),
                    key: ValueKey<int>(summary.totalBdt),
                    style: StageTypography.tabular(
                      textTheme.headlineSmall?.copyWith(
                        color: hasSelection ? c.inkPrimary : c.inkMuted,
                      ),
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
              SizedBox(height: s.space16),
              Expanded(
                child: summary.selectedSeats.isEmpty
                    ? Center(
                        child: Text(
                          isVenueSoldOut
                              ? AppConstants.venueSoldOutMessage
                              : 'Tap seats on the map, or use Find together.',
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
                                    Icons.close_rounded,
                                    color: c.inkSecondary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ] else if (hasSelection) ...[
              SizedBox(height: s.space8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final seat in summary.selectedSeats) ...[
                      _SelectedPassChip(
                        label:
                            '${StageFormatters.sectionShortLabel(seat.section)} '
                            '${seat.row}-${seat.number}',
                        dotColor: SeatMapBuffers.colorForTier(c, seat.tier),
                        onRemove: () => onRemoveSeat(seat.id),
                      ),
                      SizedBox(width: s.space8),
                    ],
                  ],
                ),
              ),
            ],
            SizedBox(height: s.space12),
            DecoratedBox(
              decoration: ShapeDecoration(
                color: c.surfaceRaised,
                shape: s.innerShape(),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      child: _QuietDockAction(
                        icon: Icons.groups_outlined,
                        label: 'Find together',
                        onPressed: isVenueSoldOut ? null : onBestSeats,
                      ),
                    ),
                    ColoredBox(
                      color: c.lineDecorative,
                      child: SizedBox(width: hairline, height: 24),
                    ),
                    Expanded(
                      child: _QuietDockAction(
                        icon: Icons.view_list_outlined,
                        label: 'List view',
                        onPressed: isVenueSoldOut ? null : onOpenSeatList,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: s.space12),
            FilledButton(
              onPressed: hasSelection ? onCheckout : null,
              child: Text(
                hasSelection
                    ? 'Checkout · ${summary.seatCount} '
                          '${summary.seatCount == 1 ? 'seat' : 'seats'}'
                    : 'Tap seats on map',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeatCapacityDots extends StatelessWidget {
  const _SeatCapacityDots({required this.filled, required this.total});

  final int filled;
  final int total;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < total; i++) ...[
            DecoratedBox(
              decoration: BoxDecoration(
                color: i < filled ? c.accent : Colors.transparent,
                border: Border.all(
                  color: i < filled ? c.accent : c.lineInteractive,
                  width: 1.5,
                ),
                borderRadius: s.pillBorderRadius,
              ),
              child: SizedBox(width: i < filled ? 16 : 8, height: 8),
            ),
            if (i < total - 1) SizedBox(width: s.space4),
          ],
        ],
      ),
    );
  }
}

class _QuietDockAction extends StatelessWidget {
  const _QuietDockAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    final fg = onPressed == null ? c.inkMuted : c.inkPrimary;
    return InkWell(
      onTap: onPressed,
      customBorder: s.innerShape(),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppConstants.minTouchTarget),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ExcludeSemantics(child: Icon(icon, size: 18, color: fg)),
            SizedBox(width: s.space8),
            Text(
              label,
              style: textTheme.labelMedium?.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectedPassChip extends StatelessWidget {
  const _SelectedPassChip({
    required this.label,
    required this.dotColor,
    required this.onRemove,
  });

  final String label;
  final Color dotColor;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: 'Remove $label',
      child: InkWell(
        onTap: onRemove,
        customBorder: const StadiumBorder(),
        child: ExcludeSemantics(
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: c.surfaceRaised,
              shape: StadiumBorder(side: BorderSide(color: c.lineDecorative)),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(s.space8, s.space4, s.space8, s.space4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox(width: 8, height: 8),
                  ),
                  SizedBox(width: s.space4),
                  Text(
                    label,
                    style: StageTypography.tabular(
                      textTheme.labelMedium?.copyWith(color: c.inkPrimary),
                    ),
                  ),
                  SizedBox(width: s.space4),
                  Icon(Icons.close_rounded, size: 14, color: c.inkMuted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
