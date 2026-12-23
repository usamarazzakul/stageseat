import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/haptic_theme.dart';
import '../../app/theme/stage_colors.dart';
import '../../app/theme/stage_shapes.dart';
import '../../app/theme/stage_typography.dart';
import '../../core/constants.dart';
import '../../core/utils/formatters.dart';
import '../../domain/seat.dart';
import '../state/checkout_notifier.dart';
import '../state/selection_notifier.dart';
import '../state/venue_providers.dart';
import 'checkout_screen.dart';
import 'payment_screen.dart';
import 'ticket_screen.dart';

/// Step-based mock payment gateway screen simulating bKash / Nagad / Rocket /
/// Card confirmation (Account -> Demo PIN -> Atomic booking -> Ticket).
/// Strictly local with zero network calls or real charges.
final class PaymentGatewayScreen extends ConsumerStatefulWidget {
  const PaymentGatewayScreen({required this.method, super.key});

  final MockPaymentMethod method;

  @override
  ConsumerState<PaymentGatewayScreen> createState() =>
      _PaymentGatewayScreenState();
}

class _PaymentGatewayScreenState extends ConsumerState<PaymentGatewayScreen> {
  final TextEditingController _accountCtrl = TextEditingController();
  final TextEditingController _pinCtrl = TextEditingController();
  int _step = 0; // 0 = account entry, 1 = demo PIN confirmation
  String? _error;

  @override
  void initState() {
    super.initState();
    _accountCtrl.text = widget.method.defaultInput;
  }

