/// Shared application constants, breakpoints, asset paths, and UI copy.
/// Seat order cap is always read from parsed Venue JSON (never hardcoded in logic).
abstract final class AppConstants {
  static const appName = 'StageSeat';
  static const venueAssetPath = 'assets/stageseat-venue.json';
  static const heroImagePath = 'assets/images/hero_arena.jpg';
  static const spaceGroteskLicensePath =
      'assets/fonts/licenses/SpaceGrotesk-OFL.txt';
  static const interLicensePath = 'assets/fonts/licenses/Inter-OFL.txt';

  static const eventTimeZoneOffset = Duration(hours: 6);
  static const eventTimeZoneLabel = 'UTC+6';

  static const fallbackEventTitle = 'Echoes of Dhaka Live';
  static const fallbackVenueName = 'Bashundhara Arena';
  static const fallbackTagline =
      'An open-air arena night celebrating Dhaka indie, rock, and acoustic legends.';

  // Material 3 WindowSizeClass breakpoints (dp).
  static const mediumBreakpoint = 600.0;
  static const expandedBreakpoint = 840.0;
  static const largeBreakpoint = 1200.0;
  static const readableMaxWidth = 720.0;
  static const minTouchTarget = 48.0;

  // Seat map interaction & spatial grid parameters (abstract canvas units).
  static const mapMinScale = 0.7;
  static const mapMaxScale = 6.0;
  static const mapDoubleTapScale = 2.6;
  static const spatialGridCellSize = 20.0;
  static const seatHitRadiusUnits = 7.0;
  static const seatLodDetailScale = 1.65;
  static const seatLodLabelScale = 2.45;
  static const seatLodSectionHideScale = 2.1;

  // Demand simulation interval bounds (ms).
  static const demandMinDelayMs = 2000;
  static const demandMaxDelayMs = 4000;

  // User-facing copy helpers.
  static String maxSeatsMessage(int maxSeats) =>
      'You can select up to $maxSeats seats.';
  static const seatTakenMessage = 'This seat is taken.';
  static const seatBlockedMessage = 'This seat is not available for sale.';
  static const venueSoldOutMessage = 'Sold out — no seats remaining.';
  static const noAdjacentSeatsMessage =
      'No adjacent seats left — try another section.';
  static String noAccessibleInTierMessage(String tierLabel) =>
      'No accessible seats left in $tierLabel.';
}

enum WindowSizeClass {
  compact,
  medium,
  expanded,
  large;

  static WindowSizeClass fromWidth(double width) {
    if (width >= AppConstants.largeBreakpoint) return WindowSizeClass.large;
    if (width >= AppConstants.expandedBreakpoint) {
      return WindowSizeClass.expanded;
    }
    if (width >= AppConstants.mediumBreakpoint) return WindowSizeClass.medium;
    return WindowSizeClass.compact;
  }

  bool get isTwoPane =>
      this == WindowSizeClass.expanded || this == WindowSizeClass.large;
}
