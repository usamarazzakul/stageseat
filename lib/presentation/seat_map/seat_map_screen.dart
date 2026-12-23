import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/haptic_theme.dart';
import '../../app/theme/stage_colors.dart';
import '../../app/theme/stage_motion.dart';
import '../../app/theme/stage_shapes.dart';
import '../../core/constants.dart';
import '../../core/result.dart';
import '../../core/utils/formatters.dart';
import '../../data/demand_simulator.dart';
import '../../domain/seat_finder.dart';
import '../../domain/selection_rules.dart';
import '../../domain/tier.dart';
import '../../domain/venue.dart';
import '../checkout/checkout_screen.dart';
import '../state/conflict_notifier.dart';
import '../state/map_filter_notifier.dart';
import '../state/saved_tickets_provider.dart';
import '../state/selection_notifier.dart';
import '../state/venue_providers.dart';
import '../tickets/my_tickets_screen.dart';
import 'canvas_transform.dart';
import 'seat_map_canvas.dart';
import 'widgets/accessible_seat_picker_sheet.dart';
import 'widgets/conflict_banner.dart';
import 'widgets/map_skeleton.dart';
import 'widgets/map_zoom_controls.dart';
import 'widgets/preview_action_bar.dart';
import 'widgets/selection_summary_panel.dart';
import 'widgets/tier_legend_bar.dart';

/// Main interactive seat selection screen.
/// Adapts between phone bottom bar/sheet and tablet side-by-side layout at 840 dp.
final class SeatMapScreen extends ConsumerStatefulWidget {
  const SeatMapScreen({super.key});

  @override
  ConsumerState<SeatMapScreen> createState() => _SeatMapScreenState();
}

