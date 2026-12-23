import 'package:flutter_test/flutter_test.dart';
import 'package:stageseat/domain/saved_ticket.dart';

void main() {
  test('SavedTicket round-trips cleanly through JSON', () {
    final original = SavedTicket(
      bookingCode: 'SS-TEST99',
      eventName: 'Echoes of Dhaka Live',
      venueName: 'Bashundhara Arena',
      eventDateUtc: DateTime.utc(2027, 2, 12, 13),
      bookedAtUtc: DateTime.utc(2026, 12, 23, 14),
      totalBdt: 16000,
      paymentMethodLabel: 'bKash',
      seats: const [
        SavedTicketSeat(
          id: 'FLOOR-C-1-1',
          section: 'FLOOR-C',
          row: 1,
          number: 1,
          tierLabel: 'Platinum',
          priceBdt: 8000,
        ),
      ],
    );

    final decoded = SavedTicket.fromJson(original.toJson());
    expect(decoded.bookingCode, original.bookingCode);
    expect(decoded.totalBdt, original.totalBdt);
    expect(decoded.paymentMethodLabel, 'bKash');
    expect(decoded.seats.single.id, 'FLOOR-C-1-1');
    expect(decoded.seats.single.priceBdt, 8000);
  });
}
