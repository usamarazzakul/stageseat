import '../core/result.dart';
import 'seat_status.dart';
import 'venue.dart';

/// Outcome of toggling one seat against current availability and order limit.
sealed class SelectionToggleOutcome {
  const SelectionToggleOutcome();
}

final class SeatAdded extends SelectionToggleOutcome {
  const SeatAdded(this.nextIds, this.seatId);
  final List<String> nextIds;
  final String seatId;
}

final class SeatRemoved extends SelectionToggleOutcome {
  const SeatRemoved(this.nextIds, this.seatId);
  final List<String> nextIds;
  final String seatId;
}

final class SeatToggleRejected extends SelectionToggleOutcome {
  const SeatToggleRejected(this.failure);
  final Failure failure;
}

/// Pure selection rules reading max seats from [Venue.meta.maxSeatsPerOrder].
abstract final class SelectionRules {
  static SelectionToggleOutcome toggle({
    required Venue venue,
    required List<String> currentIds,
    required String seatId,
    required SeatStatus liveStatus,
  }) {
    if (currentIds.contains(seatId)) {
      return SeatRemoved(
        List.unmodifiable(currentIds.where((id) => id != seatId)),
        seatId,
      );
    }

    if (liveStatus == SeatStatus.sold) {
      return const SeatToggleRejected(Failure.seatTaken);
    }
    if (liveStatus == SeatStatus.blocked) {
      return const SeatToggleRejected(Failure.seatBlocked);
    }

    final seat = venue.seatById(seatId);
    if (seat == null) {
      return const SeatToggleRejected(Failure.seatBlocked);
    }

    if (currentIds.length >= venue.meta.maxSeatsPerOrder) {
      return const SeatToggleRejected(Failure.limitReached);
    }

    return SeatAdded(List.unmodifiable([...currentIds, seatId]), seatId);
  }

  /// Splits current selection into still-valid seats and newly lost seats.
  static ({List<String> kept, List<String> lost}) reconcileSold({
    required List<String> currentIds,
    required Set<String> soldIds,
  }) {
    final kept = <String>[];
    final lost = <String>[];
    for (final id in currentIds) {
      if (soldIds.contains(id)) {
        lost.add(id);
      } else {
        kept.add(id);
      }
    }
    return (kept: List.unmodifiable(kept), lost: List.unmodifiable(lost));
  }
}
