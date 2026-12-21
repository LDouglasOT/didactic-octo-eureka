import 'package:material_ui/material_ui.dart';

import 'package:exnes/components/page_layout.dart';
import 'package:exnes/components/surface_card.dart';
import 'package:exnes/components/transaction_row.dart';
import 'package:exnes/models/trade_entry.dart';

class ActivityPage extends StatelessWidget {
  const ActivityPage({
    super.key,
    required this.transactions,
    required this.currency,
  });

  final List<TradeEntry> transactions;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: PageWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeader(
              title: 'Activity',
              subtitle: 'Your simulated transaction history',
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(17),
                border: Border.all(
                  color: colors.primary.withValues(alpha: 0.16),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.science_outlined, color: colors.primary),
                  const SizedBox(width: 11),
                  const Expanded(
                    child: Text(
                      'Demo history only. No real orders or money movements.',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 21),
            SectionHeading(
              title: 'Transactions',
              actionLabel: '${transactions.length} total',
            ),
            const SizedBox(height: 10),
            if (transactions.isEmpty)
              const SurfaceCard(
                child: Center(child: Text('No simulated activity yet')),
              )
            else
              SurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: transactions
                      .map(
                        (entry) =>
                            TransactionRow(entry: entry, currency: currency),
                      )
                      .toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
