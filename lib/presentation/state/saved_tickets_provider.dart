import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/result.dart';
import '../../data/ticket_image_saver.dart';
import '../../data/ticket_repository.dart';
import '../../domain/saved_ticket.dart';

final ticketRepositoryProvider = Provider<TicketRepository>(
  (ref) => TicketRepository(),
);

final ticketImageSaverProvider = Provider<TicketImageSaver>(
  (ref) => const TicketImageSaver(),
);

/// Local receipt archive loaded lazily from device storage.
final class SavedTicketsNotifier extends AsyncNotifier<List<SavedTicket>> {
  @override
  Future<List<SavedTicket>> build() =>
      ref.watch(ticketRepositoryProvider).loadTickets();

  Future<Result<List<SavedTicket>>> save(SavedTicket ticket) async {
    final res = await ref.read(ticketRepositoryProvider).saveTicket(ticket);
    if (!ref.mounted) return res;
    if (res is Ok<List<SavedTicket>>) {
      state = AsyncData(res.value);
    }
    return res;
  }
}

final savedTicketsProvider =
    AsyncNotifierProvider<SavedTicketsNotifier, List<SavedTicket>>(
      SavedTicketsNotifier.new,
    );
