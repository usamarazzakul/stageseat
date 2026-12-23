import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum StageHapticEvent { select, commit, reject, conflict, success }

/// Event-to-intensity haptic map, fired once on commit frames and gated
/// behind a single Riverpod toggle.
@immutable
class HapticTheme extends ThemeExtension<HapticTheme> {
  const HapticTheme({
    required this.onSelect,
    required this.onCommit,
    required this.onReject,
    required this.onConflict,
    required this.onSuccess,
  });

  final Future<void> Function()? onSelect;
  final Future<void> Function()? onCommit;
  final Future<void> Function()? onReject;
  final Future<void> Function()? onConflict;
  final Future<void> Function()? onSuccess;

  static const defaults = HapticTheme(
    onSelect: HapticFeedback.selectionClick,
    onCommit: HapticFeedback.lightImpact,
    onReject: HapticFeedback.lightImpact,
    onConflict: HapticFeedback.lightImpact,
    onSuccess: HapticFeedback.mediumImpact,
  );

  static HapticTheme of(BuildContext context) {
    final ext = Theme.of(context).extension<HapticTheme>();
    assert(ext != null, 'HapticTheme missing. Use buildStageTheme().');
    return ext!;
  }

  void fire(StageHapticEvent event, {required bool enabled}) {
    if (!enabled) return;
    final fn = switch (event) {
      StageHapticEvent.select => onSelect,
      StageHapticEvent.commit => onCommit,
      StageHapticEvent.reject => onReject,
      StageHapticEvent.conflict => onConflict,
      StageHapticEvent.success => onSuccess,
    };
    if (fn != null) unawaited(fn());
  }

  @override
  HapticTheme copyWith({Future<void> Function()? onSelect}) => HapticTheme(
    onSelect: onSelect ?? this.onSelect,
    onCommit: onCommit,
    onReject: onReject,
    onConflict: onConflict,
    onSuccess: onSuccess,
  );

  @override
  HapticTheme lerp(covariant HapticTheme? other, double t) {
    if (other == null) return this;
    return t < 0.5 ? this : other;
  }
}
