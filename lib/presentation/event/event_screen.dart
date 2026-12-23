import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/stage_colors.dart';
import '../../app/theme/stage_motion.dart';
import '../../app/theme/stage_shapes.dart';
import '../../app/theme/stage_typography.dart';
import '../../core/constants.dart';
import '../../core/utils/formatters.dart';
import '../../domain/tier.dart';
import '../seat_map/seat_map_buffers.dart';
import '../seat_map/seat_map_screen.dart';
import '../shared/stage_spotlight_painter.dart';
import '../shared/tilt_3d_card.dart';
import '../state/saved_tickets_provider.dart';
import '../state/venue_providers.dart';
import '../tickets/my_tickets_screen.dart';

/// Atmospheric concert hero landing screen with bundled arena artwork, live
/// sweeping spotlight beams, interactive 3D pass card, and tier demand bars.
/// Renders immediately on frame 1 while venue JSON parses on a background isolate.
final class EventScreen extends ConsumerStatefulWidget {
  const EventScreen({super.key});

  @override
  ConsumerState<EventScreen> createState() => _EventScreenState();
}

class _EventScreenState extends ConsumerState<EventScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _enter;
  late final AnimationController _spotlights;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _enter = AnimationController(
      vsync: this,
      duration: StageMotion.defaults.long,
    );
    _spotlights = AnimationController(
      vsync: this,
      duration: StageMotion.defaults.bannerAccessibleDuration,
    );
    ref.read(venueProvider);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncSpotlights();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _spotlights.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final d = StageMotion.resolve(context, StageMotion.of(context).long);
    if (d == Duration.zero) {
      _enter.value = 1.0;
    } else if (!_enter.isAnimating && _enter.value == 0) {
      _enter.duration = d;
      unawaited(_enter.forward());
    }
    _syncSpotlights();
  }

  void _syncSpotlights() {
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _spotlights.stop();
      _spotlights.value = 0.25;
    } else if (!_spotlights.isAnimating) {
      unawaited(_spotlights.repeat());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _enter.dispose();
    _spotlights.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final motion = StageMotion.of(context);
    final textTheme = Theme.of(context).textTheme;
    final hairline = StageShapes.hairlineWidth(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final venue = ref.watch(loadedVenueProvider);
    final availability = ref.watch(tierAvailabilityProvider);
    final savedCount = ref.watch(
      savedTicketsProvider.select((st) => st.value?.length ?? 0),
    );

    final eventTitle = StageFormatters.cleanDisplayTitle(
      venue?.meta.event ?? AppConstants.fallbackEventTitle,
    );
    final venueName = StageFormatters.cleanDisplayTitle(
      venue?.meta.venue ?? AppConstants.fallbackVenueName,
    );
    final dateText = venue != null
        ? StageFormatters.eventDateTime(venue.meta.dateUtc)
        : 'Fri, 12 Feb 2027 · 19:00 (UTC+6)';
    final minPrice = venue?.minPriceBdt ?? 1500;
    final fade = CurvedAnimation(parent: _enter, curve: motion.enter);
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(fade);

    return Scaffold(
      backgroundColor: c.voidCanvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Bundled cinematic arena photograph (sized decode for low RAM).
          Image.asset(
            AppConstants.heroImagePath,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            cacheWidth: (screenWidth * dpr).round().clamp(360, 1280),
            excludeFromSemantics: true,
          ),
          // 2. Sweeping GPU volumetric concert spotlight beams.
          RepaintBoundary(
            child: IgnorePointer(
              child: CustomPaint(
                isComplex: false,
                willChange: true,
                painter: StageSpotlightPainter(
                  phase: _spotlights,
                  magenta: c.beamMagenta,
                  iris: c.beamIris,
                  amber: c.beamAmber,
                  moteColor: c.inkPrimary,
                ),
              ),
            ),
          ),
          // 3. Smooth vertical scrim melting hero seamlessly into voidCanvas.
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [c.scrim, Colors.transparent, c.scrimHeavy, c.voidCanvas],
                  stops: const [0.0, 0.24, 0.56, 0.84],
                ),
              ),
            ),
          ),
          // 4. Foreground editorial content & grounded CTA dock.
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.readableMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        s.space24,
                        s.space8,
                        s.space16,
                        0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppConstants.appName,
                            style: textTheme.titleMedium?.copyWith(
                              color: c.inkPrimary,
                              letterSpacing: 0.8,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => unawaited(
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const MyTicketsScreen(),
                                ),
                              ),
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: c.inkPrimary,
                              padding: EdgeInsets.symmetric(
                                horizontal: s.space8,
                              ),
                            ),
                            icon: const Icon(
                              Icons.receipt_long_outlined,
                              size: 18,
                            ),
                            label: Text(
                              savedCount > 0
                                  ? 'My tickets ($savedCount)'
                                  : 'My tickets',
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          s.space24,
                          s.space16,
                          s.space24,
                          s.space24,
                        ),
                        child: FadeTransition(
                          opacity: fade,
                          child: SlideTransition(
                            position: slide,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(height: s.space48 * 3 + s.space32),
                                // Interactive 3D perspective hero pass.
                                Tilt3DCard(
                                  child: _HeroPassCard(
                                    title: eventTitle,
                                    dateText: dateText,
                                    venueName: venueName,
                                    availableSeats: availability?.totalAvailable,
                                  ),
                                ),
                                SizedBox(height: s.space24),
                                Text(
                                  'Live availability',
                                  style: textTheme.titleMedium?.copyWith(
                                    color: c.inkPrimary,
                                  ),
                                ),
                                SizedBox(height: s.space12),
                                for (final tier in Tier.values) ...[
                                  _TierDemandStrip(
                                    tier: tier,
                                    priceBdt: venue?.priceFor(tier) ??
                                        switch (tier) {
                                          Tier.platinum => 8000,
                                          Tier.gold => 5000,
                                          Tier.silver => 3000,
                                          Tier.bronze => 1500,
                                        },
                                    available: availability?.availableFor(tier),
                                    total: availability?.totalFor(tier),
                                    fillFraction:
                                        availability?.fillFractionFor(tier) ?? 0.5,
                                  ),
                                  if (tier != Tier.bronze)
                                    SizedBox(height: s.space12),
                                ],
                                if (venue != null && venue.meta.note.isNotEmpty) ...[
                                  SizedBox(height: s.space20),
                                  Text(
                                    venue.meta.note,
                                    textAlign: TextAlign.center,
                                    style: textTheme.labelMedium?.copyWith(
                                      color: c.inkMuted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.surfaceBase,
                        border: Border(
                          top: BorderSide(color: c.lineDecorative, width: hairline),
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          s.space24,
                          s.space12,
                          s.space24,
                          s.space16,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'From',
                                    style: textTheme.labelMedium?.copyWith(
                                      color: c.inkMuted,
                                    ),
                                  ),
                                  Text(
                                    StageFormatters.bdt(minPrice),
                                    style: StageTypography.tabular(
                                      textTheme.titleMedium?.copyWith(
                                        color: c.inkPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: s.space16),
                            Expanded(
                              flex: 2,
                              child: FilledButton(
                                onPressed: () => _openSeatMap(context),
                                child: const Text('Select seats'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openSeatMap(BuildContext context) {
    final motion = StageMotion.of(context);
    final duration = StageMotion.resolve(context, motion.medium);
    unawaited(
      Navigator.of(context).push(
        PageRouteBuilder<void>(
          settings: const RouteSettings(name: 'seat-map'),
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          pageBuilder: (_, _, _) => const SeatMapScreen(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
    );
  }
}

class _HeroPassCard extends StatelessWidget {
  const _HeroPassCard({
    required this.title,
    required this.dateText,
    required this.venueName,
    this.availableSeats,
  });

  final String title;
  final String dateText;
  final String venueName;
  final int? availableSeats;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    final hairline = StageShapes.hairlineWidth(context);

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.scrimHeavy,
        shape: s.cardShape(
          side: BorderSide(color: c.lineInteractive, width: hairline),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(s.space20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.accent,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox(width: 8, height: 8),
                ),
                SizedBox(width: s.space8),
                Expanded(
                  child: Text(
                    availableSeats != null
                        ? '${StageFormatters.count(availableSeats!)} seats open'
                        : 'Bashundhara Arena',
                    style: StageTypography.tabular(
                      textTheme.labelMedium?.copyWith(color: c.accentText),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: s.space12),
            Hero(
              tag: 'event-title',
              child: Material(
                type: MaterialType.transparency,
                child: Text(title, style: textTheme.displaySmall),
              ),
            ),
            SizedBox(height: s.space8),
            Text(
              AppConstants.fallbackTagline,
              style: textTheme.bodyMedium?.copyWith(color: c.inkSecondary),
            ),
            SizedBox(height: s.space16),
            Divider(height: hairline, color: c.lineDecorative),
            SizedBox(height: s.space12),
            Text(
              dateText,
              style: StageTypography.tabular(
                textTheme.labelMedium?.copyWith(color: c.inkPrimary),
              ),
            ),
            SizedBox(height: s.space4),
            Text(
              venueName,
              style: textTheme.labelMedium?.copyWith(color: c.inkSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _TierDemandStrip extends StatelessWidget {
  const _TierDemandStrip({
    required this.tier,
    required this.priceBdt,
    required this.fillFraction,
    this.available,
    this.total,
  });

  final Tier tier;
  final int priceBdt;
  final double fillFraction;
  final int? available;
  final int? total;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    final tierColor = SeatMapBuffers.colorForTier(c, tier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: tierColor, shape: BoxShape.circle),
              child: const SizedBox(width: 8, height: 8),
            ),
            SizedBox(width: s.space8),
            Expanded(
              child: Text(
                tier.label,
                style: textTheme.titleMedium?.copyWith(color: c.inkPrimary),
              ),
            ),
            if (available != null && total != null) ...[
              Text(
                available == 0
                    ? 'Sold out'
                    : '${StageFormatters.count(available!)} left',
                style: StageTypography.tabular(
                  textTheme.labelMedium?.copyWith(color: c.inkMuted),
                ),
              ),
              SizedBox(width: s.space16),
            ],
            Text(
              StageFormatters.bdt(priceBdt),
              style: StageTypography.tabular(
                textTheme.titleMedium?.copyWith(color: c.inkPrimary),
              ),
            ),
          ],
        ),
        SizedBox(height: s.space8),
        ClipRSuperellipse(
          borderRadius: s.pillBorderRadius,
          child: SizedBox(
            height: 4,
            child: ColoredBox(
              color: c.surfaceRaised,
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: (1.0 - fillFraction).clamp(0.04, 1.0),
                child: ColoredBox(color: tierColor),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
