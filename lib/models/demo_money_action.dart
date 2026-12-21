enum DemoMoneyAction { deposit, withdraw, transfer }

class DemoMoneyActionResult {
  const DemoMoneyActionResult({
    required this.amountUsd,
    required this.destination,
  });

  final double amountUsd;
  final String destination;
}