  @override
  void dispose() {
    _accountCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  Color _headerColor(StageColors c) => switch (widget.method) {
    MockPaymentMethod.bkash => c.payBkash,
    MockPaymentMethod.nagad => c.payNagad,
    MockPaymentMethod.rocket => c.payRocket,
    MockPaymentMethod.card => c.surfaceRaised,
  };

  void _advanceOrPay() {
    final haptics = HapticTheme.of(context);
    final hEnabled = ref.read(hapticsEnabledProvider);
    if (_step == 0) {
      if (_accountCtrl.text.trim().length < 4) {
        setState(() => _error = 'Enter a demo number or card digits.');
        haptics.fire(StageHapticEvent.reject, enabled: hEnabled);
        return;
      }
      setState(() {
        _error = null;
        _step = 1;
      });
      haptics.fire(StageHapticEvent.select, enabled: hEnabled);
      return;
    }
    if (_pinCtrl.text.trim().length < 4) {
      setState(() => _error = 'Enter any 4 demo digits (never use a real PIN).');
      haptics.fire(StageHapticEvent.reject, enabled: hEnabled);
      return;
    }
    setState(() => _error = null);
    haptics.fire(StageHapticEvent.commit, enabled: hEnabled);
    ref.read(checkoutProvider.notifier).confirmBooking(
      paymentMethodLabel: widget.method.label,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    final summary = ref.watch(pricingProvider);
    final checkout = ref.watch(checkoutProvider);
    final headerBg = _headerColor(c);

    ref.listen<CheckoutState>(checkoutProvider, (prev, next) {
      if (next.ticket != null && prev?.ticket != next.ticket) {
        HapticTheme.of(context).fire(
          StageHapticEvent.success,
          enabled: ref.read(hapticsEnabledProvider),
        );
        unawaited(
          Navigator.of(context).pushAndRemoveUntil<void>(
            MaterialPageRoute<void>(
              builder: (_) => TicketScreen(
                ticket: next.ticket!,
                paymentMethodLabel: widget.method.label,
              ),
            ),
            (route) => route.isFirst || route.settings.name == 'seat-map',
          ),
        );
        return;
      }
      if (next.conflictSeats.isNotEmpty &&
          next.attemptSeq != prev?.attemptSeq) {
        unawaited(_handleConflictDialog(context, next.conflictSeats));
      }
    });

    return PopScope(
      canPop: !checkout.isConfirming,
      child: Scaffold(
        appBar: AppBar(title: Text('${widget.method.label} · Demo')),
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
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: c.surfaceBase,
                          shape: s.cardShape(
                            side: BorderSide(color: c.lineInteractive),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: headerBg,
                                borderRadius: BorderRadius.vertical(
                                  top: s.outerBorderRadius.topLeft,
                                ),
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(s.space20),
                                child: Row(
                                  children: [
                                    Icon(
                                      widget.method.icon,
                                      color: c.inkPrimary,
                                      size: 28,
                                    ),
                                    SizedBox(width: s.space12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            widget.method.label,
                                            style: textTheme.headlineSmall
                                                ?.copyWith(color: c.inkPrimary),
                                          ),
                                          Text(
                                            'StageSeat Demo Gateway',
                                            style: textTheme.labelMedium
                                                ?.copyWith(color: c.inkPrimary),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      StageFormatters.bdt(summary.totalBdt),
                                      style: StageTypography.tabular(
                                        textTheme.titleMedium?.copyWith(
                                          color: c.inkPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.all(s.space20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Demo only — do not enter real account details or PIN.',
                                    style: textTheme.labelMedium?.copyWith(
                                      color: c.info,
                                    ),
                                  ),
                                  SizedBox(height: s.space20),
                                  Text(
                                    _step == 0
                                        ? (widget.method ==
                                                  MockPaymentMethod.card
                                              ? 'Enter demo card number'
                                              : 'Your ${widget.method.label} account number')
                                        : 'Enter 4-digit demo PIN',
                                    style: textTheme.titleMedium,
                                  ),
                                  SizedBox(height: s.space8),
                                  TextField(
                                    key: ValueKey<int>(_step),
                                    controller: _step == 0
                                        ? _accountCtrl
                                        : _pinCtrl,
                                    enabled: !checkout.isConfirming,
                                    obscureText: _step == 1,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: _step == 1
                                        ? [
                                            FilteringTextInputFormatter
                                                .digitsOnly,
                                            LengthLimitingTextInputFormatter(4),
                                          ]
                                        : null,
                                    decoration: InputDecoration(
                                      hintText: _step == 0
                                          ? widget.method.placeholder
                                          : '1234',
                                      border: OutlineInputBorder(
                                        borderRadius: s.innerBorderRadius,
                                      ),
                                    ),
                                  ),
                                  if (_error != null) ...[
                                    SizedBox(height: s.space8),
                                    Text(
                                      _error!,
                                      style: textTheme.labelMedium?.copyWith(
                                        color: c.danger,
                                      ),
                                    ),
                                  ],
                                  SizedBox(height: s.space20),
                                  Row(
                                    children: [
                                      if (_step == 1) ...[
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: checkout.isConfirming
                                                ? null
                                                : () => setState(() {
                                                    _step = 0;
                                                    _error = null;
                                                  }),
                                            child: const Text('Back'),
                                          ),
                                        ),
                                        SizedBox(width: s.space8),
                                      ],
                                      Expanded(
                                        flex: 2,
                                        child: FilledButton(
                                          onPressed: checkout.isConfirming
                                              ? null
                                              : _advanceOrPay,
                                          child: checkout.isConfirming
                                              ? const Text('Confirming…')
                                              : Text(
                                                  _step == 0
                                                      ? 'Proceed'
                                                      : 'Confirm payment',
                                                ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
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

  Future<void> _handleConflictDialog(
    BuildContext context,
    List<Seat> conflictSeats,
  ) async {
    final nav = Navigator.of(context);
    final raw = await showDialog<ConfirmOutcome>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Seats just taken'),
        content: Text(
          conflictSeats.length == 1
              ? '${StageFormatters.seatShortLabel(conflictSeats.first.section, conflictSeats.first.row, conflictSeats.first.number)} '
                    'was just booked by someone else.'
              : '${conflictSeats.length} of your seats were just booked by '
                    'someone else.',
        ),
        actions: [
          TextButton(
            onPressed: () => nav.pop(const ConfirmBack()),
            child: const Text('Back to map'),
          ),
          FilledButton(
            onPressed: () => nav.pop(const ConfirmContinue()),
            child: const Text('Continue with remaining'),
          ),
        ],
      ),
    );
    final outcome = raw ?? const ConfirmDismissed();
    if (!context.mounted) return;
    ref.read(checkoutProvider.notifier).clearConflict();
    if (outcome is ConfirmBack) {
      nav.popUntil((r) => r.isFirst || r.settings.name == 'seat-map');
    }
  }
}
