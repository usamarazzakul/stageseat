import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/stage_colors.dart';
import '../../app/theme/stage_motion.dart';
import '../../app/theme/stage_typography.dart';
import '../../core/constants.dart';
import '../../data/venue_status_store.dart';
import '../../domain/tier.dart';
import '../../domain/venue.dart';
import 'canvas_transform.dart';
import 'seat_hit_tester.dart';
import 'seat_map_dynamic_painter.dart';
import 'seat_map_scene.dart';
import 'seat_map_static_painter.dart';

/// Two-layer interactive venue map wrapped in separate [RepaintBoundary] widgets.
/// Uses one shared [CanvasTransform] for both painters and the O(1) spatial grid.
final class SeatMapCanvas extends ConsumerStatefulWidget {
  const SeatMapCanvas({
    required this.venue,
    required this.store,
    required this.transformController,
    required this.selectedIds,
    required this.previewIds,
    required this.lostIds,
    required this.highlightedTier,
    required this.accessibleOnly,
    required this.onSeatTap,
    required this.onCameraResetRequested,
    required this.onViewportChanged,
    super.key,
  });

  final Venue venue;
  final VenueStatusStore store;
  final TransformationController transformController;
  final List<String> selectedIds;
  final List<String> previewIds;
  final List<String> lostIds;
  final Tier? highlightedTier;
  final bool accessibleOnly;
  final ValueChanged<String> onSeatTap;
  final VoidCallback onCameraResetRequested;
  final ValueChanged<Size> onViewportChanged;

  @override
  ConsumerState<SeatMapCanvas> createState() => _SeatMapCanvasState();
}

