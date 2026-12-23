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
import '../state/saved_tickets_provider.dart';
import '../state/venue_providers.dart';
import '../tickets/my_tickets_screen.dart';

/// Landing event screen rendered immediately on frame 1 while the venue JSON
/// parses on a background isolate.
final class EventScreen extends ConsumerStatefulWidget {
  const EventScreen({super.key});

  @override
  ConsumerState<EventScreen> createState() => _EventScreenState();
}

class _EventScreenState extends ConsumerState<EventScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: StageMotion.defaults.long,
    );
    // Trigger background isolate JSON parsing immediately without blocking frame 1.
    ref.read(venueProvider);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final d = StageMotion.resolve(context, StageMotion.of(context).long);
    if (d == Duration.zero) {
      _enter.value = 1.0;
    } else if (!_enter.isAnimating && _enter.value == 0) {
      _enter.duration = d;
      _enter.forward();
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final motion = StageMotion.of(context);
    final textTheme = Theme.of(context).textTheme;
    final venue = ref.watch(loadedVenueProvider);
    final availability = ref.watch(tierAvailabilityProvider);
    final savedCount = ref.watch(
      savedTicketsProvider.select((s) => s.value?.length ?? 0),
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
    final priceRange = venue != null
        ? '${StageFormatters.bdt(venue.minPriceBdt)} – '
              '${StageFormatters.bdt(venue.maxPriceBdt)}'
        : 'BDT 1,500 – BDT 8,000';

    final fade = CurvedAnimation(parent: _enter, curve: motion.enter);
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(fade);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.85),
            radius: 1.5,
            colors: [c.stageGlowWarm, c.voidCanvas],
            stops: const [0.0, 1.0],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.readableMaxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(s.space24),
                      child: FadeTransition(
                        opacity: fade,
                        child: SlideTransition(
                          position: slide,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: s.space12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  DecoratedBox(
                                    decoration: ShapeDecoration(
                                      color: c.surfaceRaised,
                                      shape: StadiumBorder(
                                        side: BorderSide(
                                          color: c.lineInteractive,
                                        ),
                                      ),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: s.space12,
                                        vertical: s.space8,
                                      ),
                                      child: Text(
                                        AppConstants.appName.toUpperCase(),
                                        style: textTheme.labelMedium?.copyWith(
                                          color: c.accentText,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.4,
                                        ),
                                      ),
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () => unawaited(
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const MyTicketsScreen(),
                                        ),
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
                              SizedBox(height: s.space20),
                              Hero(
                                tag: 'event-title',
                                child: Material(
                                  type: MaterialType.transparency,
                                  child: Text(
                                    eventTitle,
                                    style: textTheme.displaySmall,
                                  ),
                                ),
                              ),
                              SizedBox(height: s.space12),
                              Text(
                                AppConstants.fallbackTagline,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: c.inkSecondary,
                                ),
                              ),
                              SizedBox(height: s.space24),
                              _EventMetaRow(
                                icon: Icons.calendar_today_outlined,
                                text: dateText,
                              ),
                              SizedBox(height: s.space12),
                              _EventMetaRow(
                                icon: Icons.location_on_outlined,
                                text: venueName,
                              ),
                              SizedBox(height: s.space12),
                              _EventMetaRow(
                                icon: Icons.confirmation_number_outlined,
                                text: priceRange,
                                tabular: true,
                              ),
                              if (availability != null) ...[
                                SizedBox(height: s.space12),
                                _EventMetaRow(
                                  icon: Icons.event_seat_outlined,
                                  text:
                                      '${availability.totalAvailable} seats '
                                      'available now',
                                  tabular: true,
                                ),
                              ],
                              SizedBox(height: s.space32),
                              Text('Seating tiers', style: textTheme.titleMedium),
                              SizedBox(height: s.space12),
                              DecoratedBox(
                                decoration: ShapeDecoration(
                                  color: c.surfaceBase,
                                  shape: s.cardShape(
                                    side: BorderSide(color: c.lineDecorative),
                                  ),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(s.space16),
                                  child: Column(
                                    children: [
                                      for (final tier in Tier.values) ...[
                                        _TierPreviewRow(
                                          tier: tier,
                                          priceBdt: venue?.priceFor(tier) ??
                                              switch (tier) {
                                                Tier.platinum => 8000,
                                                Tier.gold => 5000,
                                                Tier.silver => 3000,
                                                Tier.bronze => 1500,
                                              },
                                          remaining: availability?.availableFor(
                                            tier,
                                          ),
                                        ),
                                        if (tier != Tier.bronze)
                                          Divider(height: s.space20),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: s.space16),
                              if (venue != null && venue.meta.note.isNotEmpty)
                                Text(
                                  venue.meta.note,
                                  style: textTheme.labelMedium?.copyWith(
                                    color: c.inkMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      s.space24,
                      s.space12,
                      s.space24,
                      s.space20,
                    ),
                    child: FilledButton(
                      onPressed: () => _openSeatMap(context),
                      child: const Text('Select seats'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openSeatMap(BuildContext context) {
    final motion = StageMotion.of(context);
    final duration = StageMotion.resolve(context, motion.medium);
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        settings: const RouteSettings(name: 'seat-map'),
        transitionDuration: duration,
        reverseTransitionDuration: duration,
        pageBuilder: (_, _, _) => const SeatMapScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }
}

class _EventMetaRow extends StatelessWidget {
  const _EventMetaRow({
    required this.icon,
    required this.text,
    this.tabular = false,
  });

  final IconData icon;
  final String text;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final base = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: c.inkPrimary,
    );
    return Row(
      children: [
        ExcludeSemantics(child: Icon(icon, size: 18, color: c.accentText)),
        SizedBox(width: s.space12),
        Expanded(
          child: Text(tabular ? text : text, style: tabular ? StageTypography.tabular(base) : base),
        ),
      ],
    );
  }
}

class _TierPreviewRow extends StatelessWidget {
  const _TierPreviewRow({
    required this.tier,
    required this.priceBdt,
    this.remaining,
  });

  final Tier tier;
  final int priceBdt;
  final int? remaining;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    final color = SeatMapBuffers.colorForTier(c, tier);

    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: SizedBox(
            width: 24,
            height: 24,
            child: Center(
              child: Text(
                tier.shortGlyph,
                style: textTheme.labelMedium?.copyWith(
                  color: c.onTier,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: s.space12),
        Expanded(
          child: Text(
            tier.label,
            style: textTheme.titleMedium?.copyWith(color: c.inkPrimary),
          ),
        ),
        if (remaining != null) ...[
          Text(
            remaining == 0 ? 'Sold out' : '$remaining left',
            style: StageTypography.tabular(
              textTheme.labelMedium?.copyWith(color: c.inkMuted),
            ),
          ),
          SizedBox(width: s.space12),
        ],
        Text(
          StageFormatters.bdt(priceBdt),
          style: StageTypography.tabular(
            textTheme.titleMedium?.copyWith(color: c.inkPrimary),
          ),
        ),
      ],
    );
  }
}
