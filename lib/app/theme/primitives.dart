import 'package:flutter/material.dart';

/// Tier-1 design primitives named by measured value.
/// ONLY file in the repository permitted raw color, radius, duration, curve,
/// or font-size literals.
abstract final class Primitives {
  // Surfaces & neutrals (obsidian blue-black ramp)
  static const obsidian00 = Color(0xFF090B10); // L 0.0033
  static const obsidian04 = Color(0xFF11151E); // L 0.0067
  static const obsidian06 = Color(0xFF171C26); // L 0.0115
  static const obsidian08 = Color(0xFF19202D); // L 0.0138
  static const slate16 = Color(0xFF272E3E); // L 0.0273
  static const slate18 = Color(0xFF2A3346); // L 0.0330
  static const slate42 = Color(0xFF63738F); // L 0.1690
  static const slate48 = Color(0xFF6C7A93); // L 0.1921

  // Inks
  static const chalk95 = Color(0xFFF3F5FA); // L 0.9107
  static const mist76 = Color(0xFFB6C0D4); // L 0.5250
  static const mist61 = Color(0xFF8D99B2); // L 0.3095

  // Brand accent & semantics
  static const magenta52 = Color(0xFFFF3D8B); // L 0.2646 (pair with obsidian00)
  static const magenta66 = Color(0xFFFF7EB2); // L 0.3940 (text on dark)
  static const coral56 = Color(0xFFFF6B6B); // L 0.3284
  static const crimson12 = Color(0xFF36161B); // L 0.0156
  static const mint68 = Color(0xFF38D996); // L 0.5267
  static const pine14 = Color(0xFF102C23); // L 0.0209
  static const sky70 = Color(0xFF7CC4FA); // L 0.5067

  // Monotonic luminance-stepped seat tiers
  static const iris84 = Color(0xFFDEC8FF); // Platinum L 0.6406
  static const amber70 = Color(0xFFF0B840); // Gold L 0.5318
  static const steel62 = Color(0xFF6CA3D6); // Silver L 0.3424
  static const copper52 = Color(0xFFC17C4F); // Bronze L 0.2632

  // Local mock payment gateway headers (verified >= 6:1 with chalk95)
  static const berry34 = Color(0xFF9E124E); // bKash demo header
  static const rust36 = Color(0xFFB83D0E); // Nagad demo header
  static const plum34 = Color(0xFF6E2578); // Rocket demo header

  // Glow / scrim alpha colors (computed from measured primitives)
  static const magentaGlow28 = Color(0x47FF3D8B);
  static const stageLight18 = Color(0x2EFF3D8B);
  static const stageLight08 = Color(0x14DEC8FF);
  static const beamMagenta16 = Color(0x29FF3D8B);
  static const beamIris12 = Color(0x1FDEC8FF);
  static const beamAmber08 = Color(0x14F0B840);
  static const scrim65 = Color(0xA6090B10);
  static const scrim82 = Color(0xD1090B10);
  static const previewFill32 = Color(0x52FF7EB2);

  // Spacing scale (4 dp grid)
  static const space4 = 4.0;
  static const space8 = 8.0;
  static const space12 = 12.0;
  static const space16 = 16.0;
  static const space20 = 20.0;
  static const space24 = 24.0;
  static const space32 = 32.0;
  static const space40 = 40.0;
  static const space48 = 48.0;

  // Radii (dp)
  static const radius20 = 20.0;
  static const radius16 = 16.0;
  static const radius12 = 12.0;
  static const radius8 = 8.0;
  static const radius999 = 999.0;

  // Motion durations
  static const ms0 = Duration.zero;
  static const ms140 = Duration(milliseconds: 140);
  static const ms200 = Duration(milliseconds: 200);
  static const ms220 = Duration(milliseconds: 220);
  static const ms320 = Duration(milliseconds: 320);
  static const ms480 = Duration(milliseconds: 480);
  static const ms2600 = Duration(milliseconds: 2600);
  static const ms5000 = Duration(milliseconds: 5000);

  // Curves
  static const easeOutCubic = Curves.easeOutCubic;
  static const easeInCubic = Curves.easeInCubic;
  static const easeInOutCubic = Curves.easeInOutCubic;

  // Font families & sizes
  static const displayFamily = 'SpaceGrotesk';
  static const bodyFamily = 'Inter';
  static const fontCascade = <String>['Inter', 'sans-serif'];

  static const typeDisplaySmall = 32.0;
  static const typeHeadlineSmall = 22.0;
  static const typeTitleMedium = 16.0;
  static const typeBodyMedium = 14.0;
  static const typeLabelMedium = 12.0;
}
