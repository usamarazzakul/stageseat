import 'package:flutter/material.dart';

import 'primitives.dart';

/// Named motion durations and curves for Arena After Dark.
@immutable
class StageMotion extends ThemeExtension<StageMotion> {
  const StageMotion({
    required this.instant,
    required this.micro,
    required this.skeletonDelay,
    required this.short,
    required this.medium,
    required this.long,
    required this.toastDuration,
    required this.bannerAccessibleDuration,
    required this.enter,
    required this.exit,
    required this.standard,
  });

  final Duration instant;
  final Duration micro;
  final Duration skeletonDelay;
  final Duration short;
  final Duration medium;
  final Duration long;
  final Duration toastDuration;
  final Duration bannerAccessibleDuration;
  final Curve enter;
  final Curve exit;
  final Curve standard;

  static const defaults = StageMotion(
    instant: Primitives.ms0,
    micro: Primitives.ms140,
    skeletonDelay: Primitives.ms200,
    short: Primitives.ms220,
    medium: Primitives.ms320,
    long: Primitives.ms480,
    toastDuration: Primitives.ms2600,
    bannerAccessibleDuration: Primitives.ms5000,
    enter: Primitives.easeOutCubic,
    exit: Primitives.easeInCubic,
    standard: Primitives.easeInOutCubic,
  );

  static StageMotion of(BuildContext context) {
    final ext = Theme.of(context).extension<StageMotion>();
    assert(ext != null, 'StageMotion missing. Use buildStageTheme().');
    return ext!;
  }

  /// Collapses any animation duration to zero under OS reduced motion.
  static Duration resolve(BuildContext context, Duration full) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : full;

  @override
  StageMotion copyWith({Duration? medium}) => StageMotion(
    instant: instant,
    micro: micro,
    skeletonDelay: skeletonDelay,
    short: short,
    medium: medium ?? this.medium,
    long: long,
    toastDuration: toastDuration,
    bannerAccessibleDuration: bannerAccessibleDuration,
    enter: enter,
    exit: exit,
    standard: standard,
  );

  @override
  StageMotion lerp(covariant StageMotion? other, double t) {
    if (other == null) return this;
    // Motion tokens snap deliberately at midpoint to avoid mid-flight jitter.
    return t < 0.5 ? this : other;
  }
}
