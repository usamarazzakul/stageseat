import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock_provider.dart';
import '../../core/result.dart';
import '../../data/demand_simulator.dart';
import '../../data/venue_repository.dart';
import '../../data/venue_status_store.dart';
import '../../domain/pricing.dart';
import '../../domain/venue.dart';

final venueRepositoryProvider = Provider<VenueRepository>(
  (ref) => const VenueRepository(),
);

/// Injectable Random seam so simulator tests are deterministic.
final randomProvider = Provider<math.Random>((ref) => math.Random());

/// Parses the bundled venue JSON once off the UI isolate.
final venueProvider = FutureProvider<Result<Venue>>((ref) async {
  return ref.watch(venueRepositoryProvider).loadVenue();
});

/// Convenience synchronous accessor for the parsed [Venue], if loaded.
final loadedVenueProvider = Provider<Venue?>((ref) {
  final res = ref.watch(venueProvider).asData?.value;
  return switch (res) {
    Ok<Venue>(:final value) => value,
    _ => null,
  };
});

/// Single source of truth and single write path for live seat availability.
/// Kept alive for the app lifetime (never autoDispose).
final venueStatusStoreProvider = Provider<VenueStatusStore?>((ref) {
  final venue = ref.watch(loadedVenueProvider);
  if (venue == null) return null;
  final store = VenueStatusStore(venue);
  ref.onDispose(store.dispose);
  return store;
});

/// Demand simulator tied to the active [VenueStatusStore].
final demandSimulatorProvider = Provider<DemandSimulator?>((ref) {
  final store = ref.watch(venueStatusStoreProvider);
  if (store == null) return null;
  final sim = DemandSimulator(
    store: store,
    random: ref.watch(randomProvider),
    clock: ref.watch(clockProvider),
  );
  ref.onDispose(sim.dispose);
  return sim;
});

/// Emits revision bumps strictly for small derived counters (legend, sold-out).
/// Seat map canvas painters listen directly to store.statusRevision instead.
class StatusRevisionNotifier extends Notifier<int> {
  @override
  int build() {
    final store = ref.watch(venueStatusStoreProvider);
    if (store == null) return 0;
    void listener() => state = store.statusRevision.value;
    store.statusRevision.addListener(listener);
    ref.onDispose(() => store.statusRevision.removeListener(listener));
    return store.statusRevision.value;
  }
}

final statusRevisionProvider = NotifierProvider<StatusRevisionNotifier, int>(
  StatusRevisionNotifier.new,
);

/// Derived live availability per tier and venue-wide.
final tierAvailabilityProvider = Provider<TierAvailability?>((ref) {
  final venue = ref.watch(loadedVenueProvider);
  final store = ref.watch(venueStatusStoreProvider);
  if (venue == null || store == null) return null;
  ref.watch(statusRevisionProvider);
  return TierAvailability.compute(venue, store.statusCodeOf);
});

/// Broadcast stream of newly sold seats (live + user confirmed).
final seatSoldStreamProvider = StreamProvider<SeatSoldEvent>((ref) {
  final store = ref.watch(venueStatusStoreProvider);
  if (store == null) return const Stream<SeatSoldEvent>.empty();
  return store.soldEvents;
});

/// Single central toggle for haptic feedback.
class HapticsEnabledNotifier extends Notifier<bool> {
  @override
  bool build() => true;
  void setEnabled(bool enabled) => state = enabled;
}

final hapticsEnabledProvider = NotifierProvider<HapticsEnabledNotifier, bool>(
  HapticsEnabledNotifier.new,
);
