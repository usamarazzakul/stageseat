import 'package:flutter/material.dart';

import '../../../app/theme/stage_colors.dart';
import '../../../app/theme/stage_shapes.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/seat.dart';
import '../../../domain/venue.dart';

/// Non-modal grouped conflict banner announcing lost seat(s) with one-tap
/// recovery. Uses [liveRegion] so screen readers announce loss immediately.
final class ConflictBanner extends StatelessWidget {
  const ConflictBanner({
    required this.venue,
    required this.lostSeats,
    required this.remainingCount,
    required this.onFindSimilar,
    required this.onDismiss,
    super.key,
  });

  final Venue venue;
  final List<Seat> lostSeats;
  final int remainingCount;
  final VoidCallback onFindSimilar;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    final message = _buildMessage();

    return Semantics(
      liveRegion: true,
      container: true,
      label: message,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: c.dangerSurface,
          shape: s.cardShape(side: BorderSide(color: c.danger, width: 1.5)),
        ),
        child: Padding(
          padding: EdgeInsets.all(s.space16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.error_outline, color: c.danger, size: 22),
                  SizedBox(width: s.space8),
                  Expanded(
                    child: Text(
                      message,
                      style: textTheme.bodyMedium?.copyWith(
                        color: c.inkPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: s.space12),
              Wrap(
                spacing: s.space8,
                runSpacing: s.space8,
                children: [
                  FilledButton(
                    onPressed: onFindSimilar,
                    child: const Text('Find similar'),
                  ),
                  TextButton(
                    onPressed: onDismiss,
                    child: const Text('Dismiss'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _buildMessage() {
    if (lostSeats.length == 1) {
      final seat = lostSeats.first;
      final section = StageFormatters.sectionDisplayName(seat.section);
      final price = StageFormatters.bdt(venue.priceFor(seat.tier));
      return 'Row ${seat.row}, Seat ${seat.number} in $section '
          '(${seat.tier.label}, $price) was just taken. '
          'You still have $remainingCount '
          '${remainingCount == 1 ? 'seat' : 'seats'}.';
    }
    final labels = lostSeats
        .map((s) => '${s.row}-${s.number}')
        .take(4)
        .join(', ');
    final extra = lostSeats.length > 4 ? ' +${lostSeats.length - 4} more' : '';
    return '${lostSeats.length} of your seats ($labels$extra) were just taken. '
        'You still have $remainingCount '
        '${remainingCount == 1 ? 'seat' : 'seats'}.';
  }
}
