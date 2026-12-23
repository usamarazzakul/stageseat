import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/result.dart';
import '../../domain/pricing.dart';
import '../../domain/seat_status.dart';
import '../../domain/selection_rules.dart';
import 'venue_providers.dart';

/// Immutable user seat selection state. Prices are derived via [pricingProvider].
@immutable
final class SelectionState {
  const SelectionState({
    this.selectedIds = const [],
    this.feedbackSeq = 0,
    this.lastFailure,
    this.lastSelectedId,
    this.lastFeedbackSeatId,
  });

  final List<String> selectedIds;
  final int feedbackSeq;
  final Failure? lastFailure;
  final String? lastSelectedId;
  final String? lastFeedbackSeatId;

  bool contains(String seatId) => selectedIds.contains(seatId);

  SelectionState copyWith({
    List<String>? selectedIds,
    int? feedbackSeq,
    Failure? Function()? lastFailure,
    String? Function()? lastSelectedId,
    String? Function()? lastFeedbackSeatId,
  }) => SelectionState(
    selectedIds: selectedIds ?? this.selectedIds,
    feedbackSeq: feedbackSeq ?? this.feedbackSeq,
    lastFailure: lastFailure != null ? lastFailure() : this.lastFailure,
    lastSelectedId: lastSelectedId != null
        ? lastSelectedId()
        : this.lastSelectedId,
    lastFeedbackSeatId: lastFeedbackSeatId != null
        ? lastFeedbackSeatId()
        : this.lastFeedbackSeatId,
  );
}

final class SelectionNotifier extends Notifier<SelectionState> {
  @override
  SelectionState build() => const SelectionState();

  /// Toggles one seat against live availability in [VenueStatusStore].
  SelectionToggleOutcome toggleSeat(String seatId) {
    final venue = ref.read(loadedVenueProvider);
    final store = ref.read(venueStatusStoreProvider);
    if (venue == null || store == null) {
      return const SeatToggleRejected(Failure.venueLoadFailed);
    }

    final liveStatus = store.statusOfId(seatId);
    final outcome = SelectionRules.toggle(
      venue: venue,
      currentIds: state.selectedIds,
      seatId: seatId,
      liveStatus: liveStatus,
    );

    switch (outcome) {
      case SeatAdded(:final nextIds):
        state = state.copyWith(
          selectedIds: nextIds,
          feedbackSeq: state.feedbackSeq + 1,
          lastFailure: () => null,
          lastSelectedId: () => seatId,
          lastFeedbackSeatId: () => seatId,
        );
      case SeatRemoved(:final nextIds):
        state = state.copyWith(
          selectedIds: nextIds,
          feedbackSeq: state.feedbackSeq + 1,
          lastFailure: () => null,
          lastSelectedId: () => null,
          lastFeedbackSeatId: () => seatId,
        );
      case SeatToggleRejected(:final failure):
        state = state.copyWith(
          feedbackSeq: state.feedbackSeq + 1,
          lastFailure: () => failure,
          lastFeedbackSeatId: () => seatId,
        );
    }
    return outcome;
  }

  /// Replaces the selection with a validated suggestion block (e.g. Best Seats).
  void applyBlock(List<String> seatIds) {
    final venue = ref.read(loadedVenueProvider);
    final store = ref.read(venueStatusStoreProvider);
    if (venue == null || store == null) return;
    final cap = venue.meta.maxSeatsPerOrder;
    final valid = [
      for (final id in seatIds)
        if (store.statusOfId(id) == SeatStatus.available) id,
    ].take(cap).toList();
    if (valid.isEmpty) return;
    state = state.copyWith(
      selectedIds: List.unmodifiable(valid),
      feedbackSeq: state.feedbackSeq + 1,
      lastFailure: () => null,
      lastSelectedId: () => valid.last,
    );
  }

  /// Adds one suggested replacement seat if still available and under cap.
  bool addSuggestedSeat(String seatId) {
    final outcome = toggleSeat(seatId);
    return outcome is SeatAdded;
  }

  /// Removes seats that were just sold by another buyer.
  List<String> removeSoldSeats(Set<String> soldIds) {
    final (:kept, :lost) = SelectionRules.reconcileSold(
      currentIds: state.selectedIds,
      soldIds: soldIds,
    );
    if (lost.isEmpty) return const [];
    state = state.copyWith(
      selectedIds: kept,
      feedbackSeq: state.feedbackSeq + 1,
      lastSelectedId: () => null,
    );
    return lost;
  }

  void clear() {
    state = SelectionState(feedbackSeq: state.feedbackSeq + 1);
  }
}

final selectionProvider = NotifierProvider<SelectionNotifier, SelectionState>(
  SelectionNotifier.new,
);

/// Derived pricing summary computed from selected seat IDs and venue prices.
final pricingProvider = Provider<PricingSummary>((ref) {
  final venue = ref.watch(loadedVenueProvider);
  final selectedIds = ref.watch(
    selectionProvider.select((s) => s.selectedIds),
  );
  if (venue == null) return PricingSummary.empty;
  return computePricing(venue, selectedIds);
});