class _SeatMapScreenState extends ConsumerState<SeatMapScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  final TransformationController _camera = TransformationController();
  late final AnimationController _cameraAnim;
  Matrix4Tween? _cameraTween;
  Size _viewportSize = Size.zero;
  String? _inlineFeedback;
  Timer? _feedbackTimer;
  DemandSimulator? _simulator;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cameraAnim = AnimationController(
      vsync: this,
      duration: StageMotion.defaults.medium,
    )..addListener(_onCameraTick);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _simulator = ref.read(demandSimulatorProvider);
      _simulator?.start();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final sim = _simulator ?? ref.read(demandSimulatorProvider);
    _simulator = sim;
    if (state == AppLifecycleState.resumed) {
      ref.read(conflictProvider.notifier).reconcileWithStore();
      sim?.start();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      sim?.pause();
    }
  }

  void _onCameraTick() {
    final tween = _cameraTween;
    if (tween == null) return;
    _camera.value = tween.transform(
      StageMotion.of(context).standard.transform(_cameraAnim.value),
    );
  }

  void _animateCameraTo(Matrix4 target) {
    final dur = StageMotion.resolve(context, StageMotion.of(context).medium);
    if (dur == Duration.zero) {
      _camera.value = target;
      return;
    }
    _cameraTween = Matrix4Tween(begin: _camera.value.clone(), end: target);
    _cameraAnim.duration = dur;
    unawaited(_cameraAnim.forward(from: 0));
  }

  void _resetCamera() => _animateCameraTo(Matrix4.identity());

  void _zoomBy(double factor) {
    if (_viewportSize == Size.zero) return;
    final matrix = _camera.value;
    final currentScale = matrix.getMaxScaleOnAxis();
    final targetScale = (currentScale * factor).clamp(
      AppConstants.mapMinScale,
      AppConstants.mapMaxScale,
    );
    if ((targetScale - currentScale).abs() < 0.01) return;
    final center = Offset(_viewportSize.width / 2, _viewportSize.height / 2);
    final inv = Matrix4.tryInvert(matrix);
    final canvasCenter = inv != null
        ? MatrixUtils.transformPoint(inv, center)
        : center;
    final tx = center.dx - canvasCenter.dx * targetScale;
    final ty = center.dy - canvasCenter.dy * targetScale;
    _animateCameraTo(
      Matrix4.identity()
        ..translateByDouble(tx, ty, 0, 1)
        ..scaleByDouble(targetScale, targetScale, 1, 1),
    );
    HapticTheme.of(context).fire(
      StageHapticEvent.select,
      enabled: ref.read(hapticsEnabledProvider),
    );
  }

  void _focusSeats(Venue venue, List<String> seatIds) {
    if (seatIds.isEmpty || _viewportSize == Size.zero) return;
    final rects = <double>[];
    var minX = double.infinity, minY = double.infinity;
    var maxX = double.negativeInfinity, maxY = double.negativeInfinity;
    for (final id in seatIds) {
      final s = venue.seatById(id);
      if (s == null) continue;
      rects.add(s.x);
      if (s.x < minX) minX = s.x;
      if (s.y < minY) minY = s.y;
      if (s.x > maxX) maxX = s.x;
      if (s.y > maxY) maxY = s.y;
    }
    if (rects.isEmpty) return;
    final t = CanvasTransform.fit(
      _viewportSize,
      Rect.fromLTWH(
        venue.canvasMinX,
        venue.canvasMinY,
        venue.canvasWidth,
        venue.canvasHeight,
      ),
    );
    _animateCameraTo(
      t.matrixToFocus(
        Rect.fromLTRB(minX - 18, minY - 18, maxX + 18, maxY + 18),
        viewportSize: _viewportSize,
        minScale: AppConstants.mapMinScale,
        maxScale: 3.8,
        paddingFactor: 2.2,
      ),
    );
  }

  void _showFeedback(String message) {
    _feedbackTimer?.cancel();
    setState(() => _inlineFeedback = message);
    final delay = MediaQuery.accessibleNavigationOf(context)
        ? StageMotion.of(context).bannerAccessibleDuration
        : StageMotion.of(context).toastDuration;
    _feedbackTimer = Timer(delay, () {
      if (mounted) setState(() => _inlineFeedback = null);
    });
  }

  void _handleSeatTap(Venue venue, String seatId) {
    final haptics = HapticTheme.of(context);
    final hEnabled = ref.read(hapticsEnabledProvider);
    final outcome = ref.read(selectionProvider.notifier).toggleSeat(seatId);
    switch (outcome) {
      case SeatAdded():
      case SeatRemoved():
        haptics.fire(StageHapticEvent.select, enabled: hEnabled);
        if (_inlineFeedback != null) setState(() => _inlineFeedback = null);
      case SeatToggleRejected(:final failure):
        haptics.fire(StageHapticEvent.reject, enabled: hEnabled);
        final msg = failure == Failure.limitReached
            ? AppConstants.maxSeatsMessage(venue.meta.maxSeatsPerOrder)
            : failure.message;
        _showFeedback(msg);
    }
  }

  void _handleFindSimilar(Venue venue) {
    final suggestions = ref.read(conflictProvider.notifier).computeSimilar();
    if (suggestions.isEmpty) {
      _showFeedback(AppConstants.noAdjacentSeatsMessage);
      return;
    }
    ref.read(mapFilterProvider.notifier).showPreview(suggestions, 'Similar seat');
    _focusSeats(venue, suggestions.first.ids);
  }

  void _handleBestSeats(Venue venue) {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => BestSeatsSheet(
        venue: venue,
        onFind: ({
          required int partySize,
          required Tier? preferredTier,
          required bool accessibleOnly,
        }) {
          final store = ref.read(venueStatusStoreProvider);
          if (store == null) return;
          final blocks = SeatFinder.findBestBlocks(
            venue: venue,
            statusCodeOf: store.statusCodeOf,
            partySize: partySize,
            preferredTier: preferredTier,
            accessibleOnly: accessibleOnly,
          );
          if (blocks.isEmpty) {
            _showFeedback(AppConstants.noAdjacentSeatsMessage);
            return;
          }
          ref.read(mapFilterProvider.notifier).showPreview(
            blocks,
            'Best $partySize together',
          );
          _focusSeats(venue, blocks.first.ids);
          HapticTheme.of(context).fire(
            StageHapticEvent.select,
            enabled: ref.read(hapticsEnabledProvider),
          );
        },
      ),
      ),
    );
  }

  void _handleAcceptPreview(SeatSuggestion suggestion) {
    final conflict = ref.read(conflictProvider);
    final sel = ref.read(selectionProvider.notifier);
    if (conflict.hasConflict && suggestion.seats.length == 1) {
      sel.addSuggestedSeat(suggestion.seats.first.id);
      ref.read(conflictProvider.notifier).dismiss();
    } else {
      sel.applyBlock(suggestion.ids);
    }
    ref.read(mapFilterProvider.notifier).clearPreview();
    HapticTheme.of(context).fire(
      StageHapticEvent.select,
      enabled: ref.read(hapticsEnabledProvider),
    );
  }

  void _openCheckout() {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const CheckoutScreen()),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _feedbackTimer?.cancel();
    _cameraAnim.dispose();
    _camera.dispose();
    _simulator?.pause();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final venueAsync = ref.watch(venueProvider);
    final sizeClass = WindowSizeClass.fromWidth(MediaQuery.sizeOf(context).width);

    ref.listen<int>(conflictProvider.select((st) => st.revision), (prev, next) {
      if (ref.read(conflictProvider).hasConflict) {
        HapticTheme.of(context).fire(
          StageHapticEvent.conflict,
          enabled: ref.read(hapticsEnabledProvider),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Hero(
          tag: 'event-title',
          child: Material(
            type: MaterialType.transparency,
            child: Text(
              StageFormatters.cleanDisplayTitle(
                ref.watch(loadedVenueProvider)?.meta.event ??
                    AppConstants.fallbackEventTitle,
              ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        actions: [
          _MyTicketsAction(
            count: ref.watch(
              savedTicketsProvider.select((s) => s.value?.length ?? 0),
            ),
            onPressed: () => unawaited(
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const MyTicketsScreen(),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: venueAsync.when(
          loading: () => const MapSkeleton(),
          error: (_, _) => _ErrorState(
            message: Failure.venueLoadFailed.message,
            onRetry: () => ref.invalidate(venueProvider),
          ),
          data: (result) => switch (result) {
            Err<Venue>(:final failure) => _ErrorState(
              message: failure.message,
              onRetry: () => ref.invalidate(venueProvider),
            ),
            Ok<Venue>(:final value) => _LoadedMapBody(
              venue: value,
              sizeClass: sizeClass,
              camera: _camera,
              inlineFeedback: _inlineFeedback,
              onSeatTap: (id) => _handleSeatTap(value, id),
              onResetCamera: _resetCamera,
              onZoomIn: () => _zoomBy(1.45),
              onZoomOut: () => _zoomBy(1 / 1.45),
              onViewportChanged: (sz) => _viewportSize = sz,
              onFindSimilar: () => _handleFindSimilar(value),
              onBestSeats: () => _handleBestSeats(value),
              onFocusSeats: (ids) => _focusSeats(value, ids),
              onAcceptPreview: _handleAcceptPreview,
              onCheckout: _openCheckout,
            ),
          },
        ),
      ),
    );
  }
}

class _LoadedMapBody extends ConsumerWidget {
  const _LoadedMapBody({
    required this.venue,
    required this.sizeClass,
    required this.camera,
    required this.inlineFeedback,
    required this.onSeatTap,
    required this.onResetCamera,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onViewportChanged,
    required this.onFindSimilar,
    required this.onBestSeats,
    required this.onFocusSeats,
    required this.onAcceptPreview,
    required this.onCheckout,
  });

  final Venue venue;
  final WindowSizeClass sizeClass;
  final TransformationController camera;
  final String? inlineFeedback;
  final ValueChanged<String> onSeatTap;
  final VoidCallback onResetCamera;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final ValueChanged<Size> onViewportChanged;
  final VoidCallback onFindSimilar;
  final VoidCallback onBestSeats;
  final ValueChanged<List<String>> onFocusSeats;
  final ValueChanged<SeatSuggestion> onAcceptPreview;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = StageShapes.of(context);
    final store = ref.watch(venueStatusStoreProvider);
    if (store == null) return const MapSkeleton();
    final availability = ref.watch(tierAvailabilityProvider);
    final filter = ref.watch(mapFilterProvider);
    final selectedIds = ref.watch(
      selectionProvider.select((st) => st.selectedIds),
    );
    final summary = ref.watch(pricingProvider);
    final conflict = ref.watch(conflictProvider);
    final soldOut = availability?.isVenueSoldOut ?? false;
    final emptyAccessibleInTier = filter.accessibleOnly &&
        filter.highlightedTier != null &&
        (availability?.accessibleFor(filter.highlightedTier!) ?? 0) == 0;

    final hasCallout = conflict.hasConflict || filter.activeSuggestion != null;

    final mapArea = Stack(
      children: [
        SeatMapCanvas(
          venue: venue,
          store: store,
          transformController: camera,
          selectedIds: selectedIds,
          previewIds: filter.activeSuggestion?.ids ?? const [],
          lostIds: conflict.lostIds.toList(),
          highlightedTier: filter.highlightedTier,
          accessibleOnly: filter.accessibleOnly,
          onSeatTap: onSeatTap,
          onCameraResetRequested: onResetCamera,
          onViewportChanged: onViewportChanged,
        ),
        if (soldOut)
          Positioned(
            top: s.space8,
            left: s.space12,
            right: s.space12,
            child: const _InlineStatusStrip(
              message: AppConstants.venueSoldOutMessage,
            ),
          )
        else if (emptyAccessibleInTier)
          Positioned(
            top: s.space8,
            left: s.space12,
            right: s.space12,
            child: _InlineStatusStrip(
              message: AppConstants.noAccessibleInTierMessage(
                filter.highlightedTier!.label,
              ),
              actionLabel: 'Clear filter',
              onAction: ref.read(mapFilterProvider.notifier).clearFilters,
            ),
          ),
        if (!(sizeClass.isTwoPane && hasCallout))
          PositionedDirectional(
            end: s.space12,
            bottom: s.space12,
            child: MapZoomControls(
              onZoomIn: onZoomIn,
              onZoomOut: onZoomOut,
              onReset: onResetCamera,
            ),
          ),
      ],
    );

    final Widget activeCallout = conflict.hasConflict
        ? ConflictBanner(
            venue: venue,
            lostSeats: conflict.lostSeats,
            remainingCount: summary.seatCount,
            onFindSimilar: onFindSimilar,
            onDismiss: ref.read(conflictProvider.notifier).dismiss,
          )
        : PreviewActionBar(
            venue: venue,
            label: filter.previewLabel ?? 'Suggestion',
            suggestions: filter.previewSuggestions,
            activeIndex: filter.activePreviewIndex,
            onNext: () {
              ref.read(mapFilterProvider.notifier).nextPreview();
              final next = ref.read(mapFilterProvider).activeSuggestion;
              if (next != null) onFocusSeats(next.ids);
            },
            onAccept: onAcceptPreview,
            onCancel: ref.read(mapFilterProvider.notifier).clearPreview,
          );

    void openPicker() => unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => AccessibleSeatPickerSheet(
          venue: venue,
          store: store,
          onToggleSeat: onSeatTap,
        ),
      ),
    );

    final legendStrip = Padding(
      padding: EdgeInsets.only(top: s.space8, bottom: s.space8),
      child: TierLegendBar(
        venue: venue,
        availability: availability,
        highlightedTier: filter.highlightedTier,
        accessibleOnly: filter.accessibleOnly,
        onToggleTier: ref.read(mapFilterProvider.notifier).toggleTier,
        onToggleAccessible: ref
            .read(mapFilterProvider.notifier)
            .toggleAccessible,
      ),
    );

    if (sizeClass.isTwoPane) {
      return Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              children: [
                legendStrip,
                Expanded(
                  child: Stack(
                    children: [
                      mapArea,
                      if (hasCallout)
                        Positioned(
                          left: s.space12,
                          right: s.space12,
                          bottom: s.space12,
                          child: activeCallout,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: s.space8),
          Expanded(
            flex: 2,
            child: Padding(
              padding: EdgeInsets.fromLTRB(0, s.space8, s.space16, s.space16),
              child: SelectionSummaryPanel(
                summary: summary,
                maxSeats: venue.meta.maxSeatsPerOrder,
                isVenueSoldOut: soldOut,
                inlineFeedback: inlineFeedback,
                onRemoveSeat: ref.read(selectionProvider.notifier).toggleSeat,
                onBestSeats: onBestSeats,
                onOpenSeatList: openPicker,
                onCheckout: onCheckout,
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        legendStrip,
        Expanded(child: mapArea),
        if (hasCallout)
          Padding(
            padding: EdgeInsets.fromLTRB(
              s.space12,
              s.space8,
              s.space12,
              s.space12,
            ),
            child: activeCallout,
          )
        else
          SelectionSummaryPanel(
            summary: summary,
            maxSeats: venue.meta.maxSeatsPerOrder,
            isVenueSoldOut: soldOut,
            inlineFeedback: inlineFeedback,
            expandSeats: false,
            onRemoveSeat: ref.read(selectionProvider.notifier).toggleSeat,
            onBestSeats: onBestSeats,
            onOpenSeatList: openPicker,
            onCheckout: onCheckout,
          ),
      ],
    );
  }
}

class _MyTicketsAction extends StatelessWidget {
  const _MyTicketsAction({required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final label = count > 0 ? 'My tickets ($count)' : 'My tickets';
    return IconButton(
      onPressed: onPressed,
      tooltip: label,
      icon: count > 0
          ? Badge.count(
              count: count,
              offset: const Offset(6, -6),
              backgroundColor: c.accent,
              textColor: c.onAccent,
              child: const Icon(Icons.receipt_long_outlined),
            )
          : const Icon(Icons.receipt_long_outlined),
    );
  }
}

class _InlineStatusStrip extends StatelessWidget {
  const _InlineStatusStrip({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.surfaceRaised,
        shape: s.innerShape(side: BorderSide(color: c.lineInteractive)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: s.space12, vertical: s.space8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: c.inkPrimary,
                ),
              ),
            ),
            if (actionLabel != null && onAction != null)
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(s.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: c.danger, size: 40),
            SizedBox(height: s.space12),
            Text(message, style: Theme.of(context).textTheme.titleMedium),
            SizedBox(height: s.space16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
