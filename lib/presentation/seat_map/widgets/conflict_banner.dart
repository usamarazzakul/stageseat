import 'package:flutter/material.dart';

import '../../../app/theme/stage_colors.dart';
import '../../../app/theme/stage_shapes.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/seat.dart';
import '../../../domain/venue.dart';

/// Grounded non-modal conflict dock announcing lost seat(s) with one-tap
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
        decoration: BoxDecoration(
          color: c.dangerSurface,
          border: Border(top: BorderSide(color: c.danger, width: 2.0)),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(s.space16, s.space12, s.space16, s.space12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Icon(Icons.error_outline, color: c.danger, size: 20),
                  ),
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
              Row(
                children: [
                  TextButton(
                    onPressed: onDismiss,
                    child: const Text('Dismiss'),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: onFindSimilar,
                    child: const Text('Find similar'),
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
