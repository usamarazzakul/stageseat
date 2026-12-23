import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'primitives.dart';

/// Concentric shapes, spacing scale, and physical-pixel hairline helpers.
@immutable
class StageShapes extends ThemeExtension<StageShapes> {
  const StageShapes({
    required this.outerRadius,
    required this.innerRadius,
    required this.chipRadius,
    required this.space4,
    required this.space8,
    required this.space12,
    required this.space16,
    required this.space20,
    required this.space24,
    required this.space32,
    required this.space40,
    required this.space48,
  });

  final double outerRadius;
  final double innerRadius;
  final double chipRadius;
  final double space4;
  final double space8;
  final double space12;
  final double space16;
  final double space20;
  final double space24;
  final double space32;
  final double space40;
  final double space48;

  static const defaults = StageShapes(
    outerRadius: Primitives.radius20,
    innerRadius: Primitives.radius12,
    chipRadius: Primitives.radius8,
    space4: Primitives.space4,
    space8: Primitives.space8,
    space12: Primitives.space12,
    space16: Primitives.space16,
    space20: Primitives.space20,
    space24: Primitives.space24,
    space32: Primitives.space32,
    space40: Primitives.space40,
    space48: Primitives.space48,
  );

  static StageShapes of(BuildContext context) {
    final ext = Theme.of(context).extension<StageShapes>();
    assert(ext != null, 'StageShapes missing. Use buildStageTheme().');
    return ext!;
  }

  /// True 1 physical pixel hairline stroke width.
  static double hairlineWidth(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return dpr > 0 ? 1.0 / dpr : 1.0;
  }

  OutlinedBorder cardShape({BorderSide side = BorderSide.none}) =>
      RoundedSuperellipseBorder(
        borderRadius: BorderRadius.circular(outerRadius),
        side: side,
      );

  OutlinedBorder innerShape({BorderSide side = BorderSide.none}) =>
      RoundedSuperellipseBorder(
        borderRadius: BorderRadius.circular(innerRadius),
        side: side,
      );

  OutlinedBorder sheetShape({BorderSide side = BorderSide.none}) =>
      RoundedSuperellipseBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(outerRadius)),
        side: side,
      );

  BorderRadius get outerBorderRadius => BorderRadius.circular(outerRadius);
  BorderRadius get innerBorderRadius => BorderRadius.circular(innerRadius);
  BorderRadius get chipBorderRadius => BorderRadius.circular(chipRadius);
  BorderRadius get pillBorderRadius =>
      BorderRadius.circular(Primitives.radius999);

  @override
  StageShapes copyWith({double? outerRadius, double? innerRadius}) =>
      StageShapes(
        outerRadius: outerRadius ?? this.outerRadius,
        innerRadius: innerRadius ?? this.innerRadius,
        chipRadius: chipRadius,
        space4: space4,
        space8: space8,
        space12: space12,
        space16: space16,
        space20: space20,
        space24: space24,
        space32: space32,
        space40: space40,
        space48: space48,
      );

  @override
  StageShapes lerp(covariant StageShapes? other, double t) {
    if (other == null) return this;
    return StageShapes(
      outerRadius: lerpDouble(outerRadius, other.outerRadius, t)!,
      innerRadius: lerpDouble(innerRadius, other.innerRadius, t)!,
      chipRadius: lerpDouble(chipRadius, other.chipRadius, t)!,
      space4: lerpDouble(space4, other.space4, t)!,
      space8: lerpDouble(space8, other.space8, t)!,
      space12: lerpDouble(space12, other.space12, t)!,
      space16: lerpDouble(space16, other.space16, t)!,
      space20: lerpDouble(space20, other.space20, t)!,
      space24: lerpDouble(space24, other.space24, t)!,
      space32: lerpDouble(space32, other.space32, t)!,
      space40: lerpDouble(space40, other.space40, t)!,
      space48: lerpDouble(space48, other.space48, t)!,
    );
  }
}
