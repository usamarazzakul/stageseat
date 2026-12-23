import 'package:flutter/material.dart';

import 'primitives.dart';
import 'stage_colors.dart';

/// Bundled typography (Space Grotesk display + Inter UI) with tabular numerals.
abstract final class StageTypography {
  static const tabularFeatures = <FontFeature>[FontFeature.tabularFigures()];

  static TextTheme build(StageColors c) => TextTheme(
    displaySmall: TextStyle(
      fontFamily: Primitives.displayFamily,
      fontFamilyFallback: Primitives.fontCascade,
      fontSize: Primitives.typeDisplaySmall,
      fontWeight: FontWeight.w600,
      height: 1.15,
      letterSpacing: -0.5,
      color: c.inkPrimary,
    ),
    headlineSmall: TextStyle(
      fontFamily: Primitives.displayFamily,
      fontFamilyFallback: Primitives.fontCascade,
      fontSize: Primitives.typeHeadlineSmall,
      fontWeight: FontWeight.w600,
      height: 1.2,
      letterSpacing: -0.25,
      color: c.inkPrimary,
    ),
    titleMedium: TextStyle(
      fontFamily: Primitives.bodyFamily,
      fontFamilyFallback: Primitives.fontCascade,
      fontSize: Primitives.typeTitleMedium,
      fontWeight: FontWeight.w600,
      height: 1.3,
      color: c.inkPrimary,
    ),
    bodyMedium: TextStyle(
      fontFamily: Primitives.bodyFamily,
      fontFamilyFallback: Primitives.fontCascade,
      fontSize: Primitives.typeBodyMedium,
      fontWeight: FontWeight.w400,
      height: 1.45,
      color: c.inkSecondary,
    ),
    labelMedium: TextStyle(
      fontFamily: Primitives.bodyFamily,
      fontFamilyFallback: Primitives.fontCascade,
      fontSize: Primitives.typeLabelMedium,
      fontWeight: FontWeight.w500,
      height: 1.3,
      color: c.inkPrimary,
    ),
  );

  /// Applies tabular numerals to a style for prices, counts, and ticket codes.
  static TextStyle tabular(TextStyle? base) =>
      (base ?? const TextStyle()).copyWith(fontFeatures: tabularFeatures);
}
