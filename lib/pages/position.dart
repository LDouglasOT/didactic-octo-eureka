enum TradeSide { buy, sell }

extension TradeSideLabel on TradeSide {
  String get label => this == TradeSide.buy ? 'Buy' : 'Sell';
}

/// A (possibly grouped) open position shown in the "Open" tab.
class OpenPosition {
  const OpenPosition({
    required this.symbol,
    required this.side,
    required this.lots,
    required this.openPrice,
    required this.currentPrice,
    required this.profit,
    this.count = 1,
    this.marketClosedOpensAt,
  });

  final String symbol;
  final TradeSide side;
  final double lots;

  /// Average open price.
  final double openPrice;
  final double currentPrice;
  final double profit;

  /// Number of positions grouped in this row (the grey badge).
  final int count;

  /// e.g. '21 Dec 03:05'. When set, "Market is closed. Opens ..." is shown.
  final String? marketClosedOpensAt;
}

/// A closed trade shown in the "Closed" tab.
class ClosedPosition {
  const ClosedPosition({
    required this.symbol,
    required this.side,
    required this.lots,
    required this.openPrice,
    required this.closePrice,
    required this.profit,
    required this.closedAt,
    this.closeReason = 'TP', // 'TP', 'SL' or '' for manual
  });

  final String symbol;
  final TradeSide side;
  final double lots;
  final double openPrice;
  final double closePrice;
  final double profit;
  final DateTime closedAt;
  final String closeReason;
}

// ---------------------------------------------------------------------------
// Demo data matching the reference screenshots
// ---------------------------------------------------------------------------

final List<OpenPosition> demoOpenPositions = [
  const OpenPosition(
    symbol: 'XAU/USD',
    side: TradeSide.buy,
    lots: 0.46,
    openPrice: 3596.479,
    currentPrice: 3656.931,
    profit: 2780.79,
    count: 8,
    marketClosedOpensAt: '21 Dec 03:05',
  ),
];

List<ClosedPosition> buildDemoClosedPositions() {
  final now = DateTime.now();
  final yesterday = DateTime(now.year, now.month, now.day - 1, 14, 30);
  return [
    ClosedPosition(
      symbol: 'XAU/USD',
      side: TradeSide.buy,
      lots: 0.10,
      openPrice: 3655.319,
      closePrice: 3656.175,
      profit: 8.56,
      closedAt: yesterday,
    ),
    ClosedPosition(
      symbol: 'XAU/USD',
      side: TradeSide.buy,
      lots: 0.10,
      openPrice: 3655.524,
      closePrice: 3656.351,
      profit: 8.27,
      closedAt: yesterday.subtract(const Duration(minutes: 20)),
    ),
    ClosedPosition(
      symbol: 'XAU/USD',
      side: TradeSide.buy,
      lots: 0.10,
      openPrice: 3655.493,
      closePrice: 3656.188,
      profit: 6.95,
      closedAt: yesterday.subtract(const Duration(minutes: 45)),
    ),
  ];
}
