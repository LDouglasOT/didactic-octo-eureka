import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:exnes/components/demo_money_sheet.dart';
import 'package:exnes/components/trade_sheet.dart';
import 'package:exnes/models/demo_money_action.dart';
import 'package:exnes/models/market_asset.dart';
import 'package:exnes/models/trade_entry.dart';
import 'package:exnes/models/trading_position.dart';
import 'package:exnes/pages/activity_page.dart';
import 'package:exnes/pages/dashboard_page.dart';
import 'package:exnes/pages/markets_page.dart';
import 'package:exnes/pages/portfolio_page.dart';
import 'package:exnes/pages/profile_page.dart';
import 'package:exnes/pages/trade_page.dart';

class TradingShell extends StatefulWidget {
  const TradingShell({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<TradingShell> createState() => _TradingShellState();
}

class _TradingShellState extends State<TradingShell> {
  int _selectedPage = 0;
  String _selectedSymbol = 'BTCUSD';
  double _demoBalance = 24850.75;
  String _currency = 'USD';
  final List<TradeEntry> _transactions = [
    const TradeEntry(
      side: 'BUY',
      symbol: 'ETH',
      amount: 320,
      time: 'Today, 10:42 AM',
      isCredit: false,
    ),
    const TradeEntry(
      side: 'SELL',
      symbol: 'SOL',
      amount: 185,
      time: 'Yesterday, 4:18 PM',
      isCredit: true,
    ),
    const TradeEntry(
      side: 'BUY',
      symbol: 'BTC',
      amount: 500,
      time: 'Dec 12, 9:05 AM',
      isCredit: false,
    ),
  ];
  final List<TradingPosition> _positions = [
    TradingPosition(
      id: 'eurusd-open',
      asset: marketAssets[0],
      direction: 'LONG',
      sizeUsd: 2500,
      entryPrice: 1.0816,
      profitLoss: 42.80,
      state: PositionState.open,
      openedAt: 'Today, 09:14',
    ),
    TradingPosition(
      id: 'gold-open',
      asset: marketAssets[3],
      direction: 'SHORT',
      sizeUsd: 1800,
      entryPrice: 2171.40,
      profitLoss: -18.25,
      state: PositionState.open,
      openedAt: 'Today, 08:32',
    ),
    TradingPosition(
      id: 'gbpusd-pending',
      asset: marketAssets[1],
      direction: 'BUY LIMIT',
      sizeUsd: 1200,
      entryPrice: 1.2580,
      profitLoss: 0,
      state: PositionState.pending,
      openedAt: 'Today, 07:46',
    ),
    TradingPosition(
      id: 'btc-closed',
      asset: marketAssets[4],
      direction: 'LONG',
      sizeUsd: 900,
      entryPrice: 65200,
      profitLoss: 86.40,
      state: PositionState.closed,
      openedAt: 'Yesterday, 15:10',
    ),
  ];

  MarketAsset get _selectedAsset =>
      marketAssets.firstWhere((asset) => asset.symbol == _selectedSymbol);

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfilePage(
          isDarkMode: widget.isDarkMode,
          onThemeChanged: widget.onThemeChanged,
        ),
      ),
    );
  }

  Future<void> _openTradeSheet({required bool isBuy}) async {
    final asset = _selectedAsset;
    final order = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          TradeSheet(asset: asset, isBuy: isBuy, currency: _currency),
    );
    if (!mounted || order == null) return;
    if (isBuy && order > _demoBalance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not enough demo funds for this order.')),
      );
      return;
    }

    setState(() {
      _demoBalance += isBuy ? -order : order;
      _transactions.insert(
        0,
        TradeEntry(
          side: isBuy ? 'BUY' : 'SELL',
          symbol: asset.symbol,
          amount: order,
          time: 'Just now',
          isCredit: !isBuy,
        ),
      );
      _positions.insert(
        0,
        TradingPosition(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          asset: asset,
          direction: isBuy ? 'LONG' : 'SHORT',
          sizeUsd: order,
          entryPrice: asset.price,
          profitLoss: isBuy ? order * 0.012 : order * 0.008,
          state: PositionState.open,
          openedAt: 'Just now',
        ),
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Simulated ${isBuy ? 'buy' : 'sell'} added to demo history.',
        ),
      ),
    );
  }

  Future<void> _openMoneyAction(DemoMoneyAction action) async {
    final result = await showModalBottomSheet<DemoMoneyActionResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DemoMoneySheet(action: action, currency: _currency),
    );
    if (!mounted || result == null) return;
    if (action == DemoMoneyAction.withdraw && result.amountUsd > _demoBalance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not enough demo funds to withdraw.')),
      );
      return;
    }

    final label = switch (action) {
      DemoMoneyAction.deposit => 'DEPOSIT',
      DemoMoneyAction.withdraw => 'WITHDRAW',
      DemoMoneyAction.transfer => 'TRANSFER',
    };
    setState(() {
      if (action == DemoMoneyAction.deposit) {
        _demoBalance += result.amountUsd;
      } else if (action == DemoMoneyAction.withdraw) {
        _demoBalance -= result.amountUsd;
      }
      _transactions.insert(
        0,
        TradeEntry(
          side: label,
          symbol: result.destination,
          amount: result.amountUsd,
          time: 'Just now',
          isCredit: action == DemoMoneyAction.deposit,
        ),
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Demo $label recorded. No funds moved.')),
    );
  }

  void _closePosition(TradingPosition position) {
    setState(() {
      final index = _positions.indexWhere((item) => item.id == position.id);
      if (index < 0 || _positions[index].state != PositionState.open) return;
      _positions[index] = position.copyWith(state: PositionState.closed);
      _demoBalance += position.profitLoss;
      _transactions.insert(
        0,
        TradeEntry(
          side: 'CLOSE',
          symbol: position.asset.symbol,
          amount: position.profitLoss.abs(),
          time: 'Just now',
          isCredit: position.profitLoss >= 0,
        ),
      );
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Demo position closed.')));
  }

  Widget _pageForIndex() {
    switch (_selectedPage) {
      case 1:
        return TradePage(
          asset: _selectedAsset,
          demoBalance: _demoBalance,
          currency: _currency,
          onAssetChanged: (asset) =>
              setState(() => _selectedSymbol = asset.symbol),
          onBuy: () => _openTradeSheet(isBuy: true),
          onSell: () => _openTradeSheet(isBuy: false),
        );
      case 3:
        return PortfolioPage(
          demoBalance: _demoBalance,
          currency: _currency,
          positions: _positions,
          onClosePosition: _closePosition,
        );
      case 4:
        return ActivityPage(transactions: _transactions, currency: _currency);
      default:
        return DashboardPage(
          demoBalance: _demoBalance,
          transactions: _transactions,
          onDeposit: () => _openMoneyAction(DemoMoneyAction.deposit),
          onWithdraw: () => _openMoneyAction(DemoMoneyAction.withdraw),
          onTransfer: () => _openMoneyAction(DemoMoneyAction.transfer),
          onMarketsTap: () => setState(() => _selectedPage = 1),
          onTradeTap: () => setState(() => _selectedPage = 2),
          onActivityTap: () => setState(() => _selectedPage = 4),
          onProfileTap: _openProfile,
          onSelectAsset: (asset) => setState(() {
            _selectedSymbol = asset.symbol;
            _selectedPage = 2;
          }),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.025, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: KeyedSubtree(
            key: ValueKey(_selectedPage),
            child: _pageForIndex(),
          ),
        ),
      ),
      bottomNavigationBar: _TradingBottomBar(
        selectedIndex: _selectedPage,
        onSelected: (index) => setState(() => _selectedPage = index),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom navigation bar
// ---------------------------------------------------------------------------

enum _NavGlyph { accounts, trade, insights, performance, profile }

class _NavItemData {
  const _NavItemData({
    required this.key,
    required this.label,
    required this.glyph,
    this.showBadge = false,
  });

  final Key key;
  final String label;
  final _NavGlyph glyph;
  final bool showBadge;
}

class _TradingBottomBar extends StatelessWidget {
  const _TradingBottomBar({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _items = [
    _NavItemData(
      key: ValueKey('navigation-home'),
      label: 'Accounts',
      glyph: _NavGlyph.accounts,
    ),
    _NavItemData(
      key: ValueKey('navigation-markets'),
      label: 'Trade',
      glyph: _NavGlyph.trade,
    ),
    _NavItemData(
      key: ValueKey('navigation-trade'),
      label: 'Insights',
      glyph: _NavGlyph.insights,
    ),
    _NavItemData(
      key: ValueKey('navigation-portfolio'),
      label: 'Performance',
      glyph: _NavGlyph.performance,
    ),
    _NavItemData(
      key: ValueKey('navigation-activity'),
      label: 'Profile',
      glyph: _NavGlyph.profile,
      showBadge: true,
    ),
  ];

  static const _background = Color(0xFF14171C);
  static const _inactive = Color(0xFF9AA0A6);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: _background,
        border: Border(top: BorderSide(color: Color(0xFF23272E), width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: _NavItem(
                    key: _items[i].key,
                    data: _items[i],
                    selected: i == selectedIndex,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    super.key,
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final _NavItemData data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : _TradingBottomBar._inactive;

    return InkResponse(
      onTap: onTap,
      radius: 36,
      highlightShape: BoxShape.circle,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              CustomPaint(
                size: const Size.square(24),
                painter: _NavGlyphPainter(data.glyph, color),
              ),
              if (data.showBadge)
                Positioned(
                  right: -1,
                  top: -1,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF3B30),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            data.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              color: color,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Outlined navigation icons, drawn on a 24x24 grid and scaled to fit.
class _NavGlyphPainter extends CustomPainter {
  const _NavGlyphPainter(this.glyph, this.color);

  final _NavGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    RRect box(double l, double t, double r, double b, [double radius = 1.6]) =>
        RRect.fromRectAndRadius(
          Rect.fromLTRB(l, t, r, b),
          Radius.circular(radius),
        );

    switch (glyph) {
      case _NavGlyph.accounts:
        // Four outlined tiles of alternating heights.
        canvas.drawRRect(box(3.5, 3.5, 10.5, 12.5), stroke);
        canvas.drawRRect(box(13.5, 3.5, 20.5, 9.5), stroke);
        canvas.drawRRect(box(3.5, 15.5, 10.5, 20.5), stroke);
        canvas.drawRRect(box(13.5, 12.5, 20.5, 20.5), stroke);
        break;

      case _NavGlyph.trade:
        // Two candlesticks.
        canvas.drawLine(const Offset(7, 3.5), const Offset(7, 8), stroke);
        canvas.drawLine(const Offset(7, 16), const Offset(7, 20.5), stroke);
        canvas.drawRRect(box(4.8, 8, 9.2, 16, 1.2), stroke);
        canvas.drawLine(const Offset(17, 2.5), const Offset(17, 6), stroke);
        canvas.drawLine(const Offset(17, 15), const Offset(17, 18.5), stroke);
        canvas.drawRRect(box(14.8, 6, 19.2, 15, 1.2), stroke);
        break;

      case _NavGlyph.insights:
        // Globe: outline, meridian and equator.
        canvas.drawCircle(const Offset(12, 12), 9, stroke);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(12, 12), width: 8, height: 18),
          stroke,
        );
        canvas.drawLine(const Offset(3, 12), const Offset(21, 12), stroke);
        break;

      case _NavGlyph.performance:
        // Three ascending outlined bars.
        canvas.drawRRect(box(3.5, 13, 8, 20.5, 1.2), stroke);
        canvas.drawRRect(box(9.8, 8.5, 14.2, 20.5, 1.2), stroke);
        canvas.drawRRect(box(16, 3.5, 20.5, 20.5, 1.2), stroke);
        break;

      case _NavGlyph.profile:
        // Circled person.
        canvas.drawCircle(const Offset(12, 12), 9.5, stroke);
        canvas.drawCircle(const Offset(12, 10), 3, stroke);
        final shoulders = Path()
          ..addArc(
            Rect.fromCenter(
              center: const Offset(12, 19),
              width: 12,
              height: 10,
            ),
            math.pi,
            math.pi,
          );
        canvas.drawPath(shoulders, stroke);
        break;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_NavGlyphPainter old) =>
      old.glyph != glyph || old.color != color;
}
