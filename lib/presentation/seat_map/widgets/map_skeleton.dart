import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme/stage_colors.dart';
import '../../../app/theme/stage_motion.dart';
import '../../../app/theme/stage_shapes.dart';

/// Delayed 9-section arena skeleton matching the real venue layout.
/// Avoids flashing on fast loads and never uses a full-screen spinner.
final class MapSkeleton extends StatefulWidget {
  const MapSkeleton({super.key});

  @override
  State<MapSkeleton> createState() => _MapSkeletonState();
}

class _MapSkeletonState extends State<MapSkeleton> {
  bool _visible = false;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _delayTimer = Timer(StageMotion.defaults.skeletonDelay, () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    final c = StageColors.of(context);
    final s = StageShapes.of(context);

    Widget block(double flexW, double h) => Expanded(
      flex: (flexW * 10).round(),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: c.surfaceBase,
          shape: s.innerShape(side: BorderSide(color: c.lineDecorative)),
        ),
        child: SizedBox(height: h),
      ),
    );

    return Semantics(
      label: 'Loading seating chart',
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(s.space24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: c.surfaceRaised,
                  shape: s.innerShape(side: BorderSide(color: c.lineDecorative)),
                ),
                child: const SizedBox(width: 180, height: 32),
              ),
              SizedBox(height: s.space20),
              Row(children: [block(1, 72), SizedBox(width: s.space8), block(1, 72), SizedBox(width: s.space8), block(1, 72)]),
              SizedBox(height: s.space12),
              Row(children: [block(1, 88), SizedBox(width: s.space8), block(1.6, 88), SizedBox(width: s.space8), block(1, 88)]),
              SizedBox(height: s.space12),
              Row(children: [block(1.2, 100), SizedBox(width: s.space8), block(1.8, 100), SizedBox(width: s.space8), block(1.2, 100)]),
            ],
          ),
        ),
      ),
    );
  }
}
