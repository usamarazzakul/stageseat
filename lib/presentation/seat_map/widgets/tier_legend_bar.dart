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

/// Fixed-height, uniform tier legend strip with monotonic luminance badges,
/// full-width single-line labels, tabular prices, and accessible filter button.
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

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s.space8),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final tier in Tier.values) ...[
              Expanded(
                child: _TierChip(
                  tier: tier,
                  priceBdt: venue.priceFor(tier),
                  availableCount: availability?.availableFor(tier) ?? 0,
                  selected: highlightedTier == tier,
                  onTap: () => onToggleTier(tier),
                ),
              ),
              SizedBox(width: s.space4),
            ],
            _AccessibleChip(
              selected: accessibleOnly,
              onTap: onToggleAccessible,
              color: c.info,
            ),
          ],
        ),
      ),
    );
  }
}

class _TierChip extends StatelessWidget {
  const _TierChip({
    required this.tier,
    required this.priceBdt,
    required this.availableCount,
    required this.selected,
    required this.onTap,
  });

  final Tier tier;
  final int priceBdt;
  final int availableCount;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    final soldOut = availableCount == 0;
    final tierColor = SeatMapBuffers.colorForTier(c, tier);
    final borderColor = selected
        ? c.accent
        : (soldOut ? c.lineDecorative : c.lineInteractive);

    return Semantics(
      button: true,
      selected: selected,
      enabled: !soldOut,
      label:
          '${tier.label}, ${StageFormatters.bdt(priceBdt)}, '
          '${soldOut ? 'Sold out' : '$availableCount left'}',
      child: InkWell(
        onTap: soldOut ? null : onTap,
        customBorder: s.innerShape(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppConstants.minTouchTarget,
          ),
          child: ExcludeSemantics(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: selected ? c.surfaceRaised : c.surfaceBase,
                shape: s.innerShape(
                  side: BorderSide(
                    color: borderColor,
                    width: selected ? 1.5 : 1.0,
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
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: soldOut ? c.seatSold : tierColor,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: Center(
                          child: Text(
                            tier.shortGlyph,
                            style: textTheme.labelMedium?.copyWith(
                              color: soldOut ? c.inkMuted : c.onTier,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: s.space4),
                    Text(
                      tier.label,
                      textAlign: TextAlign.center,
                      style: textTheme.labelMedium?.copyWith(
                        color: soldOut ? c.inkMuted : c.inkPrimary,
                        fontWeight: FontWeight.w600,
                        decoration: soldOut ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    Text(
                      soldOut
                          ? 'Sold out'
                          : StageFormatters.bdtCompact(priceBdt),
                      textAlign: TextAlign.center,
                      style: StageTypography.tabular(
                        textTheme.labelMedium?.copyWith(
                          color: soldOut ? c.inkMuted : c.inkSecondary,
                        ),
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

class _AccessibleChip extends StatelessWidget {
  const _AccessibleChip({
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
        customBorder: s.innerShape(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppConstants.minTouchTarget,
            minHeight: AppConstants.minTouchTarget,
          ),
          child: ExcludeSemantics(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: selected ? c.surfaceRaised : c.surfaceBase,
                shape: s.innerShape(
                  side: BorderSide(
                    color: selected ? color : c.lineInteractive,
                    width: selected ? 1.5 : 1.0,
                  ),
                ),
              ),
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: s.space8),
                  child: Icon(Icons.accessible, size: 22, color: color),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
