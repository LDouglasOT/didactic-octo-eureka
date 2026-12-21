class TradeEntry {
  const TradeEntry({
    required this.side,
    required this.symbol,
    required this.amount,
    required this.time,
    this.isCredit,
  });

  final String side;
  final String symbol;
  final double amount;
  final String time;
  final bool? isCredit;

  bool get isCashCredit => isCredit ?? side == 'SELL';
}
