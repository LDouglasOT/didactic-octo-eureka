import 'package:material_ui/material_ui.dart';

class MarketAsset {
  const MarketAsset({
    required this.symbol,
    required this.name,
    required this.category,
    required this.price,
    required this.change,
    required this.icon,
    required this.tint,
  });

  final String symbol;
  final String name;
  final String category;
  final double price;
  final double change;
  final IconData icon;
  final Color tint;
}

const marketAssets = <MarketAsset>[
  MarketAsset(
    symbol: 'EURUSD',
    name: 'Euro / US Dollar',
    category: 'Forex',
    price: 1.0842,
    change: 0.24,
    icon: Icons.currency_exchange_rounded,
    tint: Color(0xFF61B7E8),
  ),
  MarketAsset(
    symbol: 'GBPUSD',
    name: 'Pound / US Dollar',
    category: 'Forex',
    price: 1.2638,
    change: -0.12,
    icon: Icons.currency_exchange_rounded,
    tint: Color(0xFF8798FF),
  ),
  MarketAsset(
    symbol: 'USDJPY',
    name: 'US Dollar / Yen',
    category: 'Forex',
    price: 149.24,
    change: 0.36,
    icon: Icons.currency_exchange_rounded,
    tint: Color(0xFF7FA4FF),
  ),
  MarketAsset(
    symbol: 'XAUUSD',
    name: 'Gold / US Dollar',
    category: 'Metals',
    price: 2164.80,
    change: 0.58,
    icon: Icons.monetization_on_outlined,
    tint: Color(0xFFF2C66D),
  ),
  MarketAsset(
    symbol: 'BTCUSD',
    name: 'Bitcoin',
    category: 'Crypto',
    price: 67482.18,
    change: 2.48,
    icon: Icons.currency_bitcoin_rounded,
    tint: Color(0xFFF6A93B),
  ),
  MarketAsset(
    symbol: 'ETHUSD',
    name: 'Ethereum',
    category: 'Crypto',
    price: 3521.64,
    change: 1.32,
    icon: Icons.diamond_outlined,
    tint: Color(0xFF8798FF),
  ),
  MarketAsset(
    symbol: 'SOLUSD',
    name: 'Solana',
    category: 'Crypto',
    price: 148.92,
    change: -0.84,
    icon: Icons.bolt_rounded,
    tint: Color(0xFFB88BFF),
  ),
  MarketAsset(
    symbol: 'US30',
    name: 'Dow Jones Industrial Average',
    category: 'Indices',
    price: 38921.4,
    change: 0.41,
    icon: Icons.stacked_line_chart_rounded,
    tint: Color(0xFF9A8BE8),
  ),
  MarketAsset(
    symbol: 'NAS100',
    name: 'Nasdaq 100',
    category: 'Indices',
    price: 18234.7,
    change: 0.76,
    icon: Icons.stacked_line_chart_rounded,
    tint: Color(0xFF7FA4FF),
  ),
  MarketAsset(
    symbol: 'SPX500',
    name: 'S&P 500',
    category: 'Indices',
    price: 5132.2,
    change: 0.29,
    icon: Icons.stacked_line_chart_rounded,
    tint: Color(0xFFB88BFF),
  ),
];
