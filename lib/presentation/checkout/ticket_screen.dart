import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/theme/stage_colors.dart';
import '../../app/theme/stage_motion.dart';
import '../../app/theme/stage_shapes.dart';
import '../../app/theme/stage_typography.dart';
import '../../core/constants.dart';
import '../../core/utils/formatters.dart';
import '../state/checkout_notifier.dart';
import 'ticket_clipper.dart';

/// Confirmed physical-style ticket with notched clipper, local vector QR,
/// booking code, and one-shot reveal animation.
final class TicketScreen extends StatefulWidget {
  const TicketScreen({
    required this.ticket,
    this.paymentMethodLabel,
    super.key,
  });

  final BookedTicket ticket;
  final String? paymentMethodLabel;

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reveal;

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
    if (d == Duration.zero) {
      _reveal.value = 1.0;
    } else if (!_reveal.isAnimating && _reveal.value == 0) {
      _reveal.duration = d;
      _reveal.forward();
    }
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    final t = widget.ticket;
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
                                'Booking confirmed · ${t.summary.seatCount} '
                                '${t.summary.seatCount == 1 ? 'seat' : 'seats'}',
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
                    ClipPath(
                      clipper: TicketClipper(
                        cornerRadius: s.outerRadius,
                        notchFraction: 0.50,
                      ),
                      child: ColoredBox(
                        color: c.surfaceBase,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: EdgeInsets.fromLTRB(
                                s.space24,
                                s.space24,
                                s.space24,
                                s.space20,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    StageFormatters.cleanDisplayTitle(
                                      t.eventName,
                                    ),
                                    style: textTheme.headlineSmall,
                                  ),
                                  SizedBox(height: s.space8),
                                  Text(
                                    StageFormatters.eventDateTime(
                                      t.eventDateUtc,
                                    ),
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: c.inkPrimary,
                                    ),
                                  ),
                                  SizedBox(height: s.space4),
                                  Text(
                                    StageFormatters.cleanDisplayTitle(
                                      t.venueName,
                                    ),
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: c.inkSecondary,
                                    ),
                                  ),
                                  SizedBox(height: s.space16),
                                  for (final seat
                                      in t.summary.selectedSeats) ...[
                                    Text(
                                      '${StageFormatters.seatShortLabel(seat.section, seat.row, seat.number)} · '
                                      '${seat.tier.label}',
                                      style: StageTypography.tabular(
                                        textTheme.bodyMedium?.copyWith(
                                          color: c.inkPrimary,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: s.space4),
                                  ],
                                  SizedBox(height: s.space12),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        widget.paymentMethodLabel != null
                                            ? 'Paid via ${widget.paymentMethodLabel}'
                                            : 'Total paid',
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: c.inkSecondary,
                                        ),
                                      ),
                                      Text(
                                        StageFormatters.bdt(t.summary.totalBdt),
                                        style: StageTypography.tabular(
                                          textTheme.headlineSmall?.copyWith(
                                            color: c.accentText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: s.space20,
                              ),
                              child: Divider(
                                height: 1,
                                color: c.lineInteractive,
                              ),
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
                                        data: t.bookingCode,
                                        version: QrVersions.auto,
                                        size: 136,
                                        eyeStyle: QrEyeStyle(
                                          eyeShape: QrEyeShape.square,
                                          color: c.voidCanvas,
                                        ),
                                        dataModuleStyle: QrDataModuleStyle(
                                          dataModuleShape:
                                              QrDataModuleShape.square,
                                          color: c.voidCanvas,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: s.space12),
                                  Text(
                                    t.bookingCode,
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
                        ),
                      ),
                    ),
                    SizedBox(height: s.space24),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Book more seats'),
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
