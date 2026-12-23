import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/theme/haptic_theme.dart';
import '../../app/theme/stage_colors.dart';
import '../../app/theme/stage_motion.dart';
import '../../app/theme/stage_shapes.dart';
import '../../app/theme/stage_typography.dart';
import '../../core/constants.dart';
import '../../core/result.dart';
import '../../core/utils/formatters.dart';
import '../../domain/saved_ticket.dart';
import '../state/checkout_notifier.dart';
import '../state/saved_tickets_provider.dart';
import '../state/venue_providers.dart';
import 'ticket_clipper.dart';

/// Confirmed physical-style ticket with notched clipper, local vector QR,
/// booking code, local receipt persistence, and PNG image download.
final class TicketScreen extends ConsumerStatefulWidget {
  TicketScreen({
    required BookedTicket ticket,
    String? paymentMethodLabel,
    super.key,
  }) : saved = SavedTicket(
         bookingCode: ticket.bookingCode,
         eventName: ticket.eventName,
         venueName: ticket.venueName,
         eventDateUtc: ticket.eventDateUtc,
         bookedAtUtc: ticket.bookedAtUtc,
         totalBdt: ticket.summary.totalBdt,
         paymentMethodLabel: paymentMethodLabel,
         seats: List.unmodifiable([
           for (final seat in ticket.summary.selectedSeats)
             SavedTicketSeat(
               id: seat.id,
               section: seat.section,
               row: seat.row,
               number: seat.number,
               tierLabel: seat.tier.label,
               priceBdt: 0,
             ),
         ]),
       ),
       isArchivedView = false;

  const TicketScreen.fromSaved({
    required this.saved,
    super.key,
  }) : isArchivedView = true;

  final SavedTicket saved;
  final bool isArchivedView;

  @override
  ConsumerState<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends ConsumerState<TicketScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey _ticketKey = GlobalKey();
  late final AnimationController _reveal;
  bool _savingImage = false;

  @override
  void initState() {
    super.initState();
    _reveal = AnimationController(
      vsync: this,
      duration: StageMotion.defaults.long,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final d = StageMotion.resolve(context, StageMotion.of(context).long);
    if (d == Duration.zero || widget.isArchivedView) {
      _reveal.value = 1.0;
    } else if (!_reveal.isAnimating && _reveal.value == 0) {
      _reveal.duration = d;
      unawaited(_reveal.forward());
    }
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  Future<void> _downloadPng() async {
    if (_savingImage) return;
    final messenger = ScaffoldMessenger.of(context);
    final haptics = HapticTheme.of(context);
    final hEnabled = ref.read(hapticsEnabledProvider);
    setState(() => _savingImage = true);

    final result = await ref
        .read(ticketImageSaverProvider)
        .saveBoundaryAsPng(_ticketKey, bookingCode: widget.saved.bookingCode);
    if (!mounted) return;
    setState(() => _savingImage = false);

    switch (result) {
      case Ok<String>(:final value):
        haptics.fire(StageHapticEvent.success, enabled: hEnabled);
        messenger.showSnackBar(
          SnackBar(content: Text('Saved ticket image to $value')),
        );
      case Err<String>(:final failure):
        haptics.fire(StageHapticEvent.reject, enabled: hEnabled);
        messenger.showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    final t = widget.saved;
    final fade = CurvedAnimation(
      parent: _reveal,
      curve: StageMotion.of(context).enter,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Your ticket')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.readableMaxWidth,
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.all(s.space24),
              child: FadeTransition(
                opacity: fade,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!widget.isArchivedView) ...[
                      DecoratedBox(
                        decoration: ShapeDecoration(
                          color: c.successSurface,
                          shape: s.innerShape(
                            side: BorderSide(color: c.success),
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(s.space16),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle, color: c.success),
                              SizedBox(width: s.space12),
                              Expanded(
                                child: Text(
                                  'Booking confirmed & saved · '
                                  '${t.seats.length} '
                                  '${t.seats.length == 1 ? 'seat' : 'seats'}',
                                  style: StageTypography.tabular(
                                    textTheme.titleMedium?.copyWith(
                                      color: c.inkPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: s.space20),
                    ],
                    RepaintBoundary(
                      key: _ticketKey,
                      child: ColoredBox(
                        color: c.voidCanvas,
                        child: Padding(
                          padding: EdgeInsets.all(s.space8),
                          child: ClipPath(
                            clipper: TicketClipper(
                              cornerRadius: s.outerRadius,
                              notchFraction: 0.50,
                            ),
                            child: ColoredBox(
                              color: c.surfaceBase,
                              child: _TicketContent(ticket: t),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: s.space20),
                    OutlinedButton.icon(
                      onPressed: _savingImage ? null : () => unawaited(_downloadPng()),
                      icon: const Icon(Icons.download_outlined, size: 20),
                      label: Text(
                        _savingImage ? 'Saving image…' : 'Download as image',
                      ),
                    ),
                    SizedBox(height: s.space12),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        widget.isArchivedView ? 'Back to tickets' : 'Book more seats',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TicketContent extends StatelessWidget {
  const _TicketContent({required this.ticket});
  final SavedTicket ticket;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(s.space24, s.space24, s.space24, s.space20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                StageFormatters.cleanDisplayTitle(ticket.eventName),
                style: textTheme.headlineSmall,
              ),
              SizedBox(height: s.space8),
              Text(
                StageFormatters.eventDateTime(ticket.eventDateUtc),
                style: textTheme.bodyMedium?.copyWith(color: c.inkPrimary),
              ),
              SizedBox(height: s.space4),
              Text(
                StageFormatters.cleanDisplayTitle(ticket.venueName),
                style: textTheme.bodyMedium?.copyWith(color: c.inkSecondary),
              ),
              SizedBox(height: s.space16),
              for (final seat in ticket.seats) ...[
                Text(
                  '${StageFormatters.seatShortLabel(seat.section, seat.row, seat.number)} · '
                  '${seat.tierLabel}',
                  style: StageTypography.tabular(
                    textTheme.bodyMedium?.copyWith(color: c.inkPrimary),
                  ),
                ),
                SizedBox(height: s.space4),
              ],
              SizedBox(height: s.space12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    ticket.paymentMethodLabel != null
                        ? 'Paid via ${ticket.paymentMethodLabel}'
                        : 'Total paid',
                    style: textTheme.bodyMedium?.copyWith(color: c.inkSecondary),
                  ),
                  Text(
                    StageFormatters.bdt(ticket.totalBdt),
                    style: StageTypography.tabular(
                      textTheme.headlineSmall?.copyWith(color: c.accentText),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: s.space20),
          child: Divider(height: 1, color: c.lineInteractive),
        ),
        Padding(
          padding: EdgeInsets.all(s.space24),
          child: Column(
            children: [
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: c.inkPrimary,
                  shape: s.innerShape(),
                ),
                child: Padding(
                  padding: EdgeInsets.all(s.space12),
                  child: QrImageView(
                    data: ticket.bookingCode,
                    version: QrVersions.auto,
                    size: 136,
                    eyeStyle: QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: c.voidCanvas,
                    ),
                    dataModuleStyle: QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: c.voidCanvas,
                    ),
                  ),
                ),
              ),
              SizedBox(height: s.space12),
              Text(
                ticket.bookingCode,
                style: StageTypography.tabular(
                  textTheme.titleMedium?.copyWith(
                    color: c.inkPrimary,
                    letterSpacing: 2.0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
