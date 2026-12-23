import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../core/result.dart';
import '../domain/saved_ticket.dart';

/// Persists booked ticket receipts locally in the app documents directory
/// (zero backend, zero login, survives app restarts).
class TicketRepository {
  TicketRepository({this.fileName = 'saved_tickets.json'});

  final String fileName;

  Future<File> _resolveFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}${Platform.pathSeparator}$fileName');
  }

  Future<List<SavedTicket>> loadTickets() async {
    try {
      final file = await _resolveFile();
      if (!file.existsSync()) return const [];
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final tickets = <SavedTicket>[
        for (final item in decoded)
          if (item is Map)
            SavedTicket.fromJson(Map<String, Object?>.from(item)),
      ];
      tickets.sort((a, b) => b.bookedAtUtc.compareTo(a.bookedAtUtc));
      return List.unmodifiable(tickets);
    } on Object {
      return const [];
    }
  }

  Future<Result<List<SavedTicket>>> saveTicket(SavedTicket ticket) async {
    try {
      final existing = await loadTickets();
      final updated = [
        ticket,
        for (final t in existing)
          if (t.bookingCode != ticket.bookingCode) t,
      ];
      final file = await _resolveFile();
      await file.writeAsString(
        jsonEncode([for (final t in updated) t.toJson()]),
        flush: true,
      );
      return Ok(List.unmodifiable(updated));
    } on Object {
      return const Err(Failure.ticketSaveFailed);
    }
  }
}
