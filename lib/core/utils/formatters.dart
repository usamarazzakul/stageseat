import 'package:intl/intl.dart';

import '../constants.dart';

/// Formatting helpers for BDT prices, UTC+6 event times, and seat labels.
abstract final class StageFormatters {
  static final NumberFormat _bdtFormat = NumberFormat('#,##0', 'en_US');
  static final DateFormat _dateFormat = DateFormat('EEE, d MMM yyyy');
  static final DateFormat _timeFormat = DateFormat('HH:mm');

  static String bdt(int amount) => 'BDT ${_bdtFormat.format(amount)}';

  static String bdtCompact(int amount) => '৳${_bdtFormat.format(amount)}';

  static String count(int value) => _bdtFormat.format(value);

  static String bdtDelta(int delta) {
    final sign = delta >= 0 ? '+' : '-';
    return '$sign${bdt(delta.abs())}';
  }

  static String eventDate(DateTime utcDate) {
    final local = utcDate.toUtc().add(AppConstants.eventTimeZoneOffset);
    return _dateFormat.format(local);
  }

  static String eventDateTime(DateTime utcDate) {
    final local = utcDate.toUtc().add(AppConstants.eventTimeZoneOffset);
    return '${_dateFormat.format(local)} · ${_timeFormat.format(local)} '
        '(${AppConstants.eventTimeZoneLabel})';
  }

  static String sectionDisplayName(String section) => switch (section) {
    'FLOOR-L' => 'Floor Left',
    'FLOOR-C' => 'Floor Center',
    'FLOOR-R' => 'Floor Right',
    'LOWER-L' => 'Lower Left',
    'LOWER-C' => 'Lower Center',
    'LOWER-R' => 'Lower Right',
    'UPPER-L' => 'Upper Left',
    'UPPER-C' => 'Upper Center',
    'UPPER-R' => 'Upper Right',
    _ => section,
  };

  static String sectionShortLabel(String section) => switch (section) {
    'FLOOR-L' => 'FLOOR L',
    'FLOOR-C' => 'FLOOR C',
    'FLOOR-R' => 'FLOOR R',
    'LOWER-L' => 'LOWER L',
    'LOWER-C' => 'LOWER C',
    'LOWER-R' => 'LOWER R',
    'UPPER-L' => 'UPPER L',
    'UPPER-C' => 'UPPER C',
    'UPPER-R' => 'UPPER R',
    _ => section,
  };

  static final RegExp _fictionalSuffix = RegExp(
    r'\s*\(fictional\)\s*$',
    caseSensitive: false,
  );

  /// Strips trailing fixture marker "(fictional)" for display titles.
  static String cleanDisplayTitle(String raw) =>
      raw.replaceFirst(_fictionalSuffix, '').trim();

  static String seatShortLabel(String section, int row, int number) =>
      '${sectionDisplayName(section)} · Row $row, Seat $number';
}
