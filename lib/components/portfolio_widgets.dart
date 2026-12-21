import 'package:material_ui/material_ui.dart';

import 'package:exnes/components/surface_card.dart';
import 'package:exnes/models/trading_position.dart';
import 'package:exnes/utils/app_colors.dart';
import 'package:exnes/utils/formatters.dart';
import 'package:exnes/utils/position_labels.dart';
import 'package:exnes/utils/theme_helpers.dart';

class PerformanceMetric extends StatelessWidget {
  const PerformanceMetric({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface
        .withValues(alpha: 0.55);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: muted,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class PositionRow extends StatelessWidget {
  const PositionRow({
    super.key,
    required this.position,
    required this.currency,
    required this.onClose,
  });

  final TradingPosition position;
  final String currency;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isPositive = position.profitLoss >= 0;
    final pnlColor = isPositive ? profitColor : lossColor;
    final stateColor = switch (position.state) {
      PositionState.open => appAccent,
      PositionState.pending => const Color(0xFFE9A763),
      PositionState.closed => mutedText(context),
    };
    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  color: position.asset.tint.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  position.asset.icon,
                  color: position.asset.tint,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      position.asset.symbol,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${position.direction} · ${position.openedAt}',
                      style: TextStyle(color: mutedText(context), fontSize: 9),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: appDivider,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  positionLabel(position.state),
                  style: TextStyle(
                    color: stateColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: PerformanceMetric(
                  label: 'SIZE',
                  value: formatMoney(position.sizeUsd, currency),
                ),
              ),
              Expanded(
                child: PerformanceMetric(
                  label: 'ENTRY',
                  value: formatMarketPriceAt(
                    position.asset,
                    position.entryPrice,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'DEMO P&L',
                      style: TextStyle(
                        color: mutedText(context),
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${isPositive ? '+' : ''}${formatMoney(position.profitLoss, currency)}',
                      style: TextStyle(
                        color: pnlColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (position.state == PositionState.open) ...[
            const SizedBox(height: 7),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onClose,
                style: TextButton.styleFrom(
                  foregroundColor: colors.primary,
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text(
                  'Close demo position',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class LegendDot extends StatelessWidget {
  const LegendDot({super.key, required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class HoldingRow extends StatelessWidget {
  const HoldingRow({
    super.key,
    required this.symbol,
    required this.name,
    required this.quantity,
    required this.valueUsd,
    required this.currency,
    required this.change,
    required this.tint,
    required this.icon,
  });

  final String symbol;
  final String name;
  final String quantity;
  final double valueUsd;
  final String currency;
  final String change;
  final Color tint;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final positive = change.startsWith('+');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: tint, size: 20),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  symbol,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  '$name · $quantity',
                  style: TextStyle(color: mutedText(context), fontSize: 10),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatMoney(valueUsd, currency),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                change,
                style: TextStyle(
                  color: positive ? profitColor : lossColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
