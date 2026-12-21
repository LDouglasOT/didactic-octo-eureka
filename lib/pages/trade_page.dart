import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:exnes/components/trade_button.dart';
import 'package:exnes/models/market_asset.dart';
import 'package:exnes/utils/formatters.dart';
import 'package:exnes/utils/theme_helpers.dart';

const Color _upColor = Color(0xFF2F8BFF);
const Color _downColor = Color(0xFFFF4D3D);
const Color _leverageColor = Color(0xFFE5392B);

class TradePage extends StatefulWidget {
  const TradePage({
    super.key,
    required this.asset,
    required this.demoBalance,
    required this.currency,
    required this.onAssetChanged,
    required this.onBuy,
    required this.onSell,
    this.assets = const [],
  });

  final MarketAsset asset;

  /// Full list of tradable assets. Falls back to [asset] if left empty.
  final List<MarketAsset> assets;
  final double demoBalance;
  final String currency;
  final ValueChanged<MarketAsset> onAssetChanged;
  final VoidCallback onBuy;
  final VoidCallback onSell;

  @override
  State<TradePage> createState() => _TradePageState();
}

class _TradePageState extends State<TradePage> {
  static const _tabs = [
    'Favorites',
    'Most traded',
    'Top Movers',
    'Majors',
    'Metals',
    'Crypto',
  ];

  static const _metals = {'XAU/USD', 'XAG/USD'};
  static const _crypto = {'BTC', 'ETH'};
  static const _majors = {'USD/JPY', 'EUR/USD', 'GBP/USD', 'USD/CHF'};

  int _tab = 0;
  bool _editing = false;
  List<String> _manualOrder = [];

  List<MarketAsset> get _all =>
      widget.assets.isEmpty ? [widget.asset] : widget.assets;

  List<MarketAsset> get _visible {
    final all = [..._all];
    switch (_tab) {
      case 2:
        all.sort((a, b) => b.change.abs().compareTo(a.change.abs()));
        return all;
      case 3:
        return all.where((a) => _majors.contains(a.symbol)).toList();
      case 4:
        return all.where((a) => _metals.contains(a.symbol)).toList();
      case 5:
        return all.where((a) => _crypto.contains(a.symbol)).toList();
      default:
        final index = {
          for (var i = 0; i < _manualOrder.length; i++) _manualOrder[i]: i,
        };
        all.sort((a, b) {
          final ia = index[a.symbol] ?? 9999;
          final ib = index[b.symbol] ?? 9999;
          return ia.compareTo(ib);
        });
        return all;
    }
  }

  void _reorder(int oldIndex, int newIndex) {
    final list = _visible.map((e) => e.symbol).toList();
    if (newIndex > oldIndex) newIndex -= 1;
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    setState(() => _manualOrder = list);
  }

