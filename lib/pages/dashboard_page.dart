import 'package:exnes/pages/position.dart';
import 'package:material_ui/material_ui.dart';

import 'package:exnes/components/page_layout.dart';
import 'package:exnes/models/market_asset.dart';
import 'package:exnes/models/trade_entry.dart';

/// The dashboard is USD-only.
const String _currency = 'USD';

/// Colors used by the Accounts-style dashboard.
class _Palette {
  static const bg = Color(0xFF05080B);
  static const card = Color(0xFF141B22);
  static const tile = Color(0xFF111920);
  static const chip = Color(0xFF222B33);
  static const border = Color(0xFF2A343D);
  static const divider = Color(0xFF2A343D);
  static const yellow = Color(0xFFFFE600);
  static const text = Colors.white;
  static const muted = Color(0xFF8A96A0);
  static const up = Color(0xFF3D9BFF);
  static const upBg = Color(0xFF12304D);
  static const down = Color(0xFFFF5A5F);
  static const downBg = Color(0xFF3A1A1E);
  static const alert = Color(0xFFFF3B30);
  static const profit = Color(0xFF7BD88F);
  static const loss = Color(0xFFFF6B6B);
  static const buy = Color(0xFF1E88E5);
  static const sell = Color(0xFFFF5A5F);
  static const badge = Color(0xFF6E8294);
  static const menu = Color(0xFF1B2128);
}

enum _OrderTab { open, pending, closed }

// ---------------------------------------------------------------------------
// Open position view-models (grouped by symbol)
// ---------------------------------------------------------------------------

/// One individual open order inside a symbol group.
class _PositionRow {
  const _PositionRow({
    required this.side,
    required this.lots,
    required this.openPrice,
    required this.currentPrice,
    required this.profit,
    this.hasTp = false,
    this.hasSl = false,
  });

  final TradeSide side;
  final double lots;
  final double openPrice;
  final double currentPrice;
  final double profit;
  final bool hasTp;
  final bool hasSl;
}

/// A symbol section (e.g. XAU/USD) that expands to show its orders.
class _PositionGroup {
  const _PositionGroup({
    required this.symbol,
    required this.rows,
    this.marketClosedOpensAt,
  });

  final String symbol;
  final List<_PositionRow> rows;
  final String? marketClosedOpensAt;

  int get count => rows.length;
  double get total => rows.fold<double>(0, (s, r) => s + r.profit);
}

/// Demo data shown when no real open positions are passed in.
/// Gold profit = (current - open) * lots * 100.
const List<_PositionGroup> _sampleGroups = [
  _PositionGroup(
    symbol: 'XAU/USD',
    marketClosedOpensAt: '21 Dec 03:05',
    rows: [
      _PositionRow(
        side: TradeSide.buy,
        lots: 0.10,
        openPrice: 3646.462,
        currentPrice: 3656.931,
        profit: 104.69,
        hasTp: true,
        hasSl: true,
      ),
      _PositionRow(
        side: TradeSide.buy,
        lots: 0.10,
        openPrice: 3646.564,
        currentPrice: 3656.931,
        profit: 103.67,
        hasTp: true,
        hasSl: true,
      ),
      _PositionRow(
        side: TradeSide.buy,
        lots: 0.10,
        openPrice: 3646.603,
        currentPrice: 3656.931,
        profit: 103.28,
        hasTp: true,
        hasSl: true,
      ),
      _PositionRow(
        side: TradeSide.buy,
        lots: 0.02,
        openPrice: 3584.340,
        currentPrice: 3656.931,
        profit: 145.18,
      ),
      _PositionRow(
        side: TradeSide.buy,
        lots: 0.02,
        openPrice: 3585.066,
        currentPrice: 3656.931,
        profit: 143.73,
      ),
      _PositionRow(
        side: TradeSide.buy,
        lots: 0.02,
        openPrice: 3584.654,
        currentPrice: 3656.931,
        profit: 144.55,
      ),
      _PositionRow(
        side: TradeSide.buy,
        lots: 0.02,
        openPrice: 3585.210,
        currentPrice: 3656.931,
        profit: 143.44,
      ),
      _PositionRow(
        side: TradeSide.buy,
        lots: 0.02,
        openPrice: 3584.900,
        currentPrice: 3656.931,
        profit: 144.06,
      ),
    ],
  ),
  _PositionGroup(
    symbol: 'BTC',
    rows: [
      _PositionRow(
        side: TradeSide.buy,
        lots: 0.15,
        openPrice: 87420.500,
        currentPrice: 88915.250,
        profit: 224.21,
        hasTp: true,
      ),
      _PositionRow(
        side: TradeSide.buy,
        lots: 0.10,
        openPrice: 87980.250,
        currentPrice: 88915.250,
        profit: 93.50,
      ),
      _PositionRow(
        side: TradeSide.buy,
        lots: 0.05,
        openPrice: 88340.000,
        currentPrice: 88915.250,
        profit: 28.76,
        hasSl: true,
      ),
    ],
  ),
];

