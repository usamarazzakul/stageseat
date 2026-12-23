import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'haptic_theme.dart';
import 'stage_colors.dart';
import 'stage_motion.dart';
import 'stage_shapes.dart';
import 'stage_typography.dart';

/// Hand-authored dark ThemeData for Arena After Dark.
/// Never uses ColorScheme.fromSeed or dynamic_color.
ThemeData buildStageTheme() {
  const c = StageColors.dark;
  const s = StageShapes.defaults;
  final textTheme = StageTypography.build(c);

  final scheme = ColorScheme.dark(
    primary: c.accent,
    onPrimary: c.onAccent,
    secondary: c.accentText,
    onSecondary: c.onAccent,
    surface: c.surfaceBase,
    onSurface: c.inkPrimary,
    surfaceContainerLowest: c.voidCanvas,
    surfaceContainerLow: c.surfaceBase,
    surfaceContainer: c.surfaceRaised,
    surfaceContainerHigh: c.surfaceRaised,
    surfaceContainerHighest: c.surfaceRaised,
    onSurfaceVariant: c.inkSecondary,
    outline: c.lineInteractive,
    outlineVariant: c.lineDecorative,
    error: c.danger,
    onError: c.onAccent,
    errorContainer: c.dangerSurface,
    onErrorContainer: c.inkPrimary,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.voidCanvas,
    textTheme: textTheme,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
    extensions: const <ThemeExtension<dynamic>>[
      StageColors.dark,
      StageMotion.defaults,
      StageShapes.defaults,
      HapticTheme.defaults,
    ],
    appBarTheme: AppBarTheme(
      backgroundColor: c.voidCanvas,
      foregroundColor: c.inkPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle: textTheme.titleMedium,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        disabledBackgroundColor: c.seatSold,
        disabledForegroundColor: c.inkMuted,
        minimumSize: const Size(48, 48),
        padding: EdgeInsets.symmetric(horizontal: s.space20, vertical: s.space12),
        shape: s.innerShape(),
        textStyle: textTheme.titleMedium,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.inkPrimary,
        side: BorderSide(color: c.lineInteractive),
        minimumSize: const Size(48, 48),
        padding: EdgeInsets.symmetric(horizontal: s.space16, vertical: s.space12),
        shape: s.innerShape(),
        textStyle: textTheme.labelMedium,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.accentText,
        minimumSize: const Size(48, 48),
        textStyle: textTheme.labelMedium,
      ),
    ),
    dividerTheme: DividerThemeData(
      color: c.lineDecorative,
      thickness: 1,
      space: 1,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surfaceBase,
      surfaceTintColor: Colors.transparent,
      shape: s.sheetShape(),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surfaceRaised,
      surfaceTintColor: Colors.transparent,
      shape: s.cardShape(side: BorderSide(color: c.lineInteractive)),
      titleTextStyle: textTheme.headlineSmall,
      contentTextStyle: textTheme.bodyMedium,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.surfaceRaised,
      selectedColor: c.accent,
      disabledColor: c.seatBlocked,
      side: BorderSide(color: c.lineInteractive),
      shape: s.innerShape(),
      labelStyle: textTheme.labelMedium!,
      padding: EdgeInsets.symmetric(horizontal: s.space8, vertical: s.space4),
    ),
  );
}
