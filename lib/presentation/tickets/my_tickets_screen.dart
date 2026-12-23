import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/stage_colors.dart';
import '../../app/theme/stage_shapes.dart';
import '../../app/theme/stage_typography.dart';
import '../../core/constants.dart';
import '../../core/utils/formatters.dart';
import '../../domain/saved_ticket.dart';
import '../checkout/ticket_screen.dart';
import '../state/saved_tickets_provider.dart';

/// Clean hairline-divided receipt archive (zero stacked box clutter).
final class MyTicketsScreen extends ConsumerWidget {
  const MyTicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final hairline = StageShapes.hairlineWidth(context);
    final ticketsAsync = ref.watch(savedTicketsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My tickets')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.readableMaxWidth,
            ),
            child: ticketsAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => Center(
                child: TextButton(
                  onPressed: () => ref.invalidate(savedTicketsProvider),
                  child: const Text('Retry loading tickets'),
                ),
              ),
              data: (tickets) {
                if (tickets.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(s.space32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 36,
                            color: c.inkMuted,
                          ),
                          SizedBox(height: s.space12),
                          Text(
                            'No saved tickets yet',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          SizedBox(height: s.space4),
                          Text(
                            'Confirmed bookings appear here with their QR code and PNG export.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: c.inkMuted),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: EdgeInsets.symmetric(vertical: s.space8),
                  itemCount: tickets.length,
                  separatorBuilder: (_, _) => Divider(
                    height: hairline,
                    indent: s.space24,
                    endIndent: s.space24,
                    color: c.lineDecorative,
                  ),
                  itemBuilder: (context, index) {
                    final ticket = tickets[index];
                    return _SavedTicketRow(
                      ticket: ticket,
                      onTap: () => unawaited(
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                TicketScreen.fromSaved(saved: ticket),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SavedTicketRow extends StatelessWidget {
  const _SavedTicketRow({required this.ticket, required this.onTap});

  final SavedTicket ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = StageColors.of(context);
    final s = StageShapes.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label:
          '${StageFormatters.cleanDisplayTitle(ticket.eventName)}, '
          '${ticket.bookingCode}, ${ticket.seats.length} seats',
      child: InkWell(
        onTap: onTap,
        child: ExcludeSemantics(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: s.space24,
              vertical: s.space16,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        StageFormatters.cleanDisplayTitle(ticket.eventName),
                        style: textTheme.titleMedium,
                      ),
                      SizedBox(height: s.space4),
                      Text(
                        '${ticket.bookingCode} · ${ticket.seats.length} '
                        '${ticket.seats.length == 1 ? 'seat' : 'seats'}'
                        '${ticket.paymentMethodLabel != null ? ' · ${ticket.paymentMethodLabel}' : ''}',
                        style: StageTypography.tabular(
                          textTheme.labelMedium?.copyWith(color: c.inkMuted),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: s.space12),
                Text(
                  StageFormatters.bdt(ticket.totalBdt),
                  style: StageTypography.tabular(
                    textTheme.titleMedium?.copyWith(color: c.inkPrimary),
                  ),
                ),
                SizedBox(width: s.space4),
                Icon(Icons.chevron_right_rounded, color: c.inkMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