/// Groups a flat list of real positions by symbol.
List<_PositionGroup> _groupPositions(List<OpenPosition> positions) {
  final bySymbol = <String, List<OpenPosition>>{};
  for (final p in positions) {
    bySymbol.putIfAbsent(p.symbol, () => []).add(p);
  }
  return [
    for (final e in bySymbol.entries)
      _PositionGroup(
        symbol: e.key,
        marketClosedOpensAt: e.value.first.marketClosedOpensAt,
        rows: [
          for (final p in e.value)
            _PositionRow(
              side: p.side,
              lots: p.lots,
              openPrice: p.openPrice,
              currentPrice: p.currentPrice,
              profit: p.profit,
            ),
        ],
      ),
  ];
}

// ---------------------------------------------------------------------------
// Page
// ---------------------------------------------------------------------------

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    required this.demoBalance,
    required this.transactions,
    required this.onDeposit,
    required this.onWithdraw,
    required this.onTransfer,
    required this.onMarketsTap,
    required this.onTradeTap,
    required this.onActivityTap,
    required this.onProfileTap,
    required this.onSelectAsset,
    this.openPositions = const [],
    this.closedPositions = const [],
    this.onCloseAll,
    this.onSwitchAccount,
    this.onOpenAccount,
    this.accountName = 'GOLD BOT',
    this.accountNumber = '296721087',
    this.platform = 'MT5',
    this.accountType = 'Standard',
  });

  /// Account balance in USD.
  final double demoBalance;
  final List<TradeEntry> transactions;
  final VoidCallback onDeposit;
  final VoidCallback onWithdraw;
  final VoidCallback onTransfer;
  final VoidCallback onMarketsTap;
  final VoidCallback onTradeTap;
  final VoidCallback onActivityTap;
  final VoidCallback onProfileTap;
  final ValueChanged<MarketAsset> onSelectAsset;

  /// Data for the Open and Closed tabs.
  final List<OpenPosition> openPositions;
  final List<ClosedPosition> closedPositions;
  final VoidCallback? onCloseAll;

  /// Top-right menu actions.
  final VoidCallback? onSwitchAccount;
  final VoidCallback? onOpenAccount;

  // Optional display fields (defaults match the design).
  final String accountName;
  final String accountNumber;
  final String platform;
  final String accountType;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  _OrderTab _tab = _OrderTab.open;

  /// Real positions (grouped by symbol) when provided, otherwise demo samples.
  List<_PositionGroup> get _groups => widget.openPositions.isEmpty
      ? _sampleGroups
      : _groupPositions(widget.openPositions);

  int get _openCount => _groups.fold<int>(0, (sum, g) => sum + g.count);

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _Palette.bg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: PageWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TopBar(),
              const SizedBox(height: 14),
              _Title(
                onSwitchAccount: widget.onSwitchAccount,
                onOpenAccount: widget.onOpenAccount,
              ),
              const SizedBox(height: 22),
              _AccountCard(
                name: widget.accountName,
                number: widget.accountNumber,
                platform: widget.platform,
                accountType: widget.accountType,
                balance: widget.demoBalance,
                onSettings: widget.onProfileTap,
                onTrade: widget.onTradeTap,
                onDeposit: widget.onDeposit,
                onWithdraw: widget.onWithdraw,
                onTransfer: widget.onTransfer,
              ),
              const SizedBox(height: 28),
              _OrderTabs(
                selected: _tab,
                openCount: _openCount,
                onChanged: (t) => setState(() => _tab = t),
                onSort: widget.onActivityTap,
              ),
              const SizedBox(height: 18),
              _buildTabBody(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabBody() {
    switch (_tab) {
      case _OrderTab.open:
        return _OpenPositionsView(
          groups: _groups,
          currency: _currency,
          onCloseAll: widget.onCloseAll,
        );
      case _OrderTab.pending:
        return _FindNextTrade(
          message: 'No pending orders. Find your next trade:',
          onSelectAsset: widget.onSelectAsset,
        );
      case _OrderTab.closed:
        if (widget.closedPositions.isEmpty) {
          return const _EmptyState(message: 'No closed orders.');
        }
        return _ClosedPositionsView(
          positions: widget.closedPositions,
          currency: _currency,
        );
    }
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------

class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        IconButton(
          onPressed: () {}, // TODO: price alerts
          icon: const Icon(Icons.alarm_rounded, color: _Palette.text, size: 22),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: () {}, // TODO: notifications
              icon: const Icon(
                Icons.notifications_none_rounded,
                color: _Palette.text,
                size: 22,
              ),
            ),
            Positioned(
              right: 10,
              top: 10,
              child: Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: _Palette.alert,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

enum _AccountMenuAction { switchAccount, openAccount }

class _Title extends StatelessWidget {
  const _Title({this.onSwitchAccount, this.onOpenAccount});

  final VoidCallback? onSwitchAccount;
  final VoidCallback? onOpenAccount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Accounts',
          style: TextStyle(
            color: _Palette.text,
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
        PopupMenuButton<_AccountMenuAction>(
          color: _Palette.menu,
          elevation: 8,
          position: PopupMenuPosition.under,
          offset: const Offset(0, 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          onSelected: (action) {
            switch (action) {
              case _AccountMenuAction.switchAccount:
                onSwitchAccount?.call();
                break;
              case _AccountMenuAction.openAccount:
                onOpenAccount?.call();
                break;
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: _AccountMenuAction.switchAccount,
              child: _MenuRow(
                leading: _SwitchAccountIcon(),
                label: 'Switch account',
              ),
            ),
            PopupMenuItem(
              value: _AccountMenuAction.openAccount,
              child: _MenuRow(
                leading: Icon(
                  Icons.add_rounded,
                  color: _Palette.text,
                  size: 20,
                ),
                label: 'Open account',
              ),
            ),
          ],
          child: Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: _Palette.card,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.more_vert_rounded,
              color: _Palette.text,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.leading, required this.label});

  final Widget leading;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        leading,
        const SizedBox(width: 14),
        Text(
          label,
          style: const TextStyle(
            color: _Palette.text,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

/// Crossing-arrows "switch" icon, drawn on a 24x24 grid.
class _SwitchAccountIcon extends StatelessWidget {
  const _SwitchAccountIcon({this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _SwitchIconPainter(_Palette.text),
    );
  }
}

class _SwitchIconPainter extends CustomPainter {
  const _SwitchIconPainter(this.color);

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

    final path = Path()
      // Long line from bottom-left rising to the top-right arrow.
      ..moveTo(2, 18)
      ..lineTo(3.4, 18)
      ..cubicTo(4.7, 18, 5.9, 17.4, 6.7, 16.3)
      ..lineTo(12.8, 7.7)
      ..cubicTo(13.5, 6.6, 14.8, 6, 16.1, 6)
      ..lineTo(22, 6)
      // Top-right arrowhead.
      ..moveTo(18, 2)
      ..lineTo(22, 6)
      ..lineTo(18, 10)
      // Short stub, top left.
      ..moveTo(2, 6)
      ..lineTo(3.9, 6)
      ..cubicTo(5.4, 6, 6.8, 6.9, 7.5, 8.2)
      // Line from bottom-right back toward the crossing.
      ..moveTo(22, 18)
      ..lineTo(16.1, 18)
      ..cubicTo(14.8, 18, 13.5, 17.3, 12.8, 16.2)
      ..lineTo(12.3, 15.4)
      // Bottom-right arrowhead.
      ..moveTo(18, 14)
      ..lineTo(22, 18)
      ..lineTo(18, 22);
    canvas.drawPath(path, stroke);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_SwitchIconPainter old) => old.color != color;
}

// ---------------------------------------------------------------------------
// Account card
// ---------------------------------------------------------------------------

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.name,
    required this.number,
    required this.platform,
    required this.accountType,
    required this.balance,
    required this.onSettings,
    required this.onTrade,
    required this.onDeposit,
    required this.onWithdraw,
    required this.onTransfer,
  });

  final String name;
  final String number;
  final String platform;
  final String accountType;
  final double balance;
  final VoidCallback onSettings;
  final VoidCallback onTrade;
  final VoidCallback onDeposit;
  final VoidCallback onWithdraw;
  final VoidCallback onTransfer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: _Palette.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: name,
                        style: const TextStyle(
                          color: _Palette.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(
                        text: '  # $number',
                        style: const TextStyle(color: _Palette.muted),
                      ),
                    ],
                  ),
                  style: const TextStyle(fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              InkResponse(
                onTap: onSettings,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: _Palette.chip,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.settings_outlined,
                    color: _Palette.text,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const _Chip(label: 'Real'),
              const SizedBox(width: 8),
              _Chip(label: platform),
              const SizedBox(width: 8),
              _Chip(label: accountType),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            '${_formatAmount(balance)} $_currency',
            style: const TextStyle(
              color: _Palette.text,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _AccountAction(
                kind: _GlyphKind.trade,
                label: 'Trade',
                highlighted: true,
                onTap: onTrade,
              ),
              _AccountAction(
                kind: _GlyphKind.deposit,
                label: 'Deposit',
                onTap: onDeposit,
              ),
              _AccountAction(
                kind: _GlyphKind.withdraw,
                label: 'Withdraw',
                onTap: onWithdraw,
              ),
              _AccountAction(
                kind: _GlyphKind.transfer,
                label: 'Transfer',
                onTap: onTransfer,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _Palette.chip,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: const TextStyle(color: _Palette.text, fontSize: 11),
      ),
    );
  }
}

class _AccountAction extends StatelessWidget {
  const _AccountAction({
    required this.kind,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final _GlyphKind kind;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 56,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: highlighted ? _Palette.yellow : _Palette.chip,
                shape: BoxShape.circle,
              ),
              child: _ActionGlyph(
                kind: kind,
                size: 26,
                color: highlighted ? Colors.black : _Palette.text,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: _Palette.text,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Custom action glyphs (Trade / Deposit / Withdraw / Transfer)
// ---------------------------------------------------------------------------

enum _GlyphKind { trade, deposit, withdraw, transfer }

class _ActionGlyph extends StatelessWidget {
  const _ActionGlyph({required this.kind, required this.color, this.size = 24});

  final _GlyphKind kind;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GlyphPainter(kind, color),
    );
  }
}

/// Draws the glyphs on a 24x24 grid, scaled to the widget size.
class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.kind, this.color);

  final _GlyphKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (kind) {
      case _GlyphKind.trade:
        // Left candle.
        canvas.drawLine(const Offset(7, 3.5), const Offset(7, 8), stroke);
        canvas.drawLine(const Offset(7, 16), const Offset(7, 20.5), stroke);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTRB(4.8, 8, 9.2, 16),
            const Radius.circular(1.2),
          ),
          stroke,
        );
        // Right candle.
        canvas.drawLine(const Offset(17, 2.5), const Offset(17, 6), stroke);
        canvas.drawLine(const Offset(17, 15), const Offset(17, 18.5), stroke);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTRB(14.8, 6, 19.2, 15),
            const Radius.circular(1.2),
          ),
          stroke,
        );
        break;

      case _GlyphKind.deposit:
        canvas.drawCircle(const Offset(12, 12), 9.5, stroke);
        final path = Path()
          ..moveTo(12, 7.5)
          ..lineTo(12, 16)
          ..moveTo(8.4, 12.6)
          ..lineTo(12, 16.2)
          ..lineTo(15.6, 12.6);
        canvas.drawPath(path, stroke);
        break;

      case _GlyphKind.withdraw:
        canvas.drawCircle(const Offset(12, 12), 9.5, stroke);
        final path = Path()
          ..moveTo(8.6, 15.4)
          ..lineTo(15.2, 8.8)
          ..moveTo(9.4, 8.8)
          ..lineTo(15.2, 8.8)
          ..lineTo(15.2, 14.6);
        canvas.drawPath(path, stroke);
        break;

      case _GlyphKind.transfer:
        final path = Path()
          // Top arrow, pointing left.
          ..moveTo(20, 8)
          ..lineTo(4, 8)
          ..moveTo(8.2, 4)
          ..lineTo(4, 8)
          ..lineTo(8.2, 12)
          // Bottom arrow, pointing right.
          ..moveTo(4, 16)
          ..lineTo(20, 16)
          ..moveTo(15.8, 12)
          ..lineTo(20, 16)
          ..lineTo(15.8, 20);
        canvas.drawPath(path, stroke);
        break;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.kind != kind || old.color != color;
}

