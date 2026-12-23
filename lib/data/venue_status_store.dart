import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../core/result.dart';
import '../domain/seat_status.dart';
import '../domain/venue.dart';

/// Event emitted when a seat transitions from available to sold.
final class SeatSoldEvent {
  const SeatSoldEvent({
    required this.seatId,
    required this.seatIndex,
    required this.soldAt,
    required this.byUser,
  });

  final String seatId;
  final int seatIndex;
  final DateTime soldAt;
  final bool byUser;
}

/// Single source of truth and single write path for live seat statuses.
/// Holds compact [Uint8List] statuses and an O(1) swap-remove available pool.
final class VenueStatusStore {
  VenueStatusStore(this.venue)
    : _statuses = Uint8List(venue.seats.length),
      _poolPos = Int32List(venue.seats.length) {
    _poolPos.fillRange(0, _poolPos.length, -1);
    for (final seat in venue.seats) {
      final code = seat.initialStatus.code;
      _statuses[seat.index] = code;
      if (code == SeatStatus.available.code) {
        _poolPos[seat.index] = _availablePool.length;
        _availablePool.add(seat.index);
      }
    }
  }

  final Venue venue;
  final Uint8List _statuses;
  final List<int> _availablePool = <int>[];
  final Int32List _poolPos;

  /// Incremented on every committed status change; drives the static painter.
  final ValueNotifier<int> statusRevision = ValueNotifier<int>(0);
  final StreamController<SeatSoldEvent> _soldController =
      StreamController<SeatSoldEvent>.broadcast();

  Stream<SeatSoldEvent> get soldEvents => _soldController.stream;
  int get availableCount => _availablePool.length;
  bool get isSoldOut => _availablePool.isEmpty;

  int statusCodeOf(int seatIndex) => _statuses[seatIndex];
  SeatStatus statusOf(int seatIndex) =>
      SeatStatus.fromCode(_statuses[seatIndex]);

  SeatStatus statusOfId(String seatId) {
    final idx = venue.seatIndexById[seatId];
    if (idx == null) return SeatStatus.blocked;
    return statusOf(idx);
  }

  /// Marks [seatIndex] sold if currently available. Never touches blocked seats.
  bool sellSeat(int seatIndex, DateTime now, {bool byUser = false}) {
    if (seatIndex < 0 || seatIndex >= _statuses.length) return false;
    if (_statuses[seatIndex] != SeatStatus.available.code) return false;
    _markSoldUnchecked(seatIndex);
    statusRevision.value++;
    final seat = venue.seats[seatIndex];
    _soldController.add(
      SeatSoldEvent(
        seatId: seat.id,
        seatIndex: seatIndex,
        soldAt: now,
        byUser: byUser,
      ),
    );
    return true;
  }

  /// Picks one random available seat in O(1) via swap-remove.
  SeatSoldEvent? sellRandomAvailable(math.Random random, DateTime now) {
    if (_availablePool.isEmpty) return null;
    final poolIdx = random.nextInt(_availablePool.length);
    final seatIndex = _availablePool[poolIdx];
    if (!sellSeat(seatIndex, now)) return null;
    return SeatSoldEvent(
      seatId: venue.seats[seatIndex].id,
      seatIndex: seatIndex,
      soldAt: now,
      byUser: false,
    );
  }

  /// Atomic all-or-nothing booking confirmation.
  /// Returns [Err(Failure.conflictAtConfirm)] with zero mutations if any seat
  /// is no longer available.
  Result<List<String>> confirmBookingAtomic(
    List<String> seatIds,
    DateTime now,
  ) {
    if (seatIds.isEmpty) return const Err(Failure.conflictAtConfirm);
    final indices = <int>[];
    for (final id in seatIds) {
      final idx = venue.seatIndexById[id];
      if (idx == null || _statuses[idx] != SeatStatus.available.code) {
        return const Err(Failure.conflictAtConfirm);
      }
      indices.add(idx);
    }
    for (final idx in indices) {
      _markSoldUnchecked(idx);
    }
    statusRevision.value++;
    for (final idx in indices) {
      _soldController.add(
        SeatSoldEvent(
          seatId: venue.seats[idx].id,
          seatIndex: idx,
          soldAt: now,
          byUser: true,
        ),
      );
    }
    return Ok(List.unmodifiable(seatIds));
  }

  void _markSoldUnchecked(int seatIndex) {
    _statuses[seatIndex] = SeatStatus.sold.code;
    final pos = _poolPos[seatIndex];
    if (pos == -1) return;
    final lastIdx = _availablePool.removeLast();
    if (pos < _availablePool.length) {
      _availablePool[pos] = lastIdx;
      _poolPos[lastIdx] = pos;
    }
    _poolPos[seatIndex] = -1;
  }

  void dispose() {
    unawaited(_soldController.close());
    statusRevision.dispose();
  }
}
