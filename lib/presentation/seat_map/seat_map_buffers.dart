import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/painting.dart';

import '../../app/theme/stage_colors.dart';
import '../../domain/tier.dart';
import 'seat_map_scene.dart';

/// Pre-allocated point buffers reused across [SeatMapStaticPainter.paint] calls
/// so rendering 2,880 seats allocates zero memory per frame.
final class SeatMapBuffers {
  SeatMapBuffers(int count)
    : tierPoints = [for (var i = 0; i < 4; i++) Float32List(count * 2)],
      soldPoints = Float32List(count * 2),
      blockedPoints = Float32List(count * 2),
      dimPoints = Float32List(count * 2),
      accessPoints = Float32List(count * 2),
      tierCounts = Int32List(4);

  final List<Float32List> tierPoints;
  final Float32List soldPoints;
  final Float32List blockedPoints;
  final Float32List dimPoints;
  final Float32List accessPoints;
  final Int32List tierCounts;

  static Color colorForTier(StageColors c, Tier tier) => switch (tier) {
    Tier.platinum => c.tierPlatinum,
    Tier.gold => c.tierGold,
    Tier.silver => c.tierSilver,
    Tier.bronze => c.tierBronze,
  };

  /// Fits section labels to each box's rendered width and vertical aisle gap
  /// so labels never collide with neighbors, the stage, or seats above.
  static List<({TextPainter tp, Rect logicalRect})> buildSectionTextPainters(
    SeatMapStaticScene scene,
  ) {
    final baseStyle = scene.labelStyle;
    final baseSize = baseStyle.fontSize ?? 12.0;
    final scale = scene.transform.scale;
    final maxHeightPx = math.max(5.5, scale * 22.0);
    final result = <({TextPainter tp, Rect logicalRect})>[];

    for (final sec in scene.geometry.sectionLabels) {
      final maxWidthPx = math.max(24.0, sec.rect.width * scale * 0.94);
      final probe = TextPainter(
        text: TextSpan(text: sec.label, style: baseStyle),
        textDirection: scene.textDirection,
        maxLines: 1,
      )..layout();
      final widthFactor = probe.width > 0 ? maxWidthPx / probe.width : 1.0;
      final heightFactor = probe.height > 0 ? maxHeightPx / probe.height : 1.0;
      final fitFactor = math.min(1.0, math.min(widthFactor, heightFactor));
      final fittedSize = math.max(5.0, baseSize * fitFactor);

      final tp = TextPainter(
        text: TextSpan(
          text: sec.label,
          style: baseStyle.copyWith(fontSize: fittedSize),
        ),
        textDirection: scene.textDirection,
        maxLines: 1,
      )..layout();
      result.add((tp: tp, logicalRect: sec.rect));
    }
    return result;
  }

  /// Fits the STAGE text inside the rendered stage rectangle.
  static TextPainter buildStageTextPainter(SeatMapStaticScene scene) {
    final s = scene.geometry.venue.stage;
    final baseStyle = scene.stageLabelStyle;
    final baseSize = baseStyle.fontSize ?? 12.0;
    final maxH = math.max(6.0, s.height * scene.transform.scale * 0.62);
    final maxW = math.max(24.0, s.width * scene.transform.scale * 0.72);
    final probe = TextPainter(
      text: TextSpan(text: 'STAGE', style: baseStyle),
      textDirection: scene.textDirection,
      maxLines: 1,
    )..layout();
    final factor = math.min(
      1.0,
      math.min(maxW / math.max(1.0, probe.width), maxH / math.max(1.0, probe.height)),
    );
    return TextPainter(
      text: TextSpan(
        text: 'STAGE',
        style: baseStyle.copyWith(fontSize: math.max(6.0, baseSize * factor)),
      ),
      textDirection: scene.textDirection,
      maxLines: 1,
    )..layout();
  }
}
