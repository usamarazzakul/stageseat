import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/stage_colors.dart';
import '../../../app/theme/stage_shapes.dart';
import '../../../app/theme/stage_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/venue_status_store.dart';
import '../../../domain/seat_status.dart';
import '../../../domain/tier.dart';
import '../../../domain/venue.dart';
import '../../state/selection_notifier.dart';
import '../../state/venue_providers.dart';

/// Accessible list-based seat picker backed directly by Riverpod selection and
/// live availability so screen-reader and keyboard users never need the canvas.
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
        child: Padding(
          padding: EdgeInsets.fromLTRB(s.space16, s.space16, s.space16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Pick seats from list',
                      style: textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close seat list',
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              SizedBox(height: s.space8),
              Wrap(
                spacing: s.space8,
                runSpacing: s.space8,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _tierFilter == null,
                    onSelected: (_) => setState(() => _tierFilter = null),
                  ),
                  for (final t in Tier.values)
                    ChoiceChip(
                      label: Text(t.label),
                      selected: _tierFilter == t,
                      onSelected: (_) => setState(() => _tierFilter = t),
                    ),
                  FilterChip(
                    label: const Text('Accessible'),
                    selected: _accessibleOnly,
                    onSelected: (v) => setState(() => _accessibleOnly = v),
                  ),
                ],
              ),
              SizedBox(height: s.space12),
              Expanded(
                child: availableSeats.isEmpty
                    ? Center(
                        child: Text(
                          'No matching available seats.',
                          style: textTheme.bodyMedium?.copyWith(color: c.inkMuted),
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.only(bottom: s.space24),
                        itemCount: availableSeats.length,
                        itemBuilder: (context, i) {
                          final seat = availableSeats[i];
                          final selected = selectedIds.contains(seat.id);
                          final price = StageFormatters.bdt(
                            widget.venue.priceFor(seat.tier),
                          );
                          return ListTile(
                            onTap: () => widget.onToggleSeat(seat.id),
                            leading: Icon(
                              selected
                                  ? Icons.check_circle
                                  : Icons.circle_outlined,
                              color: selected ? c.accent : c.inkSecondary,
                            ),
                            title: Text(
                              StageFormatters.seatShortLabel(
                                seat.section,
                                seat.row,
                                seat.number,
                              ),
                              style: textTheme.bodyMedium?.copyWith(
                                color: c.inkPrimary,
                              ),
                            ),
                            subtitle: Text(
                              '${seat.tier.label} · $price'
                              '${seat.accessible ? ' · Accessible' : ''}',
                              style: StageTypography.tabular(
                                textTheme.labelMedium?.copyWith(
                                  color: c.inkSecondary,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
