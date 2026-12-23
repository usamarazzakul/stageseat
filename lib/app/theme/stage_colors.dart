import 'package:flutter/material.dart';

import 'primitives.dart';

/// Tier-2 semantic color slots for Arena After Dark.
/// Widgets read these slots, never Tier-1 primitives.
@immutable
class StageColors extends ThemeExtension<StageColors> {
  const StageColors({
    required this.voidCanvas,
    required this.surfaceBase,
    required this.surfaceRaised,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.inkMuted,
    required this.lineDecorative,
    required this.lineInteractive,
    required this.accent,
    required this.onAccent,
    required this.accentText,
    required this.accentGlow,
    required this.stageGlowWarm,
    required this.stageGlowCool,
    required this.beamMagenta,
    required this.beamIris,
    required this.beamAmber,
    required this.previewFill,
    required this.scrim,
    required this.scrimHeavy,
    required this.tierPlatinum,
    required this.tierGold,
    required this.tierSilver,
    required this.tierBronze,
    required this.onTier,
    required this.seatSold,
    required this.seatBlocked,
    required this.seatBlockedMark,
    required this.danger,
    required this.dangerSurface,
    required this.success,
    required this.successSurface,
    required this.warning,
    required this.info,
    required this.payBkash,
    required this.payNagad,
    required this.payRocket,
  });

  final Color voidCanvas;
  final Color surfaceBase;
  final Color surfaceRaised;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color inkMuted;
  final Color lineDecorative;
  final Color lineInteractive;
  final Color accent;
  final Color onAccent;
  final Color accentText;
  final Color accentGlow;
  final Color stageGlowWarm;
  final Color stageGlowCool;
  final Color beamMagenta;
  final Color beamIris;
  final Color beamAmber;
  final Color previewFill;
  final Color scrim;
  final Color scrimHeavy;
  final Color tierPlatinum;
  final Color tierGold;
  final Color tierSilver;
  final Color tierBronze;
  final Color onTier;
  final Color seatSold;
  final Color seatBlocked;
  final Color seatBlockedMark;
  final Color danger;
  final Color dangerSurface;
  final Color success;
  final Color successSurface;
  final Color warning;
  final Color info;
  final Color payBkash;
  final Color payNagad;
  final Color payRocket;

  static const dark = StageColors(
    voidCanvas: Primitives.obsidian00,
    surfaceBase: Primitives.obsidian04,
    surfaceRaised: Primitives.obsidian08,
    inkPrimary: Primitives.chalk95,
    inkSecondary: Primitives.mist76,
    inkMuted: Primitives.mist61,
    lineDecorative: Primitives.slate18,
    lineInteractive: Primitives.slate42,
    accent: Primitives.magenta52,
    onAccent: Primitives.obsidian00,
    accentText: Primitives.magenta66,
    accentGlow: Primitives.magentaGlow28,
    stageGlowWarm: Primitives.stageLight18,
    stageGlowCool: Primitives.stageLight08,
    beamMagenta: Primitives.beamMagenta16,
    beamIris: Primitives.beamIris12,
    beamAmber: Primitives.beamAmber08,
    previewFill: Primitives.previewFill32,
    scrim: Primitives.scrim65,
    scrimHeavy: Primitives.scrim82,
    tierPlatinum: Primitives.iris84,
    tierGold: Primitives.amber70,
    tierSilver: Primitives.steel62,
    tierBronze: Primitives.copper52,
    onTier: Primitives.obsidian00,
    seatSold: Primitives.slate16,
    seatBlocked: Primitives.obsidian06,
    seatBlockedMark: Primitives.slate48,
    danger: Primitives.coral56,
    dangerSurface: Primitives.crimson12,
    success: Primitives.mint68,
    successSurface: Primitives.pine14,
    warning: Primitives.amber70,
    info: Primitives.sky70,
    payBkash: Primitives.berry34,
    payNagad: Primitives.rust36,
    payRocket: Primitives.plum34,
  );

