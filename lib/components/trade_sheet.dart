import 'package:material_ui/material_ui.dart';

import 'package:exnes/models/market_asset.dart';
import 'package:exnes/utils/app_colors.dart';
import 'package:exnes/utils/formatters.dart';
import 'package:exnes/utils/theme_helpers.dart';

class TradeSheet extends StatefulWidget {
  const TradeSheet({
    super.key,
    required this.asset,
    required this.isBuy,
    required this.currency,
  });

  final MarketAsset asset;
  final bool isBuy;
  final String currency;

  @override
  State<TradeSheet> createState() => _TradeSheetState();
}

class _TradeSheetState extends State<TradeSheet> {
  final TextEditingController _amountController = TextEditingController(
    text: '250',
  );

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isBuy = widget.isBuy;
    const actionColor = appAccent;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: appDivider,
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                '${isBuy ? 'Buy' : 'Sell'} ${widget.asset.name}',
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'This order only changes your simulated demo balance.',
                style: TextStyle(color: mutedText(context), fontSize: 12),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Order size',
                  prefixText: widget.currency == 'USD' ? '\$ ' : 'UGX ',
                ),
              ),
              const SizedBox(height: 17),
              FilledButton(
                onPressed: () {
                  final enteredAmount = double.tryParse(
                    _amountController.text.trim(),
                  );
                  if (enteredAmount == null ||
                      !enteredAmount.isFinite ||
                      enteredAmount <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Enter a valid amount greater than zero.',
                        ),
                      ),
                    );
                    return;
                  }
                  final amountUsd = widget.currency == 'USD'
                      ? enteredAmount
                      : enteredAmount / demoUgxPerUsd;
                  Navigator.of(context).pop(amountUsd);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: actionColor,
                  foregroundColor: appBackground,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: Text(
                  'Confirm simulated ${isBuy ? 'buy' : 'sell'}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
