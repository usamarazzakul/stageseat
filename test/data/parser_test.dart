import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stageseat/data/seat_dto.dart';
import 'package:stageseat/domain/pricing.dart';
import 'package:stageseat/domain/seat_finder.dart';
import 'package:stageseat/domain/tier.dart';

void main() {
  test('bundled stageseat-venue.json parses with exact verified stats', () {
    final raw = File('assets/stageseat-venue.json').readAsStringSync();
    final venue = parseVenueJson(raw);

    expect(venue.seats.length, 2880);
    expect(venue.skippedRowCount, 0);
    expect(venue.meta.maxSeatsPerOrder, 6);

    final avail = TierAvailability.compute(
      venue,
      (i) => venue.seats[i].initialStatus.code,
    );
    expect(avail.totalAvailable, 1508);
    expect(avail.totalSold, 1332);
    expect(avail.totalBlocked, 40);
    expect(avail.availableFor(Tier.platinum), 44);
    expect(avail.availableFor(Tier.gold), 290);
    expect(avail.availableFor(Tier.silver), 521);
    expect(avail.availableFor(Tier.bronze), 653);
    expect(avail.accessibleFor(Tier.gold), 0);

    final platSix = SeatFinder.findBestBlocks(
      venue: venue,
      statusCodeOf: (i) => venue.seats[i].initialStatus.code,
      partySize: 6,
      preferredTier: Tier.platinum,
    );
    expect(platSix.first.section, 'FLOOR-C');
    expect(platSix.first.row, 1);
    expect(platSix.first.tier, Tier.platinum);
  });

  test('skips malformed rows and ignores unknown fields', () {
    const sample = '''
    {
      "meta": {"event": "X", "venue": "Y", "date": "2027-02-12T19:00:00+06:00", "max_seats_per_order": 4, "extra": 123},
      "price_by_tier_bdt": {"platinum": 8000, "gold": 5000, "silver": 3000, "bronze": 1500},
      "stage": {"x": 0, "y": 0, "width": 100, "height": 20},
      "seats": [
        {"id": "A-1-1", "section": "A", "row": 1, "number": 1, "x": 10, "y": 30, "tier": "gold", "status": "available", "unknown": true},
        {"id": "BAD", "tier": "mystery", "status": "available"}
      ]
    }
    ''';
    final venue = parseVenueJson(sample);
    expect(venue.seats.length, 1);
    expect(venue.skippedRowCount, 1);
    expect(venue.meta.maxSeatsPerOrder, 4);
  });
}
