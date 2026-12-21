import 'package:material_ui/material_ui.dart';

import 'package:exnes/models/market_asset.dart';

class AssetPicker extends StatelessWidget {
  const AssetPicker({
    super.key,
    required this.selectedAsset,
    required this.onChanged,
  });

  final MarketAsset selectedAsset;
  final ValueChanged<MarketAsset> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: marketAssets.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final asset = marketAssets[index];
          final selected = asset.symbol == selectedAsset.symbol;
          return ChoiceChip(
            label: Text(asset.symbol),
            avatar: Icon(asset.icon, size: 15, color: asset.tint),
            selected: selected,
            onSelected: (_) => onChanged(asset),
            selectedColor: Theme.of(context).colorScheme.primary
                .withValues(alpha: 0.18),
            side: BorderSide.none,
            labelStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          );
        },
      ),
    );
  }
}
