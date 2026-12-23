import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/stage_motion.dart';

/// Interactive 3D perspective tilt wrapper that reacts smoothly to touch drag
/// and optional gentle idle breathing sway. Collapses to flat under reduced motion.
final class Tilt3DCard extends StatefulWidget {
  const Tilt3DCard({
    required this.child,
    this.maxAngleRad = 0.085,
    this.idleBreath = true,
    super.key,
  });

  final Widget child;
  final double maxAngleRad;
  final bool idleBreath;

  @override
  State<Tilt3DCard> createState() => _Tilt3DCardState();
}

class _Tilt3DCardState extends State<Tilt3DCard>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _resetCtrl;
  late final AnimationController _idleCtrl;
  Offset _tilt = Offset.zero; // normalized -1..1
  Offset _resetFrom = Offset.zero;
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _resetCtrl = AnimationController(
      vsync: this,
      duration: StageMotion.defaults.medium,
    )..addListener(_onResetTick);
    _idleCtrl = AnimationController(
      vsync: this,
      duration: StageMotion.defaults.bannerAccessibleDuration,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncIdle();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _idleCtrl.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncIdle();
  }

  void _syncIdle() {
    if (!mounted) return;
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (widget.idleBreath && !reduce) {
      if (!_idleCtrl.isAnimating) unawaited(_idleCtrl.repeat());
    } else {
      _idleCtrl.stop();
      _idleCtrl.value = 0;
    }
  }

  void _onResetTick() {
    final t = StageMotion.of(context).enter.transform(_resetCtrl.value);
    setState(() => _tilt = Offset.lerp(_resetFrom, Offset.zero, t)!);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _resetCtrl.removeListener(_onResetTick);
    _resetCtrl.dispose();
    _idleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) return widget.child;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onPanStart: (_) {
        _resetCtrl.stop();
        _dragging = true;
      },
      onPanUpdate: (d) {
        final box = context.findRenderObject();
        if (box is! RenderBox || box.size.isEmpty) return;
        final nx = ((d.localPosition.dx / box.size.width) * 2 - 1).clamp(-1.0, 1.0);
        final ny = ((d.localPosition.dy / box.size.height) * 2 - 1).clamp(-1.0, 1.0);
        setState(() => _tilt = Offset(nx, ny));
      },
      onPanEnd: (_) {
        _dragging = false;
        _resetFrom = _tilt;
        _resetCtrl.duration = StageMotion.resolve(
          context,
          StageMotion.of(context).medium,
        );
        unawaited(_resetCtrl.forward(from: 0));
      },
      onPanCancel: () {
        _dragging = false;
        _resetFrom = _tilt;
        unawaited(_resetCtrl.forward(from: 0));
      },
      child: AnimatedBuilder(
        animation: _idleCtrl,
        child: widget.child,
        builder: (_, child) {
          final idleWave = widget.idleBreath && !_dragging
              ? math.sin(_idleCtrl.value * math.pi * 2) * 0.18
              : 0.0;
          final rx = -_tilt.dy * widget.maxAngleRad + idleWave * 0.04;
          final ry = _tilt.dx * widget.maxAngleRad + idleWave * 0.05;
          final matrix = Matrix4.identity()
            ..setEntry(3, 2, 0.0014)
            ..rotateX(rx)
            ..rotateY(ry);
          return Transform(
            alignment: Alignment.center,
            transform: matrix,
            child: child,
          );
        },
      ),
    );
  }
}
