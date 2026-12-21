import 'package:exnes/models/trading_position.dart';

String positionLabel(PositionState state) => switch (state) {
  PositionState.open => 'Open',
  PositionState.pending => 'Pending',
  PositionState.closed => 'Closed',
};
