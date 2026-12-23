import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';

import '../core/constants.dart';
import 'venue_status_store.dart';

/// Simulates live ticket demand by selling one random available seat every
/// 2–4 seconds. Never sells blocked seats, stops on sold-out, and pauses
/// cleanly without bursting missed background ticks.
final class DemandSimulator {
  DemandSimulator({
    required this.store,
    required this.random,
    required this.clock,
    this.minDelayMs = AppConstants.demandMinDelayMs,
    this.maxDelayMs = AppConstants.demandMaxDelayMs,
  });

  final VenueStatusStore store;
  final math.Random random;
  final Clock clock;
  final int minDelayMs;
  final int maxDelayMs;

  Timer? _timer;
  bool _running = false;
  bool _disposed = false;

  bool get isRunning => _running;

  void start() {
    if (_disposed || _running || store.isSoldOut) return;
    _running = true;
    _scheduleNext();
  }

  void pause() {
    _running = false;
    _timer?.cancel();
    _timer = null;
  }

  /// Deterministic single step usable directly in unit and widget tests.
  SeatSoldEvent? tickOnce() {
    if (_disposed || store.isSoldOut) {
      pause();
      return null;
    }
    final event = store.sellRandomAvailable(random, clock.now());
    if (store.isSoldOut) pause();
    return event;
  }

  void _scheduleNext() {
    if (!_running || _disposed || store.isSoldOut) {
      _running = false;
      return;
    }
    final span = math.max(1, maxDelayMs - minDelayMs);
    final delayMs = minDelayMs + random.nextInt(span + 1);
    _timer = Timer(
      Duration(microseconds: delayMs * Duration.microsecondsPerMillisecond),
      () {
        if (!_running || _disposed) return;
        tickOnce();
        if (_running && !store.isSoldOut) _scheduleNext();
      },
    );
  }

  void dispose() {
    _disposed = true;
    pause();
  }
}
