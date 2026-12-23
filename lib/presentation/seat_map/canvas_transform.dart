import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Single shared affine transform mapping abstract venue logical coordinates
/// to child canvas pixels. Read identically by painters and hit-testers.
@immutable
final class CanvasTransform {
  const CanvasTransform({
    required this.scale,
    required this.origin,
    required this.logicalOrigin,
  });

  final double scale;
  final Offset origin;
  final Offset logicalOrigin;

  /// Maps a point in venue abstract coordinates to canvas pixel space.
  Offset toCanvas(Offset logical) => origin + (logical - logicalOrigin) * scale;

  /// Exact inverse of [toCanvas]: canvas pixel space to venue logical space.
  Offset toLogical(Offset canvasPx) =>
      logicalOrigin + (canvasPx - origin) / scale;

  /// Fits [logicalRect] uniformly inside [canvasSize] with centering padding.
  factory CanvasTransform.fit(Size canvasSize, Rect logicalRect) {
    final safeW = math.max(1.0, logicalRect.width);
    final safeH = math.max(1.0, logicalRect.height);
    final scale = math.min(
      canvasSize.width / safeW,
      canvasSize.height / safeH,
    );
    final drawnW = safeW * scale;
    final drawnH = safeH * scale;
    return CanvasTransform(
      scale: scale,
      origin: Offset(
        (canvasSize.width - drawnW) / 2,
        (canvasSize.height - drawnH) / 2,
      ),
      logicalOrigin: logicalRect.topLeft,
    );
  }

  /// Computes a [Matrix4] that centers and frames [logicalTarget] within
  /// [viewportSize], clamped to [minScale]..[maxScale].
  Matrix4 matrixToFocus(
    Rect logicalTarget, {
    required Size viewportSize,
    required double minScale,
    required double maxScale,
    double paddingFactor = 1.6,
  }) {
    final canvasTopLeft = toCanvas(logicalTarget.topLeft);
    final canvasBottomRight = toCanvas(logicalTarget.bottomRight);
    final canvasRect = Rect.fromPoints(canvasTopLeft, canvasBottomRight);
    final targetW = math.max(24.0, canvasRect.width * paddingFactor);
    final targetH = math.max(24.0, canvasRect.height * paddingFactor);
    final desiredScale = math.min(
      viewportSize.width / targetW,
      viewportSize.height / targetH,
    );
    final zoom = desiredScale.clamp(minScale, maxScale);
    final cx = canvasRect.center.dx;
    final cy = canvasRect.center.dy;
    final tx = viewportSize.width / 2 - cx * zoom;
    final ty = viewportSize.height / 2 - cy * zoom;
    return Matrix4.identity()
      ..translateByDouble(tx, ty, 0, 1)
      ..scaleByDouble(zoom, zoom, 1, 1);
  }

  /// Computes a [Matrix4] centered on a single [canvasPoint] at [zoom].
  Matrix4 matrixToZoomAt(
    Offset canvasPoint, {
    required Size viewportSize,
    required double zoom,
  }) {
    final tx = viewportSize.width / 2 - canvasPoint.dx * zoom;
    final ty = viewportSize.height / 2 - canvasPoint.dy * zoom;
    return Matrix4.identity()
      ..translateByDouble(tx, ty, 0, 1)
      ..scaleByDouble(zoom, zoom, 1, 1);
  }

  /// Maps a viewport pixel coordinate into logical venue coordinates by
  /// inverting the interactive camera matrix, then inverting [this].
  Offset viewportToLogical(Offset viewportPx, Matrix4 cameraMatrix) {
    final inv = Matrix4.tryInvert(cameraMatrix);
    if (inv == null) return toLogical(viewportPx);
    final canvasPt = MatrixUtils.transformPoint(inv, viewportPx);
    return toLogical(canvasPt);
  }

  @override
  bool operator ==(Object other) =>
      other is CanvasTransform &&
      other.scale == scale &&
      other.origin == origin &&
      other.logicalOrigin == logicalOrigin;

  @override
  int get hashCode => Object.hash(scale, origin, logicalOrigin);
}
