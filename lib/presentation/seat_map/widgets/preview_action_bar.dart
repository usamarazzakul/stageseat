import 'package:flutter/material.dart';

import '../../../app/theme/stage_colors.dart';
import '../../../app/theme/stage_shapes.dart';
import '../../../app/theme/stage_typography.dart';
import '../../../core/constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/seat_finder.dart';
import '../../../domain/tier.dart';
import '../../../domain/venue.dart';

/// Floating confirmation pill displayed when previewing ghost seats from
/// Best Seats Together or Find Similar.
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
    final active = suggestions[activeIndex.clamp(0, suggestions.length - 1)];
    final total = active.seats.length * venue.priceFor(active.tier);
    final deltaNote = active.isSameTier
        ? ''
        : ' (${StageFormatters.bdtDelta(active.priceDeltaBdt)})';

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.surfaceRaised,
        shape: s.cardShape(side: BorderSide(color: c.accent, width: 1.5)),
      ),
      child: Padding(
        padding: EdgeInsets.all(s.space16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '$label · Option ${activeIndex + 1} of ${suggestions.length}',
              style: StageTypography.tabular(
                textTheme.labelMedium?.copyWith(color: c.accentText),
              ),
            ),
            SizedBox(height: s.space4),
            Text(
              '${StageFormatters.sectionDisplayName(active.section)}, '
              'Row ${active.row} · ${active.tier.label}$deltaNote · '
              '${StageFormatters.bdt(total)}',
              style: StageTypography.tabular(
                textTheme.titleMedium?.copyWith(color: c.inkPrimary),
              ),
            ),
            SizedBox(height: s.space12),
            Wrap(
              spacing: s.space8,
              runSpacing: s.space8,
              children: [
                FilledButton(
                  onPressed: () => onAccept(active),
                  child: Text(
                    active.seats.length == 1
                        ? 'Select seat'
                        : 'Select ${active.seats.length} seats',
                  ),
                ),
                if (suggestions.length > 1)
                  OutlinedButton(
                    onPressed: onNext,
                    child: const Text('Next option'),
                  ),
                TextButton(
                  onPressed: onCancel,
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Signature Moment sheet: asks party size (1..max) and optional tier preference
/// then previews the best contiguous seats closest to stage center.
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
    final maxSeats = widget.venue.meta.maxSeatsPerOrder;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(s.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Best seats together', style: textTheme.headlineSmall),
            SizedBox(height: s.space8),
            Text(
              'Finds consecutive seats in the same row, closest to the stage.',
              style: textTheme.bodyMedium,
            ),
            SizedBox(height: s.space20),
            Text('Party size', style: textTheme.titleMedium),
            SizedBox(height: s.space8),
            Row(
              children: [
                for (var n = 1; n <= maxSeats; n++) ...[
                  Expanded(
                    child: ChoiceChip(
                      showCheckmark: false,
                      label: Center(child: Text('$n')),
                      selected: _partySize == n,
                      onSelected: (_) => setState(() => _partySize = n),
                    ),
                  ),
                  if (n < maxSeats) SizedBox(width: s.space4),
                ],
              ],
            ),
            SizedBox(height: s.space16),
            Text('Preferred tier (optional)', style: textTheme.titleMedium),
            SizedBox(height: s.space8),
            Wrap(
              spacing: s.space8,
              runSpacing: s.space8,
              children: [
                ChoiceChip(
                  showCheckmark: false,
                  label: const Text('Any tier'),
                  selected: _preferredTier == null,
                  onSelected: (_) => setState(() => _preferredTier = null),
                ),
                for (final t in Tier.values)
                  ChoiceChip(
                    showCheckmark: false,
                    label: Text(
                      '${t.label} · ${StageFormatters.bdtCompact(widget.venue.priceFor(t))}',
                    ),
                    selected: _preferredTier == t,
                    onSelected: (_) => setState(() => _preferredTier = t),
                  ),
              ],
            ),
            SizedBox(height: s.space12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Accessible seats only'),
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
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppConstants.minTouchTarget - 20,
                ),
                child: Center(
                  child: Text(
                    'Find $_partySize ${_partySize == 1 ? 'seat' : 'seats'}',
                    style: textTheme.titleMedium?.copyWith(color: c.onAccent),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