// ---------------------------------------------------------------------------
// Open / Pending / Closed tab bar
// ---------------------------------------------------------------------------

class _OrderTabs extends StatelessWidget {
  const _OrderTabs({
    required this.selected,
    required this.openCount,
    required this.onChanged,
    required this.onSort,
  });

  final _OrderTab selected;
  final int openCount;
  final ValueChanged<_OrderTab> onChanged;
  final VoidCallback onSort;

  @override
  Widget build(BuildContext context) {
    const labels = {
      _OrderTab.open: 'Open',
      _OrderTab.pending: 'Pending',
      _OrderTab.closed: 'Closed',
    };

    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _Palette.border)),
      ),
      child: Row(
        children: [
          for (final tab in _OrderTab.values)
            GestureDetector(
              onTap: () => onChanged(tab),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: tab == selected
                          ? _Palette.text
                          : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      labels[tab]!,
                      style: TextStyle(
                        color: tab == selected ? _Palette.text : _Palette.muted,
                        fontSize: 14,
                        fontWeight: tab == selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    if (tab == _OrderTab.open && openCount > 0) ...[
                      const SizedBox(width: 8),
                      _CountBadge(count: openCount, active: tab == selected),
                    ],
                  ],
                ),
              ),
            ),
          const Spacer(),
          IconButton(
            onPressed: onSort,
            icon: const _SortArrowsIcon(color: _Palette.muted, size: 22),
          ),
        ],
      ),
    );
  }
}

