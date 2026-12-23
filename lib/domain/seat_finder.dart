import 'dart:math' as math;

import 'seat.dart';
import 'seat_status.dart';
import 'seat_suggestion.dart';
import 'tier.dart';
import 'venue.dart';

export 'seat_suggestion.dart';

/// Pure Dart finder powering both Best Seats Together and Find Similar.
abstract final class SeatFinder {
  /// Slides a window of [partySize] over consecutive available seats per row
  /// (never crosses aisles because rows are grouped by section and row).
  static List<SeatSuggestion> findBestBlocks({
    required Venue venue,
    required int Function(int index) statusCodeOf,
    required int partySize,
    Tier? preferredTier,
    int? maxPricePerSeat,
    bool accessibleOnly = false,
    Set<String> excludedIds = const {},
    int limit = 6,
  }) {
    if (partySize < 1) return const [];
    final stageCx = venue.stage.centerX;
    final stageCy = venue.stage.centerY;
    final candidates = <SeatSuggestion>[];

    for (final indices in venue.rowsByKey.values) {
      var run = <Seat>[];
      for (final idx in indices) {
        final seat = venue.seats[idx];
        final eligible =
            statusCodeOf(idx) == SeatStatus.available.code &&
            !excludedIds.contains(seat.id) &&
            (!accessibleOnly || seat.accessible) &&
            (maxPricePerSeat == null ||
                venue.priceFor(seat.tier) <= maxPricePerSeat);
        if (!eligible) {
          _collect(run, partySize, stageCx, stageCy, preferredTier, candidates);
          run = <Seat>[];
          continue;
        }
        if (run.isNotEmpty && !seat.isRowNeighborOf(run.last)) {
          _collect(run, partySize, stageCx, stageCy, preferredTier, candidates);
          run = <Seat>[seat];
        } else {
          run.add(seat);
        }
      }
      _collect(run, partySize, stageCx, stageCy, preferredTier, candidates);
    }

    candidates.sort((a, b) => a.score.compareTo(b.score));
    final picked = <SeatSuggestion>[];
    final used = <String>{};
    for (final c in candidates) {
      if (c.seats.any((s) => used.contains(s.id))) continue;
      picked.add(c);
      used.addAll(c.ids);
      if (picked.length >= limit) break;
    }
    return List.unmodifiable(picked);
  }

  static void _collect(
    List<Seat> run,
    int partySize,
    double stageCx,
    double stageCy,
    Tier? preferredTier,
    List<SeatSuggestion> out,
  ) {
    if (run.length < partySize) return;
    for (var i = 0; i <= run.length - partySize; i++) {
      final window = run.sublist(i, i + partySize);
      var sumX = 0.0;
      var sumY = 0.0;
      for (final s in window) {
        sumX += s.x;
        sumY += s.y;
      }
      final dx = (sumX / partySize) - stageCx;
      final dy = (sumY / partySize) - stageCy;
      final tierBonus =
          (preferredTier != null && window.first.tier == preferredTier)
          ? -120.0
          : 0.0;
      out.add(
        SeatSuggestion(
          seats: List.unmodifiable(window),
          score: math.sqrt(dx * dx + dy * dy) + tierBonus,
          priceDeltaBdt: 0,
          isSameTier: preferredTier == null || window.first.tier == preferredTier,
        ),
      );
    }
  }

  /// Suggests up to [limit] closest replacements for [lostSeats].
  /// Prefers same tier & row adjacency to [remainingSeats]; falls back to the
  /// nearest available tier with an explicit price delta.
  static List<SeatSuggestion> findSimilar({
    required Venue venue,
    required int Function(int index) statusCodeOf,
    required List<Seat> lostSeats,
    required List<Seat> remainingSeats,
    int limit = 3,
  }) {
    if (lostSeats.isEmpty) return const [];
    final anchor = lostSeats.first;
    final excluded = {for (final s in remainingSeats) s.id};
    final anchorPrice = venue.priceFor(anchor.tier);
    final sameTier = <SeatSuggestion>[];
    final fallback = <SeatSuggestion>[];

    for (final seat in venue.seats) {
      if (statusCodeOf(seat.index) != SeatStatus.available.code) continue;
      if (excluded.contains(seat.id)) continue;
      final dx = seat.x - anchor.x;
      final dy = seat.y - anchor.y;
      var score = math.sqrt(dx * dx + dy * dy);
      if (seat.section == anchor.section) score -= 24;
      if (seat.row == anchor.row) score -= 18;
      if (remainingSeats.any(seat.isRowNeighborOf)) score -= 160;
      final isSame = seat.tier == anchor.tier;
      final suggestion = SeatSuggestion(
        seats: [seat],
        score: score,
        priceDeltaBdt: venue.priceFor(seat.tier) - anchorPrice,
        isSameTier: isSame,
      );
      (isSame ? sameTier : fallback).add(suggestion);
    }

    if (sameTier.isNotEmpty) {
      sameTier.sort((a, b) => a.score.compareTo(b.score));
      return List.unmodifiable(sameTier.take(limit));
    }
    fallback.sort((a, b) {
      final diff = a.priceDeltaBdt.abs().compareTo(b.priceDeltaBdt.abs());
      return diff != 0 ? diff : a.score.compareTo(b.score);
    });
    return List.unmodifiable(fallback.take(limit));
  }
}