  static StageColors of(BuildContext context) {
    final ext = Theme.of(context).extension<StageColors>();
    assert(ext != null, 'StageColors missing. Use buildStageTheme().');
    return ext!;
  }

  @override
  StageColors copyWith({Color? accent, Color? surfaceBase}) => StageColors(
    voidCanvas: voidCanvas,
    surfaceBase: surfaceBase ?? this.surfaceBase,
    surfaceRaised: surfaceRaised,
    inkPrimary: inkPrimary,
    inkSecondary: inkSecondary,
    inkMuted: inkMuted,
    lineDecorative: lineDecorative,
    lineInteractive: lineInteractive,
    accent: accent ?? this.accent,
    onAccent: onAccent,
    accentText: accentText,
    accentGlow: accentGlow,
    stageGlowWarm: stageGlowWarm,
    stageGlowCool: stageGlowCool,
    beamMagenta: beamMagenta,
    beamIris: beamIris,
    beamAmber: beamAmber,
    previewFill: previewFill,
    scrim: scrim,
    scrimHeavy: scrimHeavy,
    tierPlatinum: tierPlatinum,
    tierGold: tierGold,
    tierSilver: tierSilver,
    tierBronze: tierBronze,
    onTier: onTier,
    seatSold: seatSold,
    seatBlocked: seatBlocked,
    seatBlockedMark: seatBlockedMark,
    danger: danger,
    dangerSurface: dangerSurface,
    success: success,
    successSurface: successSurface,
    warning: warning,
    info: info,
    payBkash: payBkash,
    payNagad: payNagad,
    payRocket: payRocket,
  );

  @override
  StageColors lerp(covariant StageColors? other, double t) {
    if (other == null) return this;
    Color lc(Color a, Color b) => Color.lerp(a, b, t)!;
    return StageColors(
      voidCanvas: lc(voidCanvas, other.voidCanvas),
      surfaceBase: lc(surfaceBase, other.surfaceBase),
      surfaceRaised: lc(surfaceRaised, other.surfaceRaised),
      inkPrimary: lc(inkPrimary, other.inkPrimary),
      inkSecondary: lc(inkSecondary, other.inkSecondary),
      inkMuted: lc(inkMuted, other.inkMuted),
      lineDecorative: lc(lineDecorative, other.lineDecorative),
      lineInteractive: lc(lineInteractive, other.lineInteractive),
      accent: lc(accent, other.accent),
      onAccent: lc(onAccent, other.onAccent),
      accentText: lc(accentText, other.accentText),
      accentGlow: lc(accentGlow, other.accentGlow),
      stageGlowWarm: lc(stageGlowWarm, other.stageGlowWarm),
      stageGlowCool: lc(stageGlowCool, other.stageGlowCool),
      beamMagenta: lc(beamMagenta, other.beamMagenta),
      beamIris: lc(beamIris, other.beamIris),
      beamAmber: lc(beamAmber, other.beamAmber),
      previewFill: lc(previewFill, other.previewFill),
      scrim: lc(scrim, other.scrim),
      scrimHeavy: lc(scrimHeavy, other.scrimHeavy),
      tierPlatinum: lc(tierPlatinum, other.tierPlatinum),
      tierGold: lc(tierGold, other.tierGold),
      tierSilver: lc(tierSilver, other.tierSilver),
      tierBronze: lc(tierBronze, other.tierBronze),
      onTier: lc(onTier, other.onTier),
      seatSold: lc(seatSold, other.seatSold),
      seatBlocked: lc(seatBlocked, other.seatBlocked),
      seatBlockedMark: lc(seatBlockedMark, other.seatBlockedMark),
      danger: lc(danger, other.danger),
      dangerSurface: lc(dangerSurface, other.dangerSurface),
      success: lc(success, other.success),
      successSurface: lc(successSurface, other.successSurface),
      warning: lc(warning, other.warning),
      info: lc(info, other.info),
      payBkash: lc(payBkash, other.payBkash),
      payNagad: lc(payNagad, other.payNagad),
      payRocket: lc(payRocket, other.payRocket),
    );
  }
}
