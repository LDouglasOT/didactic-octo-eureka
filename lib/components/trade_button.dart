import 'package:material_ui/material_ui.dart';

import 'package:exnes/utils/app_colors.dart';

class TradeButton extends StatelessWidget {
  const TradeButton({
    super.key,
    required this.label,
    required this.icon,
    required this.isBuy,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isBuy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return FilledButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 17),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: isBuy
            ? appAccent
            : isDark
            ? navigationSurface
            : Colors.white,
        foregroundColor: isBuy
            ? appBackground
            : Theme.of(context).colorScheme.onSurface,
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(
            color: isBuy
                ? appAccent
                : isDark
                ? appDivider
                : const Color(0xFFE1E1E1),
          ),
        ),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
      ),
    );
  }
}
