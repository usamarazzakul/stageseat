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
  bkash('bKash', 'Mobile wallet · Demo gateway', '017XX-XXXXXX', '01711000000'),
  nagad('Nagad', 'Mobile wallet · Demo gateway', '018XX-XXXXXX', '01811000000'),
  rocket(
    'Rocket',
    'Mobile banking · Demo gateway',
    '019XX-XXXXXX',
    '01911000000',
  ),
  card(
    'Card',
    'Visa / Mastercard · Demo gateway',
    '•••• •••• •••• 4242',
    '4242424242424242',
  );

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

/// Payment method selector shown after confirming booking details.
/// Opens [PaymentGatewayScreen] for the selected mock wallet/card interface.
final class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  MockPaymentMethod _selected = MockPaymentMethod.bkash;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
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
                        _DemoNoticeBanner(color: c.info),
                        SizedBox(height: s.space20),
                        _AmountCard(
                          seatCount: summary.seatCount,
                          totalBdt: summary.totalBdt,
                        ),
                        SizedBox(height: s.space24),
                        Text(
                          'Choose payment method',
                          style: textTheme.titleMedium,
                        ),
                        SizedBox(height: s.space12),
                        for (final method in MockPaymentMethod.values) ...[
                          _PaymentMethodTile(
                            method: method,
                            selected: _selected == method,
                            onTap: () {
                              setState(() => _selected = method);
                              HapticTheme.of(context).fire(
                                StageHapticEvent.select,
                                enabled: ref.read(hapticsEnabledProvider),
                              );
                            },
                          ),
                          SizedBox(height: s.space8),
                        ],
                      ],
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
                    onPressed: summary.seatCount > 0
                        ? () {
                            HapticTheme.of(context).fire(
                              StageHapticEvent.select,
                              enabled: ref.read(hapticsEnabledProvider),
                            );
                            unawaited(
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      PaymentGatewayScreen(method: _selected),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DemoNoticeBanner extends StatelessWidget {
  const _DemoNoticeBanner({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.surfaceRaised,
        shape: s.innerShape(side: BorderSide(color: color)),
      ),
      child: Padding(
        padding: EdgeInsets.all(s.space12),
        child: Row(
          children: [
            ExcludeSemantics(
              child: Icon(Icons.info_outline, color: color, size: 20),
            ),
            SizedBox(width: s.space8),
            Expanded(
              child: Text(
                'Demo payment flow — no real charge or external transfer.',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: c.inkPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmountCard extends StatelessWidget {
  const _AmountCard({required this.seatCount, required this.totalBdt});
  final int seatCount;
  final int totalBdt;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.surfaceBase,
        shape: s.cardShape(side: BorderSide(color: c.lineDecorative)),
      ),
      child: Padding(
        padding: EdgeInsets.all(s.space16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Amount due ($seatCount ${seatCount == 1 ? 'seat' : 'seats'})',
              style: StageTypography.tabular(
                textTheme.bodyMedium?.copyWith(color: c.inkSecondary),
              ),
            ),
            Text(
              StageFormatters.bdt(totalBdt),
              style: StageTypography.tabular(
                textTheme.headlineSmall?.copyWith(color: c.accentText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  const _PaymentMethodTile({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final MockPaymentMethod method;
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
        customBorder: s.innerShape(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppConstants.minTouchTarget,
          ),
          child: ExcludeSemantics(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: selected ? c.surfaceRaised : c.surfaceBase,
                shape: s.innerShape(
                  side: BorderSide(
                    color: selected ? c.accent : c.lineInteractive,
                    width: selected ? 1.5 : 1.0,
                  ),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(s.space12),
                child: Row(
                  children: [
                    Icon(
                      method.icon,
                      color: selected ? c.accentText : c.inkSecondary,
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
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: selected ? c.accent : c.inkMuted,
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
