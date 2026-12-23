import 'package:flutter/material.dart';

import '../../../app/theme/stage_colors.dart';
import '../../../app/theme/stage_shapes.dart';
import '../../../app/theme/stage_typography.dart';
import '../../../core/constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/seat_finder.dart';
import '../../../domain/tier.dart';
import '../../../domain/venue.dart';
import '../seat_map_buffers.dart';

/// Grounded bottom dock shown while previewing ghost seats from
/// Best Seats Together or Find Similar. Matches SelectionSummaryPanel chrome.
final class PreviewActionBar extends StatelessWidget {
  const PreviewActionBar({
    required this.venue,
    required this.label,
    required this.suggestions,
    required this.activeIndex,
    required this.onNext,
    required this.onAccept,
    required this.onCancel,
    super.key,
  });

  final Venue venue;
  final String label;
  final List<SeatSuggestion> suggestions;
  final int activeIndex;
  final VoidCallback onNext;
  final ValueChanged<SeatSuggestion> onAccept;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    final hairline = StageShapes.hairlineWidth(context);
    final active = suggestions[activeIndex.clamp(0, suggestions.length - 1)];
    final total = active.seats.length * venue.priceFor(active.tier);
    final deltaNote = active.isSameTier
        ? ''
        : ' · ${StageFormatters.bdtDelta(active.priceDeltaBdt)}';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surfaceBase,
        border: Border(
          top: BorderSide(color: c.accent, width: 2.0),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(s.space16, s.space12, s.space16, s.space12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$label · Option ${activeIndex + 1} of ${suggestions.length}',
                        style: StageTypography.tabular(
                          textTheme.labelMedium?.copyWith(color: c.inkMuted),
                        ),
                      ),
                      SizedBox(height: s.space4 / 2),
                      Text(
                        '${StageFormatters.sectionDisplayName(active.section)}, '
                        'Row ${active.row} · ${active.tier.label}$deltaNote',
                        style: textTheme.titleMedium?.copyWith(
                          color: c.inkPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: s.space8),
                Text(
                  StageFormatters.bdt(total),
                  style: StageTypography.tabular(
                    textTheme.titleMedium?.copyWith(color: c.accentText),
                  ),
                ),
              ],
            ),
            SizedBox(height: s.space12),
            Row(
              children: [
                TextButton(
                  onPressed: onCancel,
                  child: const Text('Cancel'),
                ),
                if (suggestions.length > 1) ...[
                  SizedBox(
                    height: 20,
                    child: VerticalDivider(
                      width: hairline,
                      color: c.lineDecorative,
                    ),
                  ),
                  TextButton(
                    onPressed: onNext,
                    child: const Text('Next'),
                  ),
                ],
                const Spacer(),
                FilledButton(
                  onPressed: () => onAccept(active),
                  child: Text(
                    active.seats.length == 1
                        ? 'Select seat'
                        : 'Select ${active.seats.length}',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Refined bottom sheet for Best Seats Together with a segmented party-size
/// strip and open tier selector pills matching TierLegendBar.
final class BestSeatsSheet extends StatefulWidget {
  const BestSeatsSheet({
    required this.venue,
    required this.onFind,
    super.key,
  });

  final Venue venue;
  final void Function({
    required int partySize,
    required Tier? preferredTier,
    required bool accessibleOnly,
  })
  onFind;

  @override
  State<BestSeatsSheet> createState() => _BestSeatsSheetState();
}

class _BestSeatsSheetState extends State<BestSeatsSheet> {
  int _partySize = 2;
  Tier? _preferredTier;
  bool _accessibleOnly = false;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    final hairline = StageShapes.hairlineWidth(context);
    final maxSeats = widget.venue.meta.maxSeatsPerOrder;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(s.space24, s.space12, s.space24, s.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.lineInteractive,
                  borderRadius: s.pillBorderRadius,
                ),
                child: const SizedBox(width: 36, height: 4),
              ),
            ),
            SizedBox(height: s.space20),
            Text('Best seats together', style: textTheme.headlineSmall),
            SizedBox(height: s.space4),
            Text(
              'Consecutive seats in the same row, closest to the stage.',
              style: textTheme.bodyMedium?.copyWith(color: c.inkSecondary),
            ),
            SizedBox(height: s.space24),
            Text(
              'Party size',
              style: textTheme.labelMedium?.copyWith(color: c.inkMuted),
            ),
            SizedBox(height: s.space8),
            DecoratedBox(
              decoration: ShapeDecoration(
                color: c.surfaceRaised,
                shape: s.innerShape(),
              ),
              child: Padding(
                padding: EdgeInsets.all(s.space4),
                child: Row(
                  children: [
                    for (var n = 1; n <= maxSeats; n++)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: _partySize == n,
                          label: '$n ${n == 1 ? 'seat' : 'seats'}',
                          child: InkWell(
                            onTap: () => setState(() => _partySize = n),
                            customBorder: s.chipBorderRadius == s.innerBorderRadius
                                ? s.innerShape()
                                : RoundedSuperellipseBorder(
                                    borderRadius: s.chipBorderRadius,
                                  ),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: AppConstants.minTouchTarget - 4,
                              ),
                              child: ExcludeSemantics(
                                child: DecoratedBox(
                                  decoration: ShapeDecoration(
                                    color: _partySize == n
                                        ? c.accent
                                        : Colors.transparent,
                                    shape: RoundedSuperellipseBorder(
                                      borderRadius: s.chipBorderRadius,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '$n',
                                      style: StageTypography.tabular(
                                        textTheme.titleMedium?.copyWith(
                                          color: _partySize == n
                                              ? c.onAccent
                                              : c.inkPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(height: s.space24),
            Text(
              'Tier preference',
              style: textTheme.labelMedium?.copyWith(color: c.inkMuted),
            ),
            SizedBox(height: s.space8),
            Divider(height: hairline, color: c.lineDecorative),
            _TierOptionRow(
              label: 'Any tier',
              priceText: 'Best available',
              selected: _preferredTier == null,
              dotColor: c.inkSecondary,
              onTap: () => setState(() => _preferredTier = null),
            ),
            for (final t in Tier.values) ...[
              Divider(height: hairline, color: c.lineDecorative),
              _TierOptionRow(
                label: t.label,
                priceText: StageFormatters.bdt(widget.venue.priceFor(t)),
                selected: _preferredTier == t,
                dotColor: SeatMapBuffers.colorForTier(c, t),
                onTap: () => setState(() => _preferredTier = t),
              ),
            ],
            Divider(height: hairline, color: c.lineDecorative),
            SizedBox(height: s.space8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                'Accessible seats only',
                style: textTheme.bodyMedium?.copyWith(color: c.inkPrimary),
              ),
              value: _accessibleOnly,
              onChanged: (v) => setState(() => _accessibleOnly = v),
            ),
            SizedBox(height: s.space16),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
                widget.onFind(
                  partySize: _partySize,
                  preferredTier: _preferredTier,
                  accessibleOnly: _accessibleOnly,
                );
              },
              child: Text(
                'Find $_partySize ${_partySize == 1 ? 'seat' : 'seats'}',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TierOptionRow extends StatelessWidget {
  const _TierOptionRow({
    required this.label,
    required this.priceText,
    required this.selected,
    required this.dotColor,
    required this.onTap,
  });

  final String label;
  final String priceText;
  final bool selected;
  final Color dotColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppConstants.minTouchTarget),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: s.space8),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
                child: const SizedBox(width: 8, height: 8),
              ),
              SizedBox(width: s.space12),
              Expanded(
                child: Text(
                  label,
                  style: textTheme.bodyMedium?.copyWith(
                    color: c.inkPrimary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              Text(
                priceText,
                style: StageTypography.tabular(
                  textTheme.labelMedium?.copyWith(color: c.inkMuted),
                ),
              ),
              SizedBox(width: s.space12),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: selected ? c.accent : c.lineInteractive,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
