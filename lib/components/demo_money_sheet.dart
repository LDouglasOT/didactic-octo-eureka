import 'package:material_ui/material_ui.dart';

import 'package:exnes/models/demo_money_action.dart';
import 'package:exnes/utils/app_colors.dart';
import 'package:exnes/utils/formatters.dart';
import 'package:exnes/utils/theme_helpers.dart';

class DemoMoneySheet extends StatefulWidget {
  const DemoMoneySheet({
    super.key,
    required this.action,
    required this.currency,
  });

  final DemoMoneyAction action;
  final String currency;

  @override
  State<DemoMoneySheet> createState() => _DemoMoneySheetState();
}

class _DemoMoneySheetState extends State<DemoMoneySheet> {
  final TextEditingController _amountController = TextEditingController(
    text: '100',
  );
  String _destination = 'Savings wallet';

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final title = switch (widget.action) {
      DemoMoneyAction.deposit => 'Demo deposit',
      DemoMoneyAction.withdraw => 'Demo withdrawal',
      DemoMoneyAction.transfer => 'Demo transfer',
    };
    final actionName = switch (widget.action) {
      DemoMoneyAction.deposit => 'deposit',
      DemoMoneyAction.withdraw => 'withdrawal',
      DemoMoneyAction.transfer => 'transfer',
    };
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
                title,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Practice only. No real money is moved.',
                style: TextStyle(color: mutedText(context), fontSize: 12),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Amount (${widget.currency})',
                  prefixText: widget.currency == 'USD' ? '\$ ' : 'UGX ',
                ),
              ),
              if (widget.action == DemoMoneyAction.transfer) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _destination,
                  decoration: const InputDecoration(labelText: 'Transfer to'),
                  items: const [
                    DropdownMenuItem(
                      value: 'Savings wallet',
                      child: Text('Savings wallet'),
                    ),
                    DropdownMenuItem(
                      value: 'Practice wallet',
                      child: Text('Practice wallet'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _destination = value);
                  },
                ),
              ],
              if (widget.currency == 'UGX') ...[
                const SizedBox(height: 8),
                Text(
                  'Indicative demo conversion: 1 USD = UGX ${demoUgxPerUsd.toStringAsFixed(0)}',
                  style: TextStyle(color: mutedText(context), fontSize: 10),
                ),
              ],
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
                  Navigator.of(context).pop(
                    DemoMoneyActionResult(
                      amountUsd: amountUsd,
                      destination: widget.action == DemoMoneyAction.transfer
                          ? _destination
                          : 'Demo wallet',
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: Text(
                  'Confirm demo $actionName',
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
