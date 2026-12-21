import 'package:exnes/models/market_asset.dart';

const double demoUgxPerUsd = 3750;

String formatMoney(double amountUsd, String currency) {
  if (currency == 'UGX') {
    return 'UGX ${_groupDigits((amountUsd * demoUgxPerUsd).round())}';
  }
  final pieces = amountUsd.abs().toStringAsFixed(2).split('.');
  final sign = amountUsd < 0 ? '−' : '';
  return '$sign\$${_groupDigits(int.parse(pieces.first))}.${pieces.last}';
}

String _groupDigits(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) buffer.write(',');
    buffer.write(digits[index]);
  }
  return value < 0 ? '-$buffer' : buffer.toString();
}

String formatMarketPrice(MarketAsset asset) {
  return formatMarketPriceAt(asset, asset.price);
}

String formatMarketPriceAt(MarketAsset asset, double price) {
  if (asset.category == 'Forex') {
    return price.toStringAsFixed(asset.symbol == 'USDJPY' ? 3 : 5);
  }
  if (asset.category == 'Indices') {
    return price.toStringAsFixed(1);
  }
  return '\$${price.toStringAsFixed(2)}';
}
