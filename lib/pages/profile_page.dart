import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'nickname_page.dart';

const _bg = Color(0xFF05080B);
const _card = Color(0xFF141B22);
const _chip = Color(0xFF222B33);
const _line = Color(0xFF2A343D);
const _muted = Color(0xFF8A96A0);

/// Funds / Settings page opened from the account card's settings icon.
class AccountDetailsPage extends StatelessWidget {
  const AccountDetailsPage({
    super.key,
    required this.name,
    required this.number,
    required this.platform,
    required this.accountType,
    required this.balance,
    required this.onDeposit,
    required this.onWithdraw,
    required this.onTransfer,
    required this.onHistory,
    this.floatingPnl = 0,
    this.margin = 0,
    this.leverage = '1:2000',
    this.minSpread = '0.2',
    this.server = 'Demo-MT5',
    this.onNickname,
    this.onLeverage,
    this.onChangePassword,
    this.onTradingLog,
    this.onStatements,
  });

  /// [name] is the default shown until a nickname has been saved.
  final String name, number, platform, accountType;
  final String leverage, minSpread, server;
  final double balance, floatingPnl, margin;
  final VoidCallback onDeposit, onWithdraw, onTransfer, onHistory;

  /// Kept so existing callers compile; the nickname row now opens the editor.
  final VoidCallback? onNickname;
  final VoidCallback? onLeverage,
      onChangePassword,
      onTradingLog,
      onStatements;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: NicknameStore.watch(number, name),
      builder: (context, nickname, _) => DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: _bg,
          appBar: AppBar(
            backgroundColor: _bg,
            surfaceTintColor: Colors.transparent,
            foregroundColor: Colors.white,
            leading: const CloseButton(),
            titleSpacing: 0,
            title: Text(
              nickname,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            bottom: const TabBar(
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              dividerColor: _line,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white,
              labelStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              tabs: [Tab(text: 'Funds'), Tab(text: 'Settings')],
            ),
          ),
          body: SafeArea(
            child: TabBarView(
              children: [_funds(), _settings(context, nickname)],
            ),
          ),
        ),
      ),
    );
  }

  Widget _funds() {
    final equity = balance + floatingPnl;
    final level = margin > 0
        ? '${(equity / margin * 100).toStringAsFixed(2)}%'
        : '—';

    return ListView(
      padding: const EdgeInsets.fromLTRB(15, 20, 15, 24),
      children: [
        _Section([
          _Row('Balance', value: _usd(balance)),
          _Row('Equity', value: _usd(equity)),
          _Row('Floating P/L', value: _usd(floatingPnl)),
          _Row('Margin', value: _usd(margin)),
          _Row('Free margin', value: _usd(equity - margin)),
          _Row('Margin level', value: level),
          _Row('Leverage', value: leverage),
        ]),
        const SizedBox(height: 12),
        _Section([
          _Row('Manage statements', chevron: true, onTap: onStatements),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _Action(Icons.arrow_circle_down_outlined, 'Deposit', onDeposit),
              _Action(Icons.arrow_circle_right_outlined, 'Withdraw', onWithdraw),
              _Action(Icons.sync_alt_rounded, 'Transfer', onTransfer),
              _Action(Icons.history_rounded, 'History', onHistory),
            ],
          ),
        ),
      ],
    );
  }

  Widget _settings(BuildContext context, String nickname) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(15, 20, 15, 24),
      children: [
        _Section([
          _Row(
            'Type',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [_tag(platform), const SizedBox(width: 6), _tag(accountType)],
            ),
          ),
          _Row('Number', value: '#$number'),
          _Row(
            'Nickname',
            value: nickname,
            chevron: true,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => NicknamePage(number: number, current: nickname),
              ),
            ),
          ),
        ]),
        _heading('$accountType account'),
        _Section([
          const _Row('No commission'),
          _Row('Minimum spread', value: minSpread),
          _Row('Max leverage', value: leverage, chevron: true, onTap: onLeverage),
        ]),
        _heading('Trading platform - Meta Trader ${platform.replaceAll('MT', '')}'),
        _Section([
          _Row('Login', value: number, trailing: _copy(context, 'Login', number)),
          _Row('Server', value: server, trailing: _copy(context, 'Server', server)),
          _Row('Change trading password', chevron: true, onTap: onChangePassword),
          _Row('Trading log', chevron: true, onTap: onTradingLog),
        ]),
      ],
    );
  }

  static Widget _heading(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 28, 12, 10),
        child: Text(
          text.toUpperCase(),
          style: const TextStyle(color: _muted, fontSize: 12, letterSpacing: 0.6),
        ),
      );

  static Widget _tag(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: _chip,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11)),
      );

  static Widget _copy(BuildContext context, String label, String text) {
    return InkResponse(
      onTap: () async {
        await Clipboard.setData(ClipboardData(text: text));
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$label copied')));
      },
      child: const Icon(Icons.copy_rounded, color: Colors.white, size: 22),
    );
  }

  static String _usd(double v) {
    final parts = v.abs().toStringAsFixed(2).split('.');
    final whole = parts[0]
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    final sign = v < 0 && v.abs() >= 0.005 ? '-' : '';
    return '$sign$whole.${parts[1]} USD';
  }
}

class _Section extends StatelessWidget {
  const _Section(this.rows);
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _card,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: Column(children: rows),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(
    this.label, {
    this.value,
    this.trailing,
    this.chevron = false,
    this.onTap,
  });

  final String label;
  final String? value;
  final Widget? trailing;
  final bool chevron;
  final VoidCallback? onTap;

  static const _style = TextStyle(
    color: Colors.white,
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SizedBox(
          height: 42,
          child: Row(
            children: [
              Text(label, style: _style),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value ?? '',
                  textAlign: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                  style: _style,
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 12), trailing!],
              if (chevron) ...[
                const SizedBox(width: 10),
                const Icon(Icons.chevron_right_rounded, color: Colors.white),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action(this.icon, this.label, this.onTap);

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // Close this page first so the dashboard's handler is visible.
      onTap: () {
        Navigator.of(context).maybePop();
        onTap();
      },
      child: Column(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: _chip,
            child: Transform.rotate(
              // Withdraw is the right arrow turned to point up and right.
              angle: icon == Icons.arrow_circle_right_outlined ? -0.785398 : 0,
              child: Icon(icon, color: Colors.white, size: 22),
            ),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 11)),
        ],
      ),
    );
  }
}

/// Keeps the old name and parameters, so existing navigation still compiles.
class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    return AccountDetailsPage(
      name: 'Gold Auto',
      number: '223881614',
      platform: 'MT5',
      accountType: 'Standard',
      balance: 0,
      onDeposit: () {},
      onWithdraw: () {},
      onTransfer: () {},
      onHistory: () {},
    );
  }
}