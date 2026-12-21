import 'package:material_ui/material_ui.dart';

import 'package:exnes/components/trading_charts.dart';
import 'package:exnes/models/market_asset.dart';
import 'package:exnes/utils/app_colors.dart';
import 'package:exnes/utils/formatters.dart';
import 'package:exnes/utils/theme_helpers.dart';

class MarketRow extends StatelessWidget {
  const MarketRow({
    super.key,
    required this.asset,
    this.onTap,
    this.showChevron = false,
  });

  final MarketAsset asset;
  final VoidCallback? onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final isPositive = asset.change >= 0;
    final changeColor = isPositive ? profitColor : lossColor;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 39,
              height: 39,
              decoration: BoxDecoration(
                color: asset.tint.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(asset.icon, color: asset.tint, size: 20),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    asset.symbol,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    asset.name,
                    style: TextStyle(color: mutedText(context), fontSize: 10),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 55,
              height: 30,
              child: CustomPaint(
                painter: MiniChartPainter(
                  color: changeColor,
                  points: isPositive
                      ? const [0.68, 0.52, 0.6, 0.32, 0.48, 0.22, 0.35]
                      : const [0.25, 0.38, 0.3, 0.56, 0.42, 0.68, 0.62],
                ),
              ),
            ),
            const SizedBox(width: 9),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatMarketPrice(asset),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${isPositive ? '+' : ''}${asset.change.toStringAsFixed(2)}%',
                  style: TextStyle(
                    color: changeColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            if (showChevron) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                color: mutedText(context),
                size: 18,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
