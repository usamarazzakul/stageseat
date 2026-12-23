import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/stage_colors.dart';
import '../../../app/theme/stage_shapes.dart';
import '../../../app/theme/stage_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/seat_status.dart';
import '../../../domain/tier.dart';
import '../../../domain/venue.dart';
import '../../../data/venue_status_store.dart';
import '../../state/selection_notifier.dart';
import '../../state/venue_providers.dart';
import '../seat_map_buffers.dart';

/// Clean hairline-divided accessible list seat picker matching TierLegendBar.
final class AccessibleSeatPickerSheet extends ConsumerStatefulWidget {
  const AccessibleSeatPickerSheet({
    required this.venue,
    required this.store,
    required this.onToggleSeat,
    super.key,
  });

  final Venue venue;
  final VenueStatusStore store;
  final ValueChanged<String> onToggleSeat;

  @override
  ConsumerState<AccessibleSeatPickerSheet> createState() =>
      _AccessibleSeatPickerSheetState();
}

class _AccessibleSeatPickerSheetState
    extends ConsumerState<AccessibleSeatPickerSheet> {
  Tier? _tierFilter;
  bool _accessibleOnly = false;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    final hairline = StageShapes.hairlineWidth(context);
    final selectedIds = ref.watch(
      selectionProvider.select((st) => st.selectedIds),
    );
    ref.watch(statusRevisionProvider);

    final availableSeats = [
      for (final seat in widget.venue.seats)
        if ((widget.store.statusOf(seat.index) == SeatStatus.available ||
                selectedIds.contains(seat.id)) &&
            (_tierFilter == null || seat.tier == _tierFilter) &&
            (!_accessibleOnly || seat.accessible))
          seat,
    ];

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.78,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: s.space12),
            Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.lineInteractive,
                  borderRadius: s.pillBorderRadius,
                ),
                child: const SizedBox(width: 36, height: 4),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(s.space20, s.space12, s.space8, s.space8),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Seat list', style: textTheme.headlineSmall),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close seat list',
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.fromLTRB(s.space16, 0, s.space16, s.space12),
              child: Row(
                children: [
                  _FilterPill(
                    label: 'All',
                    selected: _tierFilter == null,
                    ringColor: c.accent,
                    onTap: () => setState(() => _tierFilter = null),
                  ),
                  for (final t in Tier.values) ...[
                    SizedBox(width: s.space4),
                    _FilterPill(
                      label: t.label,
                      selected: _tierFilter == t,
                      ringColor: SeatMapBuffers.colorForTier(c, t),
                      onTap: () => setState(() => _tierFilter = t),
                    ),
                  ],
                  SizedBox(width: s.space4),
                  _FilterPill(
                    label: 'Accessible',
                    selected: _accessibleOnly,
                    ringColor: c.info,
                    onTap: () => setState(() => _accessibleOnly = !_accessibleOnly),
                  ),
                ],
              ),
            ),
            Divider(height: hairline, color: c.lineDecorative),
            Expanded(
              child: availableSeats.isEmpty
                  ? Center(
                      child: Text(
                        'No matching available seats.',
                        style: textTheme.bodyMedium?.copyWith(color: c.inkMuted),
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.only(bottom: s.space24),
                      itemCount: availableSeats.length,
                      separatorBuilder: (_, _) => Divider(
                        height: hairline,
                        indent: s.space20,
                        endIndent: s.space20,
                        color: c.lineDecorative,
                      ),
                      itemBuilder: (context, i) {
                        final seat = availableSeats[i];
                        final selected = selectedIds.contains(seat.id);
                        final price = StageFormatters.bdt(
                          widget.venue.priceFor(seat.tier),
                        );
                        return InkWell(
                          onTap: () => widget.onToggleSeat(seat.id),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: s.space20,
                              vertical: s.space12,
                            ),
                            child: Row(
                              children: [
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: SeatMapBuffers.colorForTier(
                                      c,
                                      seat.tier,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const SizedBox(width: 8, height: 8),
                                ),
                                SizedBox(width: s.space12),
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
                                        '${seat.tier.label} · $price'
                                        '${seat.accessible ? ' · Accessible' : ''}',
                                        style: StageTypography.tabular(
                                          textTheme.labelMedium?.copyWith(
                                            color: c.inkMuted,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  selected
                                      ? Icons.check_circle_rounded
                                      : Icons.circle_outlined,
                                  color: selected ? c.accent : c.lineInteractive,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.ringColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color ringColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      customBorder: const StadiumBorder(),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: selected ? c.surfaceRaised : Colors.transparent,
          shape: StadiumBorder(
            side: selected
                ? BorderSide(color: ringColor, width: 1.25)
                : BorderSide.none,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: s.space12,
            vertical: s.space8,
          ),
          child: Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: selected ? c.inkPrimary : c.inkMuted,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
