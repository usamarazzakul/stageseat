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

/// Refined editorial event landing screen rendered on frame 1 while the venue
/// JSON parses on a background isolate.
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
      unawaited(_enter.forward());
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
    final hairline = StageShapes.hairlineWidth(context);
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
    final priceRange = venue != null
        ? '${StageFormatters.bdt(venue.minPriceBdt)} – '
              '${StageFormatters.bdt(venue.maxPriceBdt)}'
        : 'BDT 1,500 – BDT 8,000';

    final fade = CurvedAnimation(parent: _enter, curve: motion.enter);
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(fade);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.9),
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    AppConstants.appName,
                                    style: textTheme.titleMedium?.copyWith(
                                      color: c.accentText,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                  TextButton.icon(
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
                              SizedBox(height: s.space24),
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
                              Divider(height: hairline, color: c.lineDecorative),
                              _EventDetailRow(label: 'When', value: dateText),
                              Divider(height: hairline, color: c.lineDecorative),
                              _EventDetailRow(label: 'Venue', value: venueName),
                              Divider(height: hairline, color: c.lineDecorative),
                              _EventDetailRow(
                                label: 'Tickets',
                                value: priceRange,
                                tabular: true,
                              ),
                              if (availability != null) ...[
                                Divider(
                                  height: hairline,
                                  color: c.lineDecorative,
                                ),
                                _EventDetailRow(
                                  label: 'Available',
                                  value: '${availability.totalAvailable} seats',
                                  tabular: true,
                                ),
                              ],
                              Divider(height: hairline, color: c.lineDecorative),
                              SizedBox(height: s.space32),
                              Text(
                                'Seating tiers',
                                style: textTheme.titleMedium?.copyWith(
                                  color: c.inkPrimary,
                                ),
                              ),
                              SizedBox(height: s.space8),
                              for (final tier in Tier.values) ...[
                                _TierLine(
                                  tier: tier,
                                  priceBdt: venue?.priceFor(tier) ??
                                      switch (tier) {
                                        Tier.platinum => 8000,
                                        Tier.gold => 5000,
                                        Tier.silver => 3000,
                                        Tier.bronze => 1500,
                                      },
                                  remaining: availability?.availableFor(tier),
                                ),
                                if (tier != Tier.bronze)
                                  Divider(
                                    height: hairline,
                                    color: c.lineDecorative,
                                  ),
                              ],
                              if (venue != null && venue.meta.note.isNotEmpty) ...[
                                SizedBox(height: s.space20),
                                Text(
                                  venue.meta.note,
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
                      color: c.voidCanvas,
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
                      child: FilledButton(
                        onPressed: () => _openSeatMap(context),
                        child: const Text('Select seats'),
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

class _EventDetailRow extends StatelessWidget {
  const _EventDetailRow({
    required this.label,
    required this.value,
    this.tabular = false,
  });

  final String label;
  final String value;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    final valStyle = textTheme.bodyMedium?.copyWith(color: c.inkPrimary);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: s.space12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
            child: Text(
              label,
              style: textTheme.labelMedium?.copyWith(color: c.inkMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: tabular ? StageTypography.tabular(valStyle) : valStyle,
            ),
          ),
        ],
      ),
    );
  }
}

class _TierLine extends StatelessWidget {
  const _TierLine({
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

    return Padding(
      padding: EdgeInsets.symmetric(vertical: s.space12),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: const SizedBox(width: 8, height: 8),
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
    );
  }
}
