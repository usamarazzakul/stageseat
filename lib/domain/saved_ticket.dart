/// Immutable snapshot of one booked seat persisted inside a local receipt.
final class SavedTicketSeat {
  const SavedTicketSeat({
    required this.id,
    required this.section,
    required this.row,
    required this.number,
    required this.tierLabel,
    required this.priceBdt,
  });

  final String id;
  final String section;
  final int row;
  final int number;
  final String tierLabel;
  final int priceBdt;

  Map<String, Object> toJson() => {
    'id': id,
    'section': section,
    'row': row,
    'number': number,
    'tierLabel': tierLabel,
    'priceBdt': priceBdt,
  };

  factory SavedTicketSeat.fromJson(Map<String, Object?> map) => SavedTicketSeat(
    id: map['id'] as String? ?? '',
    section: map['section'] as String? ?? '',
    row: (map['row'] as num?)?.toInt() ?? 0,
    number: (map['number'] as num?)?.toInt() ?? 0,
    tierLabel: map['tierLabel'] as String? ?? '',
    priceBdt: (map['priceBdt'] as num?)?.toInt() ?? 0,
  );
}

/// Pure Dart persistent booking receipt stored locally in JSON.
final class SavedTicket {
  const SavedTicket({
    required this.bookingCode,
    required this.eventName,
    required this.venueName,
    required this.eventDateUtc,
    required this.bookedAtUtc,
    required this.totalBdt,
    required this.seats,
    this.paymentMethodLabel,
  });

  final String bookingCode;
  final String eventName;
  final String venueName;
  final DateTime eventDateUtc;
  final DateTime bookedAtUtc;
  final int totalBdt;
  final List<SavedTicketSeat> seats;
  final String? paymentMethodLabel;

  Map<String, Object?> toJson() => {
    'bookingCode': bookingCode,
    'eventName': eventName,
    'venueName': venueName,
    'eventDateUtc': eventDateUtc.toUtc().toIso8601String(),
    'bookedAtUtc': bookedAtUtc.toUtc().toIso8601String(),
    'totalBdt': totalBdt,
    'paymentMethodLabel': paymentMethodLabel,
    'seats': [for (final s in seats) s.toJson()],
  };

  factory SavedTicket.fromJson(Map<String, Object?> map) {
    final rawSeats = map['seats'];
    final seats = <SavedTicketSeat>[
      if (rawSeats is List)
        for (final item in rawSeats)
          if (item is Map)
            SavedTicketSeat.fromJson(Map<String, Object?>.from(item)),
    ];
    return SavedTicket(
      bookingCode: map['bookingCode'] as String? ?? '',
      eventName: map['eventName'] as String? ?? '',
      venueName: map['venueName'] as String? ?? '',
      eventDateUtc:
          DateTime.tryParse(map['eventDateUtc'] as String? ?? '')?.toUtc() ??
          DateTime.utc(2027, 2, 12, 13),
      bookedAtUtc:
          DateTime.tryParse(map['bookedAtUtc'] as String? ?? '')?.toUtc() ??
          DateTime.utc(2027, 2, 12, 13),
      totalBdt: (map['totalBdt'] as num?)?.toInt() ?? 0,
      paymentMethodLabel: map['paymentMethodLabel'] as String?,
      seats: List.unmodifiable(seats),
    );
  }
}