/// Up and down arrows side by side: equal length, same height, no overlap.
class _SortArrowsIcon extends StatelessWidget {
  const _SortArrowsIcon({required this.color, this.size = 22});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _SortArrowsPainter(color),
    );
  }
}

class _SortArrowsPainter extends CustomPainter {
  const _SortArrowsPainter(this.color);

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

    final path = Path()
      // Left arrow, pointing up.
      ..moveTo(7, 20)
      ..lineTo(7, 4)
      ..moveTo(3, 8)
      ..lineTo(7, 4)
      ..lineTo(11, 8)
      // Right arrow, pointing down (same length, same vertical span).
      ..moveTo(17, 4)
      ..lineTo(17, 20)
      ..moveTo(13, 16)
      ..lineTo(17, 20)
      ..lineTo(21, 16);
    canvas.drawPath(path, stroke);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_SortArrowsPainter old) => old.color != color;
}

/// Right-aligned P/L amount that scales down instead of overflowing.
class _PnlText extends StatelessWidget {
  const _PnlText({
    required this.value,
    required this.currency,
    this.fontSize = 14,
    this.weight = FontWeight.w600,
  });

  final double value;
  final String currency;
  final double fontSize;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerRight,
        child: Text(
          '${_signed(value)} $currency',
          maxLines: 1,
          style: TextStyle(
            color: _pnlColor(value),
            fontSize: fontSize,
            fontWeight: weight,
          ),
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count, required this.active});

  final int count;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? _Palette.badge : _Palette.chip,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Text(
        '$count',
        style: TextStyle(
          color: active ? Colors.white : _Palette.text,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Small label chip used for TP / SL and close reasons.
class _TagChip extends StatelessWidget {
  const _TagChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: _Palette.chip,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: const TextStyle(
          color: _Palette.text,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Text(
        message,
        style: const TextStyle(color: _Palette.muted, fontSize: 14),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// OPEN tab: Total P/L, expandable symbol groups, Close all positions
// ---------------------------------------------------------------------------

class _OpenPositionsView extends StatelessWidget {
  const _OpenPositionsView({
    required this.groups,
    required this.currency,
    required this.onCloseAll,
  });

  final List<_PositionGroup> groups;
  final String currency;
  final VoidCallback? onCloseAll;

  @override
  Widget build(BuildContext context) {
    final total = groups.fold<double>(0, (s, g) => s + g.total);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total P/L:',
                style: TextStyle(
                  color: _Palette.muted,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: _PnlText(value: total, currency: currency),
              ),
            ],
          ),
        ),
        for (final g in groups) ...[
          _PositionGroupCard(
            key: ValueKey(g.symbol),
            group: g,
            currency: currency,
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 4),
        _CloseAllButton(onTap: onCloseAll),
      ],
    );
  }
}

/// A symbol card. Tap the header to expand and see its individual orders.
class _PositionGroupCard extends StatefulWidget {
  const _PositionGroupCard({
    super.key,
    required this.group,
    required this.currency,
  });

  final _PositionGroup group;
  final String currency;

  @override
  State<_PositionGroupCard> createState() => _PositionGroupCardState();
}

class _PositionGroupCardState extends State<_PositionGroupCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final g = widget.group;

    return Container(
      decoration: BoxDecoration(
        color: _Palette.card,
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 16, 16, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 44,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: _AssetIcon(symbol: g.symbol, size: 26),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              g.symbol,
                              maxLines: 1,
                              style: const TextStyle(
                                color: _Palette.text,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _CountBadge(count: g.count, active: false),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _PnlText(
                                value: g.total,
                                currency: widget.currency,
                              ),
                            ),
                          ],
                        ),
                        if (g.marketClosedOpensAt != null) ...[
                          const SizedBox(height: 5),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: _expanded
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final row in g.rows) ...[
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: _Palette.divider,
                        ),
                        _PositionRowTile(
                          symbol: g.symbol,
                          row: row,
                          currency: widget.currency,
                        ),
                      ],
                    ],
                  )
                : const SizedBox(width: double.infinity, height: 0),
          ),
        ],
      ),
    );
  }
}

