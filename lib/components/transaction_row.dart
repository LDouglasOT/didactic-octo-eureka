import 'package:material_ui/material_ui.dart';

import 'package:exnes/models/trade_entry.dart';
import 'package:exnes/utils/app_colors.dart';
import 'package:exnes/utils/formatters.dart';
import 'package:exnes/utils/theme_helpers.dart';

class TransactionRow extends StatelessWidget {
  const TransactionRow({
    super.key,
    required this.entry,
    required this.currency,
  });

  final TradeEntry entry;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final isCredit = entry.isCashCredit;
    final isTransfer = entry.side == 'TRANSFER';
    final sideColor = isCredit ? profitColor : lossColor;
    final title = switch (entry.side) {
      'BUY' => 'BUY ${entry.symbol}',
      'SELL' => 'SELL ${entry.symbol}',
      'CLOSE' => 'CLOSED ${entry.symbol}',
      'DEPOSIT' => 'Demo deposit',
      'WITHDRAW' => 'Demo withdrawal',
      'TRANSFER' => 'Demo transfer',
      _ => '${entry.side} ${entry.symbol}',
    };
    final icon = switch (entry.side) {
      'BUY' => Icons.south_west_rounded,
      'SELL' => Icons.north_east_rounded,
      'CLOSE' => Icons.check_circle_outline_rounded,
      'DEPOSIT' => Icons.add_circle_outline_rounded,
      'WITHDRAW' => Icons.remove_circle_outline_rounded,
      'TRANSFER' => Icons.swap_horiz_rounded,
      _ => Icons.receipt_long_rounded,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: navigationSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: sideColor, size: 19),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${entry.time} · ${entry.symbol} · simulated',
                  style: TextStyle(color: mutedText(context), fontSize: 10),
                ),
              ],
            ),
          ),
          Text(
            '${isTransfer
                ? ''
                : isCredit
                ? '+'
                : '−'}${formatMoney(entry.amount, currency)}',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
