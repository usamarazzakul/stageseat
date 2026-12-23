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

/// Refined 2-step mock gateway (Account -> Demo PIN -> Atomic booking) styled
/// cleanly without clipped boxes or heavy borders.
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
  int _step = 0;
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
    final hairline = StageShapes.hairlineWidth(context);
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
        appBar: AppBar(
          backgroundColor: headerBg,
          foregroundColor: c.inkPrimary,
          title: Text(widget.method.label),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.readableMaxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ColoredBox(
                    color: headerBg,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        s.space24,
                        s.space4,
                        s.space24,
                        s.space20,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Demo gateway',
                            style: textTheme.labelMedium?.copyWith(
                              color: c.inkPrimary,
                            ),
                          ),
                          Text(
                            StageFormatters.bdt(summary.totalBdt),
                            style: StageTypography.tabular(
                              textTheme.headlineSmall?.copyWith(
                                color: c.inkPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(s.space24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const _StepDot(active: true, label: '1 · Account'),
                              SizedBox(width: s.space12),
                              _StepDot(
                                active: _step == 1,
                                label: '2 · Demo PIN',
                              ),
                            ],
                          ),
                          SizedBox(height: s.space24),
                          Text(
                            _step == 0
                                ? (widget.method == MockPaymentMethod.card
                                      ? 'Demo card number'
                                      : '${widget.method.label} wallet number')
                                : 'Enter 4-digit demo PIN',
                            style: textTheme.headlineSmall,
                          ),
                          SizedBox(height: s.space8),
                          Text(
                            'Demo only — never enter real account details or PIN.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: c.inkMuted,
                            ),
                          ),
                          SizedBox(height: s.space24),
                          TextField(
                            key: ValueKey<int>(_step),
                            controller: _step == 0 ? _accountCtrl : _pinCtrl,
                            enabled: !checkout.isConfirming,
                            obscureText: _step == 1,
                            keyboardType: TextInputType.number,
                            style: StageTypography.tabular(
                              textTheme.headlineSmall?.copyWith(
                                color: c.inkPrimary,
                                letterSpacing: _step == 1 ? 8 : 0.5,
                              ),
                            ),
                            inputFormatters: _step == 1
                                ? [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(4),
                                  ]
                                : null,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: c.surfaceBase,
                              hintText: _step == 0
                                  ? widget.method.placeholder
                                  : '1234',
                              border: UnderlineInputBorder(
                                borderSide: BorderSide(color: c.lineInteractive),
                              ),
                              enabledBorder: UnderlineInputBorder(
                                borderSide: BorderSide(color: c.lineInteractive),
                              ),
                              focusedBorder: UnderlineInputBorder(
                                borderSide: BorderSide(color: c.accent, width: 2),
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
                        ],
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
                            SizedBox(width: s.space12),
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
                                          ? 'Continue'
                                          : 'Confirm payment',
                                    ),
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

class _StepDot extends StatelessWidget {
  const _StepDot({required this.active, required this.label});

  final bool active;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: active ? c.accent : c.lineInteractive,
            shape: BoxShape.circle,
          ),
          child: const SizedBox(width: 8, height: 8),
        ),
        SizedBox(width: s.space8),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: active ? c.inkPrimary : c.inkMuted,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
