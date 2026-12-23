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

/// Displays all locally persisted booking receipts so users can reopen QR codes
/// or download any receipt as a PNG image later.
final class MyTicketsScreen extends ConsumerWidget {
  const MyTicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = StageShapes.of(context);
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
                      padding: EdgeInsets.all(s.space24),
                      child: Text(
                        'No saved tickets yet.\nBook seats to save receipts here.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: EdgeInsets.all(s.space16),
                  itemCount: tickets.length,
                  separatorBuilder: (_, _) => SizedBox(height: s.space12),
                  itemBuilder: (context, index) {
                    final ticket = tickets[index];
                    return _SavedTicketTile(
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

class _SavedTicketTile extends StatelessWidget {
  const _SavedTicketTile({required this.ticket, required this.onTap});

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
        customBorder: s.cardShape(),
        child: ExcludeSemantics(
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: c.surfaceBase,
              shape: s.cardShape(side: BorderSide(color: c.lineInteractive)),
            ),
            child: Padding(
              padding: EdgeInsets.all(s.space16),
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
                            textTheme.labelMedium?.copyWith(
                              color: c.inkSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: s.space12),
                  Text(
                    StageFormatters.bdt(ticket.totalBdt),
                    style: StageTypography.tabular(
                      textTheme.titleMedium?.copyWith(color: c.accentText),
                    ),
                  ),
                  SizedBox(width: s.space4),
                  Icon(Icons.chevron_right, color: c.inkMuted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
