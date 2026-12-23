import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock_provider.dart';
import '../../core/result.dart';
import '../../domain/pricing.dart';
import '../../domain/saved_ticket.dart';
import '../../domain/seat.dart';
import 'conflict_notifier.dart';
import 'saved_tickets_provider.dart';
import 'selection_notifier.dart';
import 'venue_providers.dart';

/// Immutable confirmed booking ticket displayed after atomic confirmation.
@immutable
final class BookedTicket {
  const BookedTicket({
    required this.bookingCode,
    required this.eventName,
    required this.venueName,
    required this.eventDateUtc,
    required this.bookedAtUtc,
    required this.summary,
  });

  final String bookingCode;
  final String eventName;
  final String venueName;
  final DateTime eventDateUtc;
  final DateTime bookedAtUtc;
  final PricingSummary summary;
}

@immutable
final class CheckoutState {
  const CheckoutState({
    this.isConfirming = false,
    this.ticket,
    this.conflictSeats = const [],
    this.failure,
    this.attemptSeq = 0,
  });

  final bool isConfirming;
  final BookedTicket? ticket;
  final List<Seat> conflictSeats;
  final Failure? failure;
  final int attemptSeq;

  CheckoutState copyWith({
    bool? isConfirming,
    BookedTicket? Function()? ticket,
    List<Seat>? conflictSeats,
    Failure? Function()? failure,
    int? attemptSeq,
  }) => CheckoutState(
    isConfirming: isConfirming ?? this.isConfirming,
    ticket: ticket != null ? ticket() : this.ticket,
    conflictSeats: conflictSeats ?? this.conflictSeats,
    failure: failure != null ? failure() : this.failure,
    attemptSeq: attemptSeq ?? this.attemptSeq,
  );
}

final class CheckoutNotifier extends Notifier<CheckoutState> {
  static const _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  @override
  CheckoutState build() => const CheckoutState();

  /// Triggers an atomic all-or-nothing booking confirmation and saves the
  /// receipt locally. Returns void so callers never silently drop a Future.
  void confirmBooking({String? paymentMethodLabel}) {
    if (state.isConfirming) return;
    unawaited(
      _runConfirm(paymentMethodLabel: paymentMethodLabel)
          .catchError(_handleError),
    );
  }

  Future<void> _runConfirm({String? paymentMethodLabel}) async {
    final venue = ref.read(loadedVenueProvider);
    final store = ref.read(venueStatusStoreProvider);
    final selectedIds = ref.read(selectionProvider).selectedIds;
    if (venue == null || store == null || selectedIds.isEmpty) {
      state = state.copyWith(
        failure: () => Failure.conflictAtConfirm,
        attemptSeq: state.attemptSeq + 1,
      );
      return;
    }

    state = state.copyWith(
      isConfirming: true,
      failure: () => null,
      conflictSeats: const [],
    );

    // Yield one frame so inline progress renders cleanly before atomic commit.
    await Future<void>.delayed(Duration.zero);
    if (!ref.mounted) return;

    final now = ref.read(clockProvider).now().toUtc();
    final result = store.confirmBookingAtomic(selectedIds, now);
    switch (result) {
      case Ok<List<String>>(:final value):
        final summary = computePricing(venue, value);
        final code = _generateCode(ref.read(randomProvider));
        ref.read(selectionProvider.notifier).clear();
        ref.read(conflictProvider.notifier).dismiss();
        final booked = BookedTicket(
          bookingCode: code,
          eventName: venue.meta.event,
          venueName: venue.meta.venue,
          eventDateUtc: venue.meta.dateUtc,
          bookedAtUtc: now,
          summary: summary,
        );
        final saved = SavedTicket(
          bookingCode: code,
          eventName: venue.meta.event,
          venueName: venue.meta.venue,
          eventDateUtc: venue.meta.dateUtc,
          bookedAtUtc: now,
          totalBdt: summary.totalBdt,
          paymentMethodLabel: paymentMethodLabel,
          seats: List.unmodifiable([
            for (final seat in summary.selectedSeats)
              SavedTicketSeat(
                id: seat.id,
                section: seat.section,
                row: seat.row,
                number: seat.number,
                tierLabel: seat.tier.label,
                priceBdt: venue.priceFor(seat.tier),
              ),
          ]),
        );
        unawaited(ref.read(savedTicketsProvider.notifier).save(saved));
        state = CheckoutState(
          isConfirming: false,
          ticket: booked,
          attemptSeq: state.attemptSeq + 1,
        );
      case Err<List<String>>(:final failure):
        final unavailable = <String>{
          for (final id in selectedIds)
            if (store.statusOfId(id).code != 0) id,
        };
        final lostSeats = [
          for (final id in unavailable) ?venue.seatById(id),
        ];
        ref.read(selectionProvider.notifier).removeSoldSeats(unavailable);
        state = state.copyWith(
          isConfirming: false,
          conflictSeats: List.unmodifiable(lostSeats),
          failure: () => failure,
          attemptSeq: state.attemptSeq + 1,
        );
    }
  }

  void _handleError(Object error, StackTrace stack) {
    if (!ref.mounted) return;
    state = state.copyWith(
      isConfirming: false,
      failure: () => Failure.conflictAtConfirm,
      attemptSeq: state.attemptSeq + 1,
    );
  }

  void clearTicket() {
    state = const CheckoutState();
  }

  void clearConflict() {
    state = state.copyWith(conflictSeats: const [], failure: () => null);
  }

  static String _generateCode(math.Random random) {
    final buf = StringBuffer('SS-');
    for (var i = 0; i < 6; i++) {
      buf.write(_codeAlphabet[random.nextInt(_codeAlphabet.length)]);
    }
    return buf.toString();
  }
}

final checkoutProvider = NotifierProvider<CheckoutNotifier, CheckoutState>(
  CheckoutNotifier.new,
);
