import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stageseat/app/theme/stage_colors.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  const c = StageColors.dark;

  group('Arena After Dark WCAG 2.2 AA contrast', () {
    test('primary, secondary, and muted inks clear 4.5:1 on all surfaces', () {
      for (final bg in [c.voidCanvas, c.surfaceBase, c.surfaceRaised]) {
        expect(_contrastRatio(c.inkPrimary, bg), greaterThanOrEqualTo(4.5));
        expect(_contrastRatio(c.inkSecondary, bg), greaterThanOrEqualTo(4.5));
        expect(_contrastRatio(c.inkMuted, bg), greaterThanOrEqualTo(4.5));
      }
    });

    test('onAccent on magenta accent clears 4.5:1 (never white)', () {
      expect(_contrastRatio(c.onAccent, c.accent), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(c.accent, c.voidCanvas), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(c.accent, c.surfaceBase), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(c.accent, c.surfaceRaised), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(c.accentText, c.surfaceRaised), greaterThanOrEqualTo(4.5));
    });

    test('semantic feedback and interactive borders clear AA floors', () {
      expect(_contrastRatio(c.danger, c.dangerSurface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(c.success, c.successSurface), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(c.info, c.surfaceBase), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(c.lineInteractive, c.surfaceBase), greaterThanOrEqualTo(3.0));
      expect(_contrastRatio(c.lineInteractive, c.surfaceRaised), greaterThanOrEqualTo(3.0));
      expect(_contrastRatio(c.seatBlockedMark, c.seatBlocked), greaterThanOrEqualTo(3.0));
      expect(_contrastRatio(c.inkPrimary, c.payBkash), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(c.inkPrimary, c.payNagad), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(c.inkPrimary, c.payRocket), greaterThanOrEqualTo(4.5));
    });

    test('tier luminances step monotonically downward (grayscale safe)', () {
      final p = c.tierPlatinum.computeLuminance();
      final g = c.tierGold.computeLuminance();
      final s = c.tierSilver.computeLuminance();
      final b = c.tierBronze.computeLuminance();
      expect(p, greaterThan(g));
      expect(g, greaterThan(s));
      expect(s, greaterThan(b));
      for (final tc in [c.tierPlatinum, c.tierGold, c.tierSilver, c.tierBronze]) {
        expect(_contrastRatio(c.onTier, tc), greaterThanOrEqualTo(4.5));
      }
    });
  });
}
