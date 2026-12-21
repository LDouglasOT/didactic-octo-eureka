import 'package:exnes/models/market_asset.dart';

enum PositionState { open, pending, closed }

class TradingPosition {
  const TradingPosition({
    required this.id,
    required this.asset,
    required this.direction,
    required this.sizeUsd,
    required this.entryPrice,
    required this.profitLoss,
    required this.state,
    required this.openedAt,
  });

  final String id;
  final MarketAsset asset;
  final String direction;
  final double sizeUsd;
  final double entryPrice;
  final double profitLoss;
  final PositionState state;
  final String openedAt;

  TradingPosition copyWith({PositionState? state}) => TradingPosition(
    id: id,
    asset: asset,
    direction: direction,
    sizeUsd: sizeUsd,
    entryPrice: entryPrice,
    profitLoss: profitLoss,
    state: state ?? this.state,
    openedAt: openedAt,
  );
}