  void _openTradeSheet(MarketAsset asset) {
    widget.onAssetChanged(asset);
    final colors = Theme.of(context).colorScheme;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF131A20)
          : colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _AssetBadge(symbol: asset.symbol),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            asset.symbol,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _assetName(asset.symbol),
                            style: TextStyle(
                              fontSize: 12,
                              color: mutedText(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatMarketPrice(asset),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        _ChangeText(change: asset.change),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Available demo funds · '
                  '${formatMoney(widget.demoBalance, widget.currency)}',
                  style: TextStyle(fontSize: 12, color: mutedText(context)),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TradeButton(
                        label: 'Buy ${asset.symbol}',
                        icon: Icons.north_east_rounded,
                        isBuy: true,
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          widget.onBuy();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TradeButton(
                        label: 'Sell ${asset.symbol}',
                        icon: Icons.south_west_rounded,
                        isBuy: false,
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          widget.onSell();
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Demo mode · prices are simulated and no real funds are used.',
                  style: TextStyle(fontSize: 10.5, color: mutedText(context)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final assets = _visible;
    final reorderable = _editing && _tab == 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Center(
          child: _BalancePill(
            amount: widget.demoBalance,
            currency: widget.currency,
          ),
        ),
        const SizedBox(height: 22),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Trade',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.alarm_rounded, size: 26),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        _TabsBar(
          tabs: _tabs,
          selected: _tab,
          onSelected: (i) => setState(() {
            _tab = i;
            _editing = false;
          }),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              _Chip(
                child: Text(
                  _tab == 2 ? 'Sorted by change' : 'Sorted manually',
                  style: TextStyle(
                    fontSize: 13,
                    color: mutedText(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (_tab == 0)
                _Chip(
                  onTap: () => setState(() => _editing = !_editing),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _editing ? 'Done' : 'Edit',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        _editing ? Icons.check_rounded : Icons.edit_outlined,
                        size: 16,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: assets.isEmpty
              ? Center(
                  child: Text(
                    'No instruments in this list',
                    style: TextStyle(color: mutedText(context)),
                  ),
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  buildDefaultDragHandles: false,
                  onReorder: _reorder,
                  itemCount: assets.length,
                  proxyDecorator: (child, _, __) =>
                      Material(color: Colors.transparent, child: child),
                  itemBuilder: (context, index) {
                    final asset = assets[index];
                    return Padding(
                      key: ValueKey(asset.symbol),
                      padding: const EdgeInsets.only(bottom: 9),
                      child: _MarketRow(
                        asset: asset,
                        isDark: isDark,
                        editing: reorderable,
                        index: index,
                        onTap: () => _openTradeSheet(asset),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Header pieces
// ---------------------------------------------------------------------------

class _BalancePill extends StatelessWidget {
  const _BalancePill({required this.amount, required this.currency});

  final double amount;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 10, 12, 10),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF161C23)
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${amount.toStringAsFixed(2).replaceAll('.', ',')} $currency',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.more_vert_rounded, size: 18),
        ],
      ),
    );
  }
}

class _TabsBar extends StatelessWidget {
  const _TabsBar({
    required this.tabs,
    required this.selected,
    required this.onSelected,
  });

  final List<String> tabs;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.onSurface;
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: mutedText(context).withValues(alpha: 0.25)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 20),
              child: Row(
                children: [
                  for (var i = 0; i < tabs.length; i++)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelected(i),
                      child: Container(
                        margin: const EdgeInsets.only(right: 24),
                        padding: const EdgeInsets.only(bottom: 12, top: 8),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              width: 2,
                              color: i == selected
                                  ? primary
                                  : Colors.transparent,
                            ),
                          ),
                        ),
                        child: Text(
                          tabs[i],
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: i == selected ? primary : mutedText(context),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 16, 4),
            child: IconButton(
              onPressed: () {},
              icon: const Icon(Icons.search_rounded, size: 28),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark
          ? const Color(0xFF1A2129)
          : Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: child,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Market row
// ---------------------------------------------------------------------------

class _MarketRow extends StatelessWidget {
  const _MarketRow({
    required this.asset,
    required this.isDark,
    required this.editing,
    required this.index,
    required this.onTap,
  });

  final MarketAsset asset;
  final bool isDark;
  final bool editing;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final up = asset.change >= 0;
    final lineColor = up ? _upColor : _downColor;

    return Material(
      color: isDark
          ? const Color(0xFF131A20)
          : Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: editing ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          child: Row(
            children: [
              Expanded(
                flex: 11,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _AssetBadge(symbol: asset.symbol),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            asset.symbol,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const _LeverageBars(),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      _assetName(asset.symbol),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: mutedText(context)),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 8,
                child: SizedBox(
                  height: 36,
                  child: CustomPaint(
                    painter: _SparklinePainter(
                      data: _series(asset.symbol, asset.change),
                      color: lineColor,
                      guideColor: mutedText(context),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (editing)
                ReorderableDragStartListener(
                  index: index,
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.drag_handle_rounded),
                  ),
                )
              else
                SizedBox(
                  width: 84,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          formatMarketPrice(asset),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 7),
                      _ChangeText(change: asset.change),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChangeText extends StatelessWidget {
  const _ChangeText({required this.change});

  final double change;

  @override
  Widget build(BuildContext context) {
    final up = change >= 0;
    final color = up ? _upColor : _downColor;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
          size: 14,
          color: color,
        ),
        Text(
          '${change.abs().toStringAsFixed(2)}%',
          style: TextStyle(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _LeverageBars extends StatelessWidget {
  const _LeverageBars();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        3,
        (i) => Container(
          width: 4.5,
          height: 13,
          margin: EdgeInsets.only(right: i == 2 ? 0 : 1.5),
          decoration: BoxDecoration(
            color: _leverageColor,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Asset badge (icon)
// ---------------------------------------------------------------------------

class _BadgeStyle {
  const _BadgeStyle(this.text, this.bg, this.fg, [this.second]);

  final String text;
  final Color bg;
  final Color fg;
  final _BadgeStyle? second;
}

_BadgeStyle _badgeFor(String symbol) {
  switch (symbol) {
    case 'BTC':
      return const _BadgeStyle('₿', Color(0xFFF7931A), Colors.white);
    case 'ETH':
      return const _BadgeStyle('Ξ', Colors.white, Color(0xFF3C3C3D));
    case 'XAU/USD':
      return const _BadgeStyle(
        'Au',
        Color(0xFFC9A55C),
        Colors.white,
        _BadgeStyle('US', Color(0xFF3C5BA8), Colors.white),
      );
    case 'XAG/USD':
      return const _BadgeStyle(
        'Ag',
        Color(0xFFB8BCC2),
        Colors.white,
        _BadgeStyle('US', Color(0xFF3C5BA8), Colors.white),
      );
    case 'USOIL':
      return const _BadgeStyle('◆', Colors.white, Colors.black);
    case 'USD/JPY':
      return const _BadgeStyle(
        'US',
        Color(0xFF3C5BA8),
        Colors.white,
        _BadgeStyle('JP', Colors.white, Color(0xFFD7141A)),
      );
    case 'EUR/USD':
      return const _BadgeStyle(
        'EU',
        Color(0xFF1E4FA3),
        Colors.white,
        _BadgeStyle('US', Color(0xFF3C5BA8), Colors.white),
      );
    case 'USTEC':
      return const _BadgeStyle('NDX', Color(0xFF3C5BA8), Colors.white);
    default:
      final letters = symbol.length >= 2 ? symbol.substring(0, 2) : symbol;
      return _BadgeStyle(letters, const Color(0xFF3C4A5A), Colors.white);
  }
}

class _AssetBadge extends StatelessWidget {
  const _AssetBadge({required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context) {
    final style = _badgeFor(symbol);
    Widget circle(_BadgeStyle s, double size) => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: s.bg,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white24, width: 1),
      ),
      child: Text(
        s.text,
        style: TextStyle(
          color: s.fg,
          fontSize: size * (s.text.length > 2 ? 0.28 : 0.38),
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    return SizedBox(
      width: 36,
      height: 36,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            bottom: 0,
            child: circle(style, style.second == null ? 36 : 28),
          ),
          if (style.second != null)
            Positioned(right: 0, top: 0, child: circle(style.second!, 20)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sparkline
// ---------------------------------------------------------------------------

List<double> _series(String symbol, double change) {
  final rnd = math.Random(symbol.codeUnits.fold<int>(7, (a, b) => a * 31 + b));
  final points = <double>[];
  var value = 0.0;
  final drift = change.sign * 0.05;
  for (var i = 0; i < 70; i++) {
    value += (rnd.nextDouble() - 0.5) * 0.9 + drift;
    points.add(value);
  }
  return points;
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({
    required this.data,
    required this.color,
    required this.guideColor,
  });

  final List<double> data;
  final Color color;
  final Color guideColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;
    final minV = data.reduce(math.min);
    final maxV = data.reduce(math.max);
    final range = (maxV - minV) == 0 ? 1.0 : (maxV - minV);

    double yFor(double v) =>
        size.height - ((v - minV) / range) * (size.height - 4) - 2;

    // Dashed "open price" guide
    final guideY = yFor(data.first);
    final guidePaint = Paint()
      ..color = guideColor.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    const dash = 4.0;
    const gap = 3.0;
    for (double x = 0; x < size.width; x += dash + gap) {
      canvas.drawLine(
        Offset(x, guideY),
        Offset(math.min(x + dash, size.width), guideY),
        guidePaint,
      );
    }

    final path = Path();
    for (var i = 0; i < data.length; i++) {
      final x = i / (data.length - 1) * size.width;
      final y = yFor(data[i]);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter old) =>
      old.color != color || old.data != data;
}

// ---------------------------------------------------------------------------
// Names
// ---------------------------------------------------------------------------

String _assetName(String symbol) {
  const names = {
    'BTC': 'Bitcoin vs US Dollar',
    'ETH': 'Ethereum vs US Dollar',
    'XAU/USD': 'Gold vs US Dollar',
    'XAG/USD': 'Silver vs US Dollar',
    'USOIL': 'Crude Oil',
    'USD/JPY': 'US Dollar vs Japanese Yen',
    'EUR/USD': 'Euro vs US Dollar',
    'GBP/USD': 'British Pound vs US Dollar',
    'USD/CHF': 'US Dollar vs Swiss Franc',
    'USTEC': 'US Tech 100 Index',
  };
  return names[symbol] ?? symbol;
}
