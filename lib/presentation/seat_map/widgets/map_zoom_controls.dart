import 'package:flutter/material.dart';

import '../../../app/theme/stage_colors.dart';
import '../../../app/theme/stage_shapes.dart';
import '../../../core/constants.dart';

/// Compact floating zoom-in and zoom-out pill with 48 dp touch targets.
final class MapZoomControls extends StatelessWidget {
  const MapZoomControls({
    required this.onZoomIn,
    required this.onZoomOut,
    super.key,
  });

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.surfaceBase,
        shape: s.innerShape(side: BorderSide(color: c.lineInteractive)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ZoomButton(
            icon: Icons.add,
            tooltip: 'Zoom in',
            onPressed: onZoomIn,
          ),
          DecoratedBox(
            decoration: BoxDecoration(color: c.lineDecorative),
            child: const SizedBox(width: 32, height: 1),
          ),
          _ZoomButton(
            icon: Icons.remove,
            tooltip: 'Zoom out',
            onPressed: onZoomOut,
          ),
        ],
      ),
    );
  }
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        foregroundColor: c.inkPrimary,
        minimumSize: const Size(
          AppConstants.minTouchTarget,
          AppConstants.minTouchTarget,
        ),
        shape: s.innerShape(),
      ),
      icon: Icon(icon, size: 22),
    );
  }
}