class _SeatMapCanvasState extends ConsumerState<SeatMapCanvas>
    with TickerProviderStateMixin {
  late SeatMapGeometry _geometry;
  late SeatHitTester _hitTester;
  late AnimationController _popController;
  late AnimationController _pulseController;
  late AnimationController _flashController;
  late Listenable _dynamicRepaint;
  StreamSubscription<SeatSoldEvent>? _soldSub;
  final Map<int, double> _justSold = <int, double>{};
  int _lodBucket = 0;
  CanvasTransform? _lastTransform;
  Size _lastViewport = Size.zero;
  Offset? _pendingDoubleTapPos;

  @override
  void initState() {
    super.initState();
    _geometry = SeatMapGeometry(widget.venue);
    _hitTester = SeatHitTester(widget.venue);
    _popController = AnimationController(
      vsync: this,
      duration: StageMotion.defaults.micro,
      value: 1.0,
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: StageMotion.defaults.long,
    );
    _flashController = AnimationController(
      vsync: this,
      duration: StageMotion.defaults.short,
    )..addListener(_onFlashTick);
    _dynamicRepaint = Listenable.merge([
      _popController,
      _pulseController,
      _flashController,
    ]);
    widget.transformController.addListener(_onCameraChanged);
    _soldSub = widget.store.soldEvents.listen(_onSeatSold);
    if (widget.lostIds.isNotEmpty) _syncPulse();
  }

  @override
  void didUpdateWidget(SeatMapCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.venue, widget.venue)) {
      _geometry = SeatMapGeometry(widget.venue);
      _hitTester = SeatHitTester(widget.venue);
    }
    if (!identical(oldWidget.store, widget.store)) {
      unawaited(_soldSub?.cancel());
      _soldSub = widget.store.soldEvents.listen(_onSeatSold);
    }
    if (widget.selectedIds.length > oldWidget.selectedIds.length) {
      final d = StageMotion.resolve(context, StageMotion.of(context).micro);
      if (d > Duration.zero) {
        _popController.duration = d;
        unawaited(_popController.forward(from: 0));
      } else {
        _popController.value = 1.0;
      }
    }
    if (widget.lostIds.isNotEmpty != oldWidget.lostIds.isNotEmpty) {
      _syncPulse();
    }
  }

  void _syncPulse() {
    final reduce = mounted && MediaQuery.disableAnimationsOf(context);
    if (widget.lostIds.isNotEmpty && !reduce) {
      unawaited(_pulseController.repeat());
    } else {
      _pulseController.stop();
      _pulseController.value = 0.5;
    }
  }

  void _onSeatSold(SeatSoldEvent event) {
    if (!mounted || MediaQuery.disableAnimationsOf(context)) return;
    _justSold[event.seatIndex] = 0;
    final d = StageMotion.resolve(context, StageMotion.of(context).short);
    if (d > Duration.zero) {
      _flashController.duration = d;
      unawaited(_flashController.forward(from: 0));
    }
  }

  void _onFlashTick() {
    final t = _flashController.value;
    if (t >= 1.0) {
      _justSold.clear();
    } else {
      for (final k in _justSold.keys) {
        _justSold[k] = t;
      }
    }
  }

  void _onCameraChanged() {
    final scale = widget.transformController.value.getMaxScaleOnAxis();
    final bucket = scale >= AppConstants.seatLodLabelScale
        ? 2
        : (scale >= AppConstants.seatLodDetailScale ? 1 : 0);
    if (bucket != _lodBucket && mounted) {
      setState(() => _lodBucket = bucket);
    }
  }

  @override
  void dispose() {
    unawaited(_soldSub?.cancel());
    widget.transformController.removeListener(_onCameraChanged);
    _flashController.removeListener(_onFlashTick);
    _popController.dispose();
    _pulseController.dispose();
    _flashController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final tTheme = Theme.of(context).textTheme;
    final dir = Directionality.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce && _pulseController.isAnimating) {
      _pulseController.stop();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = Size(
          math.max(1.0, constraints.maxWidth),
          math.max(1.0, constraints.maxHeight),
        );
        if (viewport != _lastViewport) {
          _lastViewport = viewport;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) widget.onViewportChanged(viewport);
          });
        }
        final transform = CanvasTransform.fit(viewport, _geometry.logicalRect);
        _lastTransform = transform;

        final staticScene = SeatMapStaticScene(
          geometry: _geometry,
          transform: transform,
          colors: c,
          lodBucket: _lodBucket,
          textDirection: dir,
          highlightedTier: widget.highlightedTier,
          accessibleOnly: widget.accessibleOnly,
          labelStyle: StageTypography.tabular(
            tTheme.labelMedium?.copyWith(
              color: c.inkSecondary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
          stageLabelStyle: StageTypography.tabular(
            tTheme.labelMedium?.copyWith(
              color: c.inkPrimary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.8,
            ),
          ),
        );

        final dynamicScene = SeatMapDynamicScene(
          geometry: _geometry,
          transform: transform,
          colors: c,
          selectedIndices: [
            for (final id in widget.selectedIds)
              ?widget.venue.seatIndexById[id],
          ],
          previewIndices: [
            for (final id in widget.previewIds)
              ?widget.venue.seatIndexById[id],
          ],
          lostIndices: [
            for (final id in widget.lostIds)
              ?widget.venue.seatIndexById[id],
          ],
          justSoldIndices: _justSold,
          reduceMotion: reduce,
          pulsePhase: _pulseController,
          popPhase: _popController,
        );

        return Semantics(
          label:
              'Interactive arena seating map with ${widget.venue.seats.length} '
              'seats. ${widget.selectedIds.length} selected. Use the Seat '
              'List button for accessible selection.',
          child: ExcludeSemantics(
            child: InteractiveViewer(
              transformationController: widget.transformController,
              minScale: AppConstants.mapMinScale,
              maxScale: AppConstants.mapMaxScale,
              boundaryMargin: const EdgeInsets.all(64),
              constrained: false,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => _handleTap(d.localPosition, transform),
                onDoubleTapDown: (d) => _pendingDoubleTapPos = d.localPosition,
                onDoubleTap: () {
                  final pos = _pendingDoubleTapPos;
                  if (pos != null) _handleDoubleTap(pos);
                },
                child: SizedBox(
                  width: viewport.width,
                  height: viewport.height,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      RepaintBoundary(
                        child: CustomPaint(
                          isComplex: true,
                          willChange: false,
                          painter: SeatMapStaticPainter(
                            scene: staticScene,
                            store: widget.store,
                          ),
                        ),
                      ),
                      RepaintBoundary(
                        child: CustomPaint(
                          isComplex: false,
                          willChange: true,
                          painter: SeatMapDynamicPainter(
                            scene: dynamicScene,
                            repaint: _dynamicRepaint,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _handleTap(Offset localCanvasPos, CanvasTransform transform) {
    final logical = transform.toLogical(localCanvasPos);
    final idx = _hitTester.hitTestLogical(logical);
    if (idx == null) return;
    widget.onSeatTap(widget.venue.seats[idx].id);
  }

  void _handleDoubleTap(Offset localCanvasPos) {
    final t = _lastTransform;
    if (t == null) return;
    final currentScale = widget.transformController.value.getMaxScaleOnAxis();
    if (currentScale > AppConstants.mapDoubleTapScale * 0.75) {
      widget.onCameraResetRequested();
      return;
    }
    widget.transformController.value = t.matrixToZoomAt(
      localCanvasPos,
      viewportSize: _lastViewport,
      zoom: AppConstants.mapDoubleTapScale,
    );
  }
}
