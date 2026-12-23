import 'package:flutter/material.dart';

import '../../../app/theme/stage_colors.dart';
import '../../../app/theme/stage_shapes.dart';

/// Compact floating map control pill: Zoom in, Zoom out, and Reset view.
final class MapZoomControls extends StatelessWidget {
  const MapZoomControls({
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onReset,
    super.key,
  });

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final hairline = StageShapes.hairlineWidth(context);

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.surfaceBase,
        shape: s.innerShape(
          side: BorderSide(color: c.lineInteractive, width: hairline),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ControlIcon(
            icon: Icons.add_rounded,
            tooltip: 'Zoom in',
            onPressed: onZoomIn,
          ),
          _PillDivider(color: c.lineDecorative, thickness: hairline),
          _ControlIcon(
            icon: Icons.remove_rounded,
            tooltip: 'Zoom out',
            onPressed: onZoomOut,
          ),
          _PillDivider(color: c.lineDecorative, thickness: hairline),
          _ControlIcon(
            icon: Icons.center_focus_strong_rounded,
            tooltip: 'Reset map view',
            onPressed: onReset,
          ),
        ],
      ),
    );
  }
}

class _PillDivider extends StatelessWidget {
  const _PillDivider({required this.color, required this.thickness});

  final Color color;
  final double thickness;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: color),
      child: SizedBox(width: 20, height: thickness),
    );
  }
}

class _ControlIcon extends StatelessWidget {
  const _ControlIcon({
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
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        foregroundColor: c.inkPrimary,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        minimumSize: const Size(38, 38),
        fixedSize: const Size(38, 38),
        shape: s.innerShape(),
      ),
      icon: Icon(icon, size: 18),
    );
  }
}