class _PositionRowTile extends StatelessWidget {
  const _PositionRowTile({
    required this.symbol,
    required this.row,
    required this.currency,
  });

  final String symbol;
  final _PositionRow row;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final sideColor = row.side == TradeSide.buy ? _Palette.buy : _Palette.sell;

    // Left padding lines the text up under the group symbol
    // (14 padding + 44 icon column + 12 gap).
    return Padding(
      padding: const EdgeInsets.fromLTRB(70, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                symbol,
                maxLines: 1,
                style: const TextStyle(
                  color: _Palette.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (row.hasTp) ...[
                const SizedBox(width: 8),
                const _TagChip(label: 'TP'),
              ],
              if (row.hasSl) ...[
                const SizedBox(width: 6),
                const _TagChip(label: 'SL'),
              ],
              const SizedBox(width: 8),
              Expanded(
                child: _PnlText(value: row.profit, currency: currency),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text:
                            '${row.side.label} ${row.lots.toStringAsFixed(2)} lot',
                        style: TextStyle(
                          color: sideColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(
                        text: ' at ${_formatAmount(row.openPrice, 3)}',
                        style: const TextStyle(
                          color: _Palette.muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  style: const TextStyle(fontSize: 12.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _formatAmount(row.currentPrice, 3),
                maxLines: 1,
                style: const TextStyle(
                  color: _Palette.muted,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CloseAllButton extends StatelessWidget {
  const _CloseAllButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: _Palette.tile,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cancel_outlined, color: _Palette.text, size: 18),
            SizedBox(width: 12),
            Text(
              'Close all positions',
              style: TextStyle(
                color: _Palette.text,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// PENDING tab: "Find your next trade"
// ---------------------------------------------------------------------------

class _FindNextTrade extends StatelessWidget {
  const _FindNextTrade({required this.message, required this.onSelectAsset});

  final String message;
  final ValueChanged<MarketAsset> onSelectAsset;

  @override
  Widget build(BuildContext context) {
    final assets = marketAssets.take(6).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          message,
          style: const TextStyle(
            color: _Palette.text,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 130,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: assets.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final asset = assets[i];
              return _MarketTile(
                asset: asset,
                onTap: () => onSelectAsset(asset),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MarketTile extends StatelessWidget {
  const _MarketTile({required this.asset, required this.onTap});

  final MarketAsset asset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // NOTE: adjust these three accessors if MarketAsset names them differently.
    final String symbol = asset.symbol;
    final double price = asset.price;
    final double change = asset.change; // percent, e.g. 2.77

    final isUp = change >= 0;
    final color = isUp ? _Palette.up : _Palette.down;
    final bg = isUp ? _Palette.upBg : _Palette.downBg;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 136,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: _Palette.tile,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _Palette.border, width: 1.2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              symbol,
              style: const TextStyle(
                color: _Palette.text,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            _AssetIcon(symbol: symbol, size: 24),
            Text(
              _formatAmount(price, price >= 1000 ? 2 : (price >= 100 ? 3 : 2)),
              style: const TextStyle(
                color: _Palette.text,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isUp
                        ? Icons.arrow_upward_rounded
                        : Icons.arrow_downward_rounded,
                    color: color,
                    size: 14,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${change.abs().toStringAsFixed(2)}%',
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// CLOSED tab: grouped by day with daily total, rows in one card
// ---------------------------------------------------------------------------

class _ClosedPositionsView extends StatelessWidget {
  const _ClosedPositionsView({required this.positions, required this.currency});

  final List<ClosedPosition> positions;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final sorted = [...positions]
      ..sort((a, b) => b.closedAt.compareTo(a.closedAt));

    final groups = <DateTime, List<ClosedPosition>>{};
    for (final p in sorted) {
      final day = DateTime(p.closedAt.year, p.closedAt.month, p.closedAt.day);
      groups.putIfAbsent(day, () => []).add(p);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in groups.entries) ...[
          _DayHeader(
            label: _dayLabel(entry.key),
            total: entry.value.fold<double>(0, (s, p) => s + p.profit),
            currency: currency,
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: _Palette.card,
              borderRadius: BorderRadius.circular(20),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < entry.value.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: _Palette.divider,
                    ),
                  _ClosedRow(position: entry.value[i], currency: currency),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ],
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.label,
    required this.total,
    required this.currency,
  });

  final String label;
  final double total;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Text(
            label,
            maxLines: 1,
            style: const TextStyle(
              color: _Palette.muted,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _PnlText(
              value: total,
              currency: currency,
              weight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ClosedRow extends StatelessWidget {
  const _ClosedRow({required this.position, required this.currency});

  final ClosedPosition position;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final p = position;
    final sideColor = p.side == TradeSide.buy ? _Palette.buy : _Palette.sell;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 44,
            child: Align(
              alignment: Alignment.topLeft,
              child: _AssetIcon(symbol: p.symbol, size: 26),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      p.symbol,
                      maxLines: 1,
                      style: const TextStyle(
                        color: _Palette.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (p.closeReason.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      _TagChip(label: p.closeReason),
                    ],
                    const SizedBox(width: 8),
                    Expanded(
                      child: _PnlText(value: p.profit, currency: currency),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text:
                                  '${p.side.label} ${p.lots.toStringAsFixed(2)} lot',
                              style: TextStyle(
                                color: sideColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextSpan(
                              text: ' at ${_formatAmount(p.openPrice, 3)}',
                              style: const TextStyle(
                                color: _Palette.muted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        style: const TextStyle(fontSize: 12.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatAmount(p.closePrice, 3),
                      maxLines: 1,
                      style: const TextStyle(
                        color: _Palette.muted,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Asset icons
// ---------------------------------------------------------------------------

/// Built-in icons. Swap for real asset images if you have them.
class _AssetIcon extends StatelessWidget {
  const _AssetIcon({required this.symbol, this.size = 26});

  final String symbol;
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = symbol.toUpperCase();

    // Gold: tan circle with gold bars, US flag badge at the top right.
    if (s == 'XAU/USD') {
      return SizedBox(
        width: size * 1.6,
        height: size * 1.45,
        child: Stack(
          children: [
            Positioned(right: 0, top: 0, child: _FlagCircle(size: size * 0.95)),
            Positioned(
              left: 0,
              bottom: 0,
              child: Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8D2A4),
                  shape: BoxShape.circle,
                ),
                child: CustomPaint(
                  size: Size.square(size * 0.66),
                  painter: _GoldBarsPainter(),
                ),
              ),
            ),
          ],
        ),
      );
    }

    Color bg = _Palette.chip;
    Color fg = _Palette.text;
    String glyph = s.isEmpty ? '?' : s[0];

    if (s.startsWith('BTC')) {
      bg = const Color(0xFFF7931A);
      fg = Colors.white;
      glyph = '\u20BF';
    } else if (s.startsWith('ETH')) {
      bg = const Color(0xFFECEFF1);
      fg = const Color(0xFF3C3C3D);
      glyph = '\u039E';
    }

    return Container(
      width: size * 1.4,
      height: size * 1.4,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Text(
        glyph,
        style: TextStyle(
          color: fg,
          fontSize: size * 0.8,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Three stacked gold bars, drawn on a 24x24 grid.
class _GoldBarsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);

    final fill = Paint()..color = const Color(0xFFE0A526);
    final top = Paint()..color = const Color(0xFFF6D36B);
    final edge = Paint()
      ..color = const Color(0xFF9A6A12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..strokeJoin = StrokeJoin.round;

    void bar(double x, double y, double w, double h) {
      final body = Path()
        ..moveTo(x + 1.6, y)
        ..lineTo(x + w - 1.6, y)
        ..lineTo(x + w, y + h)
        ..lineTo(x, y + h)
        ..close();
      canvas.drawPath(body, fill);
      // Lighter top face.
      final face = Path()
        ..moveTo(x + 1.6, y)
        ..lineTo(x + w - 1.6, y)
        ..lineTo(x + w - 1.0, y + h * 0.35)
        ..lineTo(x + 1.0, y + h * 0.35)
        ..close();
      canvas.drawPath(face, top);
      canvas.drawPath(body, edge);
    }

    // Bottom row.
    bar(1.5, 13.5, 10, 6);
    bar(12.5, 13.5, 10, 6);
    // Top bar.
    bar(7, 6.5, 10, 6);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FlagCircle extends StatelessWidget {
  const _FlagCircle({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          children: [
            Column(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: ColoredBox(
                      color: i.isEven ? const Color(0xFFD8333E) : Colors.white,
                      child: const SizedBox.expand(),
                    ),
                  ),
              ],
            ),
            Positioned(
              left: 0,
              top: 0,
              width: size * 0.5,
              height: size * 0.5,
              child: const ColoredBox(color: Color(0xFF2B3E8C)),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Optional bottom navigation (put it in your app shell's Scaffold)
// ---------------------------------------------------------------------------

class DashboardBottomBar extends StatelessWidget {
  const DashboardBottomBar({
    super.key,
    this.currentIndex = 0,
    required this.onTradeTap,
    required this.onMarketsTap,
    required this.onActivityTap,
    required this.onProfileTap,
    this.onAccountsTap,
  });

  final int currentIndex;
  final VoidCallback? onAccountsTap;
  final VoidCallback onTradeTap; // Trade
  final VoidCallback onMarketsTap; // Insights
  final VoidCallback onActivityTap; // Performance
  final VoidCallback onProfileTap; // Profile

  @override
  Widget build(BuildContext context) {
    final items = <(Widget Function(Color), String, VoidCallback)>[
      (
        (c) => Icon(Icons.dashboard_rounded, size: 24, color: c),
        'Accounts',
        onAccountsTap ?? () {},
      ),
      (
        (c) => _ActionGlyph(kind: _GlyphKind.trade, size: 24, color: c),
        'Trade',
        onTradeTap,
      ),
      (
        (c) => Icon(Icons.language_rounded, size: 24, color: c),
        'Insights',
        onMarketsTap,
      ),
      (
        (c) => Icon(Icons.bar_chart_rounded, size: 24, color: c),
        'Performance',
        onActivityTap,
      ),
      (
        (c) => Icon(Icons.account_circle_outlined, size: 24, color: c),
        'Profile',
        onProfileTap,
      ),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: _Palette.bg,
        border: Border(top: BorderSide(color: _Palette.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: GestureDetector(
                    onTap: items[i].$3,
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            items[i].$1(
                              i == currentIndex
                                  ? _Palette.text
                                  : _Palette.muted,
                            ),
                            if (i == items.length - 1)
                              Positioned(
                                right: -2,
                                top: -2,
                                child: Container(
                                  width: 9,
                                  height: 9,
                                  decoration: const BoxDecoration(
                                    color: _Palette.alert,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items[i].$2,
                          style: TextStyle(
                            fontSize: 10,
                            color: i == currentIndex
                                ? _Palette.text
                                : _Palette.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

String _formatAmount(double value, [int decimals = 2]) {
  final fixed = value.toStringAsFixed(decimals);
  final parts = fixed.split('.');
  final intPart = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return decimals == 0 ? intPart : '$intPart.${parts[1]}';
}

String _signed(double value) {
  final sign = value >= 0 ? '+' : '-';
  return '$sign${_formatAmount(value.abs())}';
}

Color _pnlColor(double value) => value >= 0 ? _Palette.profit : _Palette.loss;

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _dayLabel(DateTime day) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  return '${day.day} ${_months[day.month - 1]} ${day.year}';
}
