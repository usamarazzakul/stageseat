import 'package:flutter/material.dart';

import '../../../app/theme/stage_colors.dart';
import '../../../app/theme/stage_shapes.dart';
import '../../../app/theme/stage_typography.dart';
import '../../../core/constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/pricing.dart';
import '../../../domain/tier.dart';
import '../../../domain/venue.dart';
import '../seat_map_buffers.dart';

/// Unified arena pass-rail legend: one calm tonal bar with vertical hairlines
/// and colored pass-strip accents instead of competing boxed tiles.
final class TierLegendBar extends StatelessWidget {
  const TierLegendBar({
    required this.venue,
    required this.availability,
    required this.highlightedTier,
    required this.accessibleOnly,
    required this.onToggleTier,
    required this.onToggleAccessible,
    super.key,
  });

  final Venue venue;
  final TierAvailability? availability;
  final Tier? highlightedTier;
  final bool accessibleOnly;
  final ValueChanged<Tier> onToggleTier;
  final VoidCallback onToggleAccessible;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final hairline = StageShapes.hairlineWidth(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s.space12),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: c.surfaceBase,
          shape: s.innerShape(
            side: BorderSide(color: c.lineDecorative, width: hairline),
          ),
        ),
        child: ClipRSuperellipse(
          borderRadius: s.innerBorderRadius,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final tier in Tier.values) ...[
                  Expanded(
                    child: _TierSegment(
                      tier: tier,
                      priceBdt: venue.priceFor(tier),
                      availableCount: availability?.availableFor(tier) ?? 0,
                      selected: highlightedTier == tier,
                      dimmed:
                          highlightedTier != null && highlightedTier != tier,
                      onTap: () => onToggleTier(tier),
                    ),
                  ),
                  _VerticalHairline(color: c.lineDecorative, width: hairline),
                ],
                _AccessibleSegment(
                  selected: accessibleOnly,
                  onTap: onToggleAccessible,
                  color: c.info,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VerticalHairline extends StatelessWidget {
  const _VerticalHairline({required this.color, required this.width});

  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: color,
    child: SizedBox(width: width),
  );
}

class _TierSegment extends StatelessWidget {
  const _TierSegment({
    required this.tier,
    required this.priceBdt,
    required this.availableCount,
    required this.selected,
    required this.dimmed,
    required this.onTap,
  });

  final Tier tier;
  final int priceBdt;
  final int availableCount;
  final bool selected;
  final bool dimmed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    final soldOut = availableCount == 0;
    final tierColor = SeatMapBuffers.colorForTier(c, tier);
    final labelColor = soldOut
        ? c.inkMuted
        : (dimmed ? c.inkMuted : c.inkPrimary);
    final priceColor = soldOut
        ? c.inkMuted
        : (selected ? c.inkPrimary : c.inkSecondary);

    return Semantics(
      button: true,
      selected: selected,
      enabled: !soldOut,
      label:
          '${tier.label}, ${StageFormatters.bdt(priceBdt)}, '
          '${soldOut ? 'Sold out' : '$availableCount left'}',
      child: InkWell(
        onTap: soldOut ? null : onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppConstants.minTouchTarget,
          ),
          child: ExcludeSemantics(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: selected ? c.surfaceRaised : c.surfaceBase,
                border: Border(
                  top: BorderSide(
                    color: soldOut
                        ? c.seatSold
                        : (selected ? tierColor : tierColor),
                    width: selected ? 3.5 : 2.0,
                  ),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: s.space4,
                  vertical: s.space8,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      tier.label,
                      textAlign: TextAlign.center,
                      style: textTheme.labelMedium?.copyWith(
                        color: labelColor,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w600,
                        decoration: soldOut ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    SizedBox(height: s.space4 / 2),
                    Text(
                      soldOut
                          ? 'Out'
                          : StageFormatters.bdtCompact(priceBdt),
                      textAlign: TextAlign.center,
                      style: StageTypography.tabular(
                        textTheme.labelMedium?.copyWith(color: priceColor),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccessibleSegment extends StatelessWidget {
  const _AccessibleSegment({
    required this.selected,
    required this.onTap,
    required this.color,
  });

  final bool selected;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);

    return Semantics(
      button: true,
      selected: selected,
      label: 'Filter accessible seats',
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppConstants.minTouchTarget,
            minHeight: AppConstants.minTouchTarget,
          ),
          child: ExcludeSemantics(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: selected ? c.surfaceRaised : c.surfaceBase,
                border: Border(
                  top: BorderSide(
                    color: selected ? color : Colors.transparent,
                    width: 3.5,
                  ),
                ),
              ),
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: s.space8),
                  child: Icon(
                    Icons.accessible_rounded,
                    size: 20,
                    color: selected ? color : c.inkSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
