import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/venue_status_store.dart';
import '../../domain/seat.dart';
import '../../domain/seat_finder.dart';
import 'selection_notifier.dart';
import 'venue_providers.dart';

/// Grouped conflict state so multiple lost seats appear in one banner only.
@immutable
final class ConflictState {
  const ConflictState({
    this.lostSeats = const [],
    this.suggestions = const [],
    this.revision = 0,
  });

  final List<Seat> lostSeats;
  final List<SeatSuggestion> suggestions;
  final int revision;

  bool get hasConflict => lostSeats.isNotEmpty;
  Set<String> get lostIds => {for (final s in lostSeats) s.id};
  Set<int> get lostIndices => {for (final s in lostSeats) s.index};

  ConflictState copyWith({
    List<Seat>? lostSeats,
    List<SeatSuggestion>? suggestions,
    int? revision,
  }) => ConflictState(
    lostSeats: lostSeats ?? this.lostSeats,
    suggestions: suggestions ?? this.suggestions,
    revision: revision ?? this.revision,
  );
}

final class ConflictNotifier extends Notifier<ConflictState> {
  @override
  ConflictState build() {
    ref.listen<AsyncValue<SeatSoldEvent>>(seatSoldStreamProvider, (_, next) {
      final event = next.asData?.value;
      if (event == null || event.byUser) return;
      _handleExternalSale(event.seatId);
    });
    return const ConflictState();
  }

  void _handleExternalSale(String seatId) {
    final lost = ref.read(selectionProvider.notifier).removeSoldSeats({seatId});
    if (lost.isEmpty) return;
    final venue = ref.read(loadedVenueProvider);
    if (venue == null) return;
    final seat = venue.seatById(seatId);
    if (seat == null) return;

    final updatedLost = List<Seat>.unmodifiable([...state.lostSeats, seat]);
    state = state.copyWith(
      lostSeats: updatedLost,
      revision: state.revision + 1,
    );
  }

  /// Manually reconciles selection against store (e.g., on app resume).
  void reconcileWithStore() {
    final store = ref.read(venueStatusStoreProvider);
    final venue = ref.read(loadedVenueProvider);
    if (store == null || venue == null) return;
    final selected = ref.read(selectionProvider).selectedIds;
    final soldNow = <String>{
      for (final id in selected)
        if (store.statusOfId(id).code != 0) id,
    };
    if (soldNow.isEmpty) return;
    final lostIds = ref.read(selectionProvider.notifier).removeSoldSeats(soldNow);
    if (lostIds.isEmpty) return;
    final lostSeats = [
      ...state.lostSeats,
      for (final id in lostIds) ?venue.seatById(id),
    ];
    state = state.copyWith(
      lostSeats: List.unmodifiable(lostSeats),
      revision: state.revision + 1,
    );
  }

  /// Finds closest available replacements for the currently lost seat(s).
  List<SeatSuggestion> computeSimilar() {
    final venue = ref.read(loadedVenueProvider);
    final store = ref.read(venueStatusStoreProvider);
    if (venue == null || store == null || state.lostSeats.isEmpty) {
      return const [];
    }
    final remainingIds = ref.read(selectionProvider).selectedIds;
    final remaining = [
      for (final id in remainingIds) ?venue.seatById(id),
    ];
    final suggestions = SeatFinder.findSimilar(
      venue: venue,
      statusCodeOf: store.statusCodeOf,
      lostSeats: state.lostSeats,
      remainingSeats: remaining,
    );
    state = state.copyWith(suggestions: suggestions);
    return suggestions;
  }

  void dismiss() {
    if (!state.hasConflict) return;
    state = ConflictState(revision: state.revision + 1);
  }
}

final conflictProvider = NotifierProvider<ConflictNotifier, ConflictState>(
  ConflictNotifier.new,
);
