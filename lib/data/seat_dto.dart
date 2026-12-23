import 'dart:convert';

import '../domain/seat.dart';
import '../domain/seat_status.dart';
import '../domain/tier.dart';
import '../domain/venue.dart';

/// Pure Dart JSON parser safe to execute inside [Isolate.run].
/// Ignores unknown fields and skips malformed seat rows instead of crashing.
Venue parseVenueJson(String rawJson) {
  final decoded = jsonDecode(rawJson);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('Venue JSON root must be an object.');
  }

  final metaMap = _asMap(decoded['meta']);
  final stageMap = _asMap(decoded['stage']);
  final priceMap = _asMap(decoded['price_by_tier_bdt']);
  final rawSeats = decoded['seats'];
  if (rawSeats is! List) {
    throw const FormatException('Venue JSON missing seats list.');
  }

  final parsedDate = DateTime.tryParse(_asString(metaMap['date']) ?? '');
  final meta = VenueMeta(
    event: _asString(metaMap['event']) ?? 'StageSeat Live',
    venue: _asString(metaMap['venue']) ?? 'Main Arena',
    dateUtc: (parsedDate ?? DateTime.utc(2027, 2, 12, 13)).toUtc(),
    currency: _asString(metaMap['currency']) ?? 'BDT',
    maxSeatsPerOrder: (_asInt(metaMap['max_seats_per_order']) ?? 6).clamp(1, 12),
    note: _asString(metaMap['note']) ?? '',
  );

  final stage = StageRect(
    x: _asDouble(stageMap['x']) ?? 400,
    y: _asDouble(stageMap['y']) ?? 20,
    width: _asDouble(stageMap['width']) ?? 400,
    height: _asDouble(stageMap['height']) ?? 70,
  );

  final priceByTier = <Tier, int>{
    for (final tier in Tier.values)
      tier: _asInt(priceMap[tier.wireName]) ?? 0,
  };

  final seats = <Seat>[];
  var skipped = 0;
  for (final item in rawSeats) {
    final seat = _parseSeat(item, seats.length);
    if (seat == null) {
      skipped++;
      continue;
    }
    seats.add(seat);
  }

  if (seats.isEmpty) {
    throw const FormatException('Venue JSON contained zero valid seats.');
  }

  return Venue(
    meta: meta,
    stage: stage,
    priceByTier: priceByTier,
    seats: seats,
    skippedRowCount: skipped,
  );
}

Seat? _parseSeat(Object? raw, int index) {
  if (raw is! Map) return null;
  final id = _asString(raw['id']);
  final section = _asString(raw['section']);
  final row = _asInt(raw['row']);
  final number = _asInt(raw['number']);
  final x = _asDouble(raw['x']);
  final y = _asDouble(raw['y']);
  final tier = Tier.tryParse(_asString(raw['tier']));
  final status = SeatStatus.tryParse(_asString(raw['status']));
  if (id == null ||
      id.isEmpty ||
      section == null ||
      section.isEmpty ||
      row == null ||
      number == null ||
      x == null ||
      y == null ||
      tier == null ||
      status == null) {
    return null;
  }
  return Seat(
    index: index,
    id: id,
    section: section,
    row: row,
    number: number,
    x: x,
    y: y,
    tier: tier,
    initialStatus: status,
    accessible: raw['accessible'] == true,
  );
}

Map<String, dynamic> _asMap(Object? value) =>
    value is Map<String, dynamic> ? value : const <String, dynamic>{};

String? _asString(Object? value) => value is String ? value : null;

int? _asInt(Object? value) =>
    value is int ? value : (value is num ? value.toInt() : null);

double? _asDouble(Object? value) => value is num ? value.toDouble() : null;
