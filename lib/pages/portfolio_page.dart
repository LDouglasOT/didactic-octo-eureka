import 'package:material_ui/material_ui.dart';

import 'package:exnes/components/page_layout.dart';
import 'package:exnes/components/portfolio_widgets.dart';
import 'package:exnes/components/surface_card.dart';
import 'package:exnes/models/trading_position.dart';
import 'package:exnes/utils/app_colors.dart';
import 'package:exnes/utils/formatters.dart';
import 'package:exnes/utils/position_labels.dart';
import 'package:exnes/utils/theme_helpers.dart';

class PortfolioPage extends StatefulWidget {
  const PortfolioPage({
    super.key,
    required this.demoBalance,
    required this.currency,
    required this.positions,
    required this.onClosePosition,
  });

  final double demoBalance;
  final String currency;
  final List<TradingPosition> positions;
  final ValueChanged<TradingPosition> onClosePosition;

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  PositionState _positionFilter = PositionState.open;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final visiblePositions = widget.positions
        .where((position) => position.state == _positionFilter)
        .toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: PageWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeader(
              title: 'Portfolio',
              subtitle: 'Performance and trading positions · Demo',
            ),
            const SizedBox(height: 22),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TOTAL SIMULATED VALUE',
                    style: TextStyle(
                      color: mutedText(context),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    formatMoney(widget.demoBalance + 12490.50, widget.currency),
                    style: const TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.7,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '+${formatMoney(348.20, widget.currency)}  (+2.86%) today · simulated',
                    style: const TextStyle(
                      color: profitColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: const Row(
                      children: [
                        Expanded(
                          flex: 48,
                          child: SizedBox(
                            height: 8,
                            child: ColoredBox(color: Color(0xFFF6A93B)),
                          ),
                        ),
                        Expanded(
                          flex: 28,
                          child: SizedBox(
                            height: 8,
                            child: ColoredBox(color: Color(0xFF8798FF)),
                          ),
                        ),
                        Expanded(
                          flex: 14,
                          child: SizedBox(
                            height: 8,
                            child: ColoredBox(color: Color(0xFFB88BFF)),
                          ),
                        ),
                        Expanded(
                          flex: 10,
                          child: SizedBox(
                            height: 8,
                            child: ColoredBox(color: Color(0xFF5C9BFF)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Wrap(
                    spacing: 14,
                    runSpacing: 8,
                    children: [
                      LegendDot(color: Color(0xFFF6A93B), label: 'BTC 48%'),
                      LegendDot(color: Color(0xFF8798FF), label: 'ETH 28%'),
                      LegendDot(color: Color(0xFFB88BFF), label: 'SOL 14%'),
                      LegendDot(color: Color(0xFF5C9BFF), label: 'ADA 10%'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SurfaceCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              child: Wrap(
                spacing: 22,
                runSpacing: 12,
                children: const [
                  PerformanceMetric(label: 'WIN RATE', value: '72%'),
                  PerformanceMetric(label: 'CLOSED', value: '18 trades'),
                  PerformanceMetric(label: 'BEST SESSION', value: '+4.8%'),
                ],
              ),
            ),
            const SizedBox(height: 23),
            const SectionHeading(title: 'Trading positions'),
            const SizedBox(height: 4),
            Text(
              'Open, pending and closed orders are simulated.',
              style: TextStyle(color: mutedText(context), fontSize: 10),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: PositionState.values.map((state) {
                final selected = state == _positionFilter;
                final label = positionLabel(state);
                final count = widget.positions
                    .where((position) => position.state == state)
                    .length;
                return ChoiceChip(
                  label: Text('$label $count'),
                  selected: selected,
                  onSelected: (_) => setState(() => _positionFilter = state),
                  selectedColor: colors.primary.withValues(alpha: 0.17),
                  side: BorderSide.none,
                  labelStyle: TextStyle(
                    color: selected ? colors.primary : null,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            if (visiblePositions.isEmpty)
              const SurfaceCard(
                child: Center(child: Text('No positions in this demo state')),
              )
            else
              Column(
                children: visiblePositions.map((position) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: PositionRow(
                      position: position,
                      currency: widget.currency,
                      onClose: () => widget.onClosePosition(position),
                    ),
                  );
                }).toList(),
              ),
            const SizedBox(height: 25),
            const SectionHeading(title: 'Holdings · Simulated'),
            const SizedBox(height: 10),
            SurfaceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  HoldingRow(
                    symbol: 'BTC',
                    name: 'Bitcoin',
                    quantity: '0.0842 BTC',
                    valueUsd: 6475.20,
                    currency: widget.currency,
                    change: '+2.48%',
                    tint: Color(0xFFF6A93B),
                    icon: Icons.currency_bitcoin_rounded,
                  ),
                  HoldingRow(
                    symbol: 'ETH',
                    name: 'Ethereum',
                    quantity: '1.02 ETH',
                    valueUsd: 3521.64,
                    currency: widget.currency,
                    change: '+1.32%',
                    tint: Color(0xFF8798FF),
                    icon: Icons.diamond_outlined,
                  ),
                  HoldingRow(
                    symbol: 'SOL',
                    name: 'Solana',
                    quantity: '8.7 SOL',
                    valueUsd: 1295.30,
                    currency: widget.currency,
                    change: '-0.84%',
                    tint: Color(0xFFB88BFF),
                    icon: Icons.bolt_rounded,
                  ),
                  HoldingRow(
                    symbol: 'ADA',
                    name: 'Cardano',
                    quantity: '2,540 ADA',
                    valueUsd: 1198.36,
                    currency: widget.currency,
                    change: '+3.17%',
                    tint: Color(0xFF5C9BFF),
                    icon: Icons.water_drop_outlined,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }
}
