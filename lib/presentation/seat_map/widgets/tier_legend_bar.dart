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

/// Clean, open typographic tier legend directly on the dark canvas.
/// Unselected items sit borderless with zero box clutter; only the active
/// filter elevates into a crisp tinted pill.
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

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: c.lineDecorative, width: hairline),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(s.space12, s.space4, s.space8, s.space8),
        child: Row(
          children: [
            for (final tier in Tier.values) ...[
              Expanded(
                child: _TierItem(
                  tier: tier,
                  priceBdt: venue.priceFor(tier),
                  availableCount: availability?.availableFor(tier) ?? 0,
                  selected: highlightedTier == tier,
                  dimmed: highlightedTier != null && highlightedTier != tier,
                  onTap: () => onToggleTier(tier),
                ),
              ),
              SizedBox(width: s.space4),
            ],
            _AccessibleToggle(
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

class _TierItem extends StatelessWidget {
  const _TierItem({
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
                color: selected ? c.surfaceRaised : Colors.transparent,
                shape: s.innerShape(
                  side: selected
                      ? BorderSide(color: tierColor, width: 1.25)
                      : BorderSide.none,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: s.space4,
                  vertical: s.space8,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      tier.label,
                      textAlign: TextAlign.center,
                      style: textTheme.labelMedium?.copyWith(
                        color: soldOut || dimmed ? c.inkMuted : c.inkPrimary,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        decoration: soldOut ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    SizedBox(height: s.space4 / 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: soldOut
                                ? c.seatSold
                                : (dimmed ? c.lineInteractive : tierColor),
                            shape: BoxShape.circle,
                          ),
                          child: const SizedBox(width: 7, height: 7),
                        ),
                        SizedBox(width: s.space4),
                        Text(
                          soldOut
                              ? 'Out'
                              : StageFormatters.bdtCompact(priceBdt),
                          style: StageTypography.tabular(
                            textTheme.labelMedium?.copyWith(
                              color: selected ? c.inkPrimary : c.inkMuted,
                            ),
                          ),
                        ),
                      ],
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

class _AccessibleToggle extends StatelessWidget {
  const _AccessibleToggle({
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
    return Semantics(
      button: true,
      selected: selected,
      label: 'Filter accessible seats',
      child: IconButton(
        onPressed: onTap,
        tooltip: 'Accessible seats',
        style: IconButton.styleFrom(
          backgroundColor: selected ? c.surfaceRaised : Colors.transparent,
          foregroundColor: selected ? color : c.inkSecondary,
          side: selected
              ? BorderSide(color: color, width: 1.25)
              : BorderSide.none,
          minimumSize: const Size(
            AppConstants.minTouchTarget,
            AppConstants.minTouchTarget,
          ),
          shape: const CircleBorder(),
        ),
        icon: const Icon(Icons.accessible_rounded, size: 20),
      ),
    );
  }
}
