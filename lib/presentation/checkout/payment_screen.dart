import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/haptic_theme.dart';
import '../../app/theme/stage_colors.dart';
import '../../app/theme/stage_shapes.dart';
import '../../app/theme/stage_typography.dart';
import '../../core/constants.dart';
import '../../core/utils/formatters.dart';
import '../state/selection_notifier.dart';
import '../state/venue_providers.dart';
import 'payment_gateway_screen.dart';

/// Supported local mock payment methods (zero real network or charges).
enum MockPaymentMethod {
  bkash('bKash', 'Mobile wallet', '017XX-XXXXXX', '01711000000'),
  nagad('Nagad', 'Mobile wallet', '018XX-XXXXXX', '01811000000'),
  rocket('Rocket', 'Mobile banking', '019XX-XXXXXX', '01911000000'),
  card('Card', 'Visa / Mastercard', '•••• •••• •••• 4242', '4242424242424242');

  const MockPaymentMethod(
    this.label,
    this.subtitle,
    this.placeholder,
    this.defaultInput,
  );

  final String label;
  final String subtitle;
  final String placeholder;
  final String defaultInput;

  IconData get icon => switch (this) {
    MockPaymentMethod.bkash => Icons.account_balance_wallet_outlined,
    MockPaymentMethod.nagad => Icons.payments_outlined,
    MockPaymentMethod.rocket => Icons.rocket_launch_outlined,
    MockPaymentMethod.card => Icons.credit_card_outlined,
  };
}

/// Clean hairline-divided payment method selector shown after Checkout.
final class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  MockPaymentMethod _selected = MockPaymentMethod.bkash;

  Color _dotColor(StageColors c, MockPaymentMethod m) => switch (m) {
    MockPaymentMethod.bkash => c.payBkash,
    MockPaymentMethod.nagad => c.payNagad,
    MockPaymentMethod.rocket => c.payRocket,
    MockPaymentMethod.card => c.lineInteractive,
  };

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    final hairline = StageShapes.hairlineWidth(context);
    final summary = ref.watch(pricingProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Select payment')),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Amount due',
                              style: textTheme.bodyMedium?.copyWith(
                                color: c.inkSecondary,
                              ),
                            ),
                            Text(
                              '${summary.seatCount} '
                              '${summary.seatCount == 1 ? 'seat' : 'seats'}',
                              style: StageTypography.tabular(
                                textTheme.labelMedium?.copyWith(
                                  color: c.inkMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: s.space4),
                        Text(
                          StageFormatters.bdt(summary.totalBdt),
                          style: StageTypography.tabular(
                            textTheme.displaySmall?.copyWith(color: c.inkPrimary),
                          ),
                        ),
                        SizedBox(height: s.space12),
                        Row(
                          children: [
                            ExcludeSemantics(
                              child: Icon(
                                Icons.info_outline,
                                size: 16,
                                color: c.info,
                              ),
                            ),
                            SizedBox(width: s.space8),
                            Expanded(
                              child: Text(
                                'Demo checkout — no real charge is made.',
                                style: textTheme.labelMedium?.copyWith(
                                  color: c.inkSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: s.space24),
                        Text('Method', style: textTheme.labelMedium?.copyWith(color: c.inkMuted)),
                        SizedBox(height: s.space8),
                        Divider(height: hairline, color: c.lineDecorative),
                        for (final method in MockPaymentMethod.values) ...[
                          _PaymentRow(
                            method: method,
                            swatch: _dotColor(c, method),
                            selected: _selected == method,
                            onTap: () {
                              setState(() => _selected = method);
                              HapticTheme.of(context).fire(
                                StageHapticEvent.select,
                                enabled: ref.read(hapticsEnabledProvider),
                              );
                            },
                          ),
                          Divider(height: hairline, color: c.lineDecorative),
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
                    child: FilledButton(
                      onPressed: summary.seatCount > 0
                          ? () {
                              HapticTheme.of(context).fire(
                                StageHapticEvent.select,
                                enabled: ref.read(hapticsEnabledProvider),
                              );
                              unawaited(
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => PaymentGatewayScreen(
                                      method: _selected,
                                    ),
                                  ),
                                ),
                              );
                            }
                          : null,
                      child: Text(
                        'Continue with ${_selected.label} · '
                        '${StageFormatters.bdt(summary.totalBdt)}',
                      ),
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

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({
    required this.method,
    required this.swatch,
    required this.selected,
    required this.onTap,
  });

  final MockPaymentMethod method;
  final Color swatch;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      label: '${method.label}, ${method.subtitle}',
      child: InkWell(
        onTap: onTap,
        child: ColoredBox(
          color: selected ? c.surfaceBase : Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppConstants.minTouchTarget,
            ),
            child: ExcludeSemantics(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: s.space8,
                  vertical: s.space12,
                ),
                child: Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: swatch,
                        borderRadius: s.chipBorderRadius,
                      ),
                      child: SizedBox(
                        width: 36,
                        height: 36,
                        child: Icon(
                          method.icon,
                          color: c.inkPrimary,
                          size: 18,
                        ),
                      ),
                    ),
                    SizedBox(width: s.space12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            method.label,
                            style: textTheme.titleMedium?.copyWith(
                              color: c.inkPrimary,
                            ),
                          ),
                          Text(
                            method.subtitle,
                            style: textTheme.labelMedium?.copyWith(
                              color: c.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      color: selected ? c.accent : c.lineInteractive,
                      size: 22,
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
