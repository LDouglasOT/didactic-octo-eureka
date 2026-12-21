import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:exnes/models/market_asset.dart';
import 'package:exnes/utils/app_colors.dart';

class InteractiveChart extends StatefulWidget {
  const InteractiveChart({
    super.key,
    required this.range,
    required this.color,
    required this.asset,
  });

  final String range;
  final Color color;
  final MarketAsset asset;

  @override
  State<InteractiveChart> createState() => _InteractiveChartState();
}

class _InteractiveChartState extends State<InteractiveChart> {
  double? _selectedX;

  void _updateSelection(Offset localPosition, double width) {
    setState(() => _selectedX = (localPosition.dx / width).clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) =>
              _updateSelection(details.localPosition, constraints.maxWidth),
          onPanUpdate: (details) =>
              _updateSelection(details.localPosition, constraints.maxWidth),
          child: CustomPaint(
            size: Size.infinite,
            painter: _CandlestickChartPainter(
              color: widget.color,
              isDark: Theme.of(context).brightness == Brightness.dark,
              selectedX: _selectedX,
              range: widget.range,
              asset: widget.asset,
            ),
          ),
        );
      },
    );
  }
}

class _CandlestickChartPainter extends CustomPainter {
  const _CandlestickChartPainter({
    required this.color,
    required this.isDark,
    required this.selectedX,
    required this.range,
    required this.asset,
  });

  final Color color;
  final bool isDark;
  final double? selectedX;
  final String range;
  final MarketAsset asset;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 7.0;
    const right = 7.0;
    const top = 10.0;
    const bottom = 10.0;
    final chartWidth = size.width - left - right;
    final chartHeight = size.height - top - bottom;
    final gridPaint = Paint()
      ..color = appDivider.withValues(alpha: isDark ? 0.8 : 0.55)
      ..strokeWidth = 1;
    for (var index = 0; index < 4; index++) {
      final y = top + chartHeight * index / 3;
      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        gridPaint,
      );
    }

    const candleCount = 36;
    final rangeOffset = range.length * 0.17;
    final candles = List.generate(candleCount, (index) {
      final open =
          0.52 +
          math.sin(index * 0.46 + rangeOffset) * 0.15 +
          math.sin(index * 0.17) * 0.07;
      final movement =
          math.sin(index * 1.17 + asset.change) * 0.075 +
          asset.change.sign * 0.018;
      final close = (open - movement).clamp(0.13, 0.87).toDouble();
      return (
        open: open,
        close: close,
        high: (math.min(open, close) - 0.035).clamp(0.08, 0.9),
        low: (math.max(open, close) + 0.035).clamp(0.1, 0.92),
      );
    });
    final candleStep = chartWidth / candleCount;
    final candleWidth = math.max(3.0, candleStep * 0.56);
    for (var index = 0; index < candles.length; index++) {
      final candle = candles[index];
      final centerX = left + candleStep * (index + 0.5);
      final openY = top + chartHeight * candle.open;
      final closeY = top + chartHeight * candle.close;
      final highY = top + chartHeight * candle.high;
      final lowY = top + chartHeight * candle.low;
      final rising = candle.close < candle.open;
      final candleColor = rising ? profitColor : lossColor;
      final wickPaint = Paint()
        ..color = candleColor
        ..strokeWidth = 1.2;
      canvas.drawLine(Offset(centerX, highY), Offset(centerX, lowY), wickPaint);
      final body = Rect.fromLTRB(
        centerX - candleWidth / 2,
        math.min(openY, closeY),
        centerX + candleWidth / 2,
        math
            .max(openY, closeY)
            .clamp(math.min(openY, closeY) + 2, size.height - bottom),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(body, const Radius.circular(1.2)),
        Paint()..color = candleColor,
      );
    }

    if (selectedX case final x?) {
      final selectedIndex = (x * (candleCount - 1)).round();
      final candle = candles[selectedIndex];
      final centerX = left + candleStep * (selectedIndex + 0.5);
      final selectedY = top + chartHeight * candle.close;
      final markerPaint = Paint()
        ..color = color.withValues(alpha: 0.55)
        ..strokeWidth = 1;
      canvas.drawLine(
        Offset(centerX, top),
        Offset(centerX, size.height - bottom),
        markerPaint,
      );
      canvas.drawCircle(
        Offset(centerX, selectedY),
        5,
        Paint()..color = color.withValues(alpha: 0.18),
      );
      canvas.drawCircle(
        Offset(centerX, selectedY),
        2.5,
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CandlestickChartPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.isDark != isDark ||
      oldDelegate.selectedX != selectedX ||
      oldDelegate.range != range ||
      oldDelegate.asset != asset;
}

class MiniChartPainter extends CustomPainter {
  const MiniChartPainter({required this.color, required this.points});

  final Color color;
  final List<double> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final path = Path();
    for (var index = 0; index < points.length; index++) {
      final point = Offset(
        size.width * index / (points.length - 1),
        size.height * points[index],
      );
      if (index == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant MiniChartPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.points != points;
}
