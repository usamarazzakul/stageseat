import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/constants.dart';
import '../core/result.dart';
import '../domain/venue.dart';
import 'seat_dto.dart';

/// Loads and parses the bundled venue JSON off the UI isolate.
final class VenueRepository {
  const VenueRepository();

  Future<Result<Venue>> loadVenue({
    String assetPath = AppConstants.venueAssetPath,
  }) async {
    try {
      final raw = await rootBundle.loadString(assetPath);
      final venue = await Isolate.run(() => parseVenueJson(raw));
      return Ok(venue);
    } on FormatException {
      return const Err(Failure.venueLoadFailed);
    } on FlutterError {
      return const Err(Failure.venueLoadFailed);
    }
  }
}
