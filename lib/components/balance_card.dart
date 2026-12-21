import 'package:material_ui/material_ui.dart';

import 'package:exnes/components/trading_charts.dart';
import 'package:exnes/utils/app_colors.dart';
import 'package:exnes/utils/formatters.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.balance,
    required this.currency,
    required this.onCurrencyChanged,
  });

  final double balance;
  final String currency;
  final ValueChanged<String> onCurrencyChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: appDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'DEMO ACCOUNT',
                style: TextStyle(
                  color: appAccent,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                ),
              ),
              const Spacer(),
              InkWell(
                key: const ValueKey('currency-toggle'),
                onTap: () =>
                    onCurrencyChanged(currency == 'USD' ? 'UGX' : 'USD'),
                borderRadius: BorderRadius.circular(9),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  child: Row(
                    children: [
                      Text(
                        currency,
                        style: const TextStyle(
                          color: primaryText,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 3),
                      const Icon(
                        Icons.swap_horiz_rounded,
                        color: secondaryText,
                        size: 15,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Icon(Icons.shield_outlined, color: secondaryText, size: 17),
              const SizedBox(width: 5),
              Text(
                'SIMULATED',
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            'Total demo balance',
            style: TextStyle(color: secondaryText, fontSize: 13),
          ),
          const SizedBox(height: 5),
          Text(
            formatMoney(balance, currency),
            style: const TextStyle(
              color: primaryText,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.2,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: appAccent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.trending_up_rounded, size: 14, color: appAccent),
                    SizedBox(width: 4),
                    Text(
                      '+2.84%',
                      style: TextStyle(
                        color: appAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 9),
              Text(
                'today · simulated',
                style: TextStyle(color: secondaryText, fontSize: 11),
              ),
              const Spacer(),
              SizedBox(
                width: 91,
                height: 34,
                child: CustomPaint(
                  painter: MiniChartPainter(
                    color: colors.primary,
                    points: const [
                      0.7,
                      0.62,
                      0.68,
                      0.38,
                      0.49,
                      0.32,
                      0.43,
                      0.2,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
