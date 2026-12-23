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
import '../shared/tilt_3d_card.dart';
import '../state/checkout_notifier.dart';
import '../state/saved_tickets_provider.dart';
import '../state/venue_providers.dart';

/// Confirmed physical-style ticket pass with pixel-accurate side notches
/// aligned to a dashed tear line, local vector QR, and PNG download.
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
    final hairline = StageShapes.hairlineWidth(context);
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(s.space24),
                    child: FadeTransition(
                      opacity: fade,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (!widget.isArchivedView) ...[
                            Row(
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: c.success,
                                  size: 20,
                                ),
                                SizedBox(width: s.space8),
                                Expanded(
                                  child: Text(
                                    'Confirmed and saved to My tickets',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: c.inkPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: s.space20),
                          ],
                          Tilt3DCard(
                            maxAngleRad: 0.065,
                            child: RepaintBoundary(
                              key: _ticketKey,
                              child: ColoredBox(
                                color: c.voidCanvas,
                                child: Padding(
                                  padding: EdgeInsets.all(s.space4),
                                  child: DecoratedBox(
                                    decoration: ShapeDecoration(
                                      color: c.surfaceBase,
                                      shape: s.cardShape(
                                        side: BorderSide(
                                          color: c.lineInteractive,
                                          width: hairline,
                                        ),
                                      ),
                                    ),
                                    child: _TicketPassBody(ticket: t),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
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
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextButton.icon(
                          onPressed: _savingImage
                              ? null
                              : () => unawaited(_downloadPng()),
                          icon: const Icon(Icons.download_rounded, size: 18),
                          label: Text(
                            _savingImage
                                ? 'Saving image…'
                                : 'Download as image',
                          ),
                        ),
                        SizedBox(height: s.space4),
                        FilledButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            widget.isArchivedView
                                ? 'Back to tickets'
                                : 'Book more seats',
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
    );
  }
}

class _TicketPassBody extends StatelessWidget {
  const _TicketPassBody({required this.ticket});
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
              SizedBox(height: s.space4 / 2),
              Text(
                StageFormatters.cleanDisplayTitle(ticket.venueName),
                style: textTheme.bodyMedium?.copyWith(color: c.inkMuted),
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
                    style: textTheme.labelMedium?.copyWith(color: c.inkMuted),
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
        _TearLineWithNotches(
          notchColor: c.voidCanvas,
          dashColor: c.lineInteractive,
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

/// Aligns semicircle cutouts exactly with the dashed tear line at any ticket
/// height or text scale (never guesses a hardcoded vertical fraction).
class _TearLineWithNotches extends StatelessWidget {
  const _TearLineWithNotches({
    required this.notchColor,
    required this.dashColor,
  });

  final Color notchColor;
  final Color dashColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: CustomPaint(
              size: const Size(double.infinity, 1),
              painter: _DashedLinePainter(color: dashColor),
            ),
          ),
          PositionedDirectional(
            start: -12,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: notchColor,
                shape: BoxShape.circle,
              ),
              child: const SizedBox(width: 24, height: 24),
            ),
          ),
          PositionedDirectional(
            end: -12,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: notchColor,
                shape: BoxShape.circle,
              ),
              child: const SizedBox(width: 24, height: 24),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({required this.color})
    : _paint = Paint()
        ..color = color
        ..strokeWidth = 1.0;

  final Color color;
  final Paint _paint;

  @override
  void paint(Canvas canvas, Size size) {
    const dash = 5.0;
    const gap = 5.0;
    var x = 0.0;
    while (x < size.width) {
      final end = (x + dash).clamp(0.0, size.width);
      canvas.drawLine(Offset(x, 0), Offset(end, 0), _paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
