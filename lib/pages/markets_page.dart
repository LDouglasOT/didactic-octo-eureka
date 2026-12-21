import 'package:material_ui/material_ui.dart';

import 'package:exnes/components/market_insights.dart';
import 'package:exnes/components/market_row.dart';
import 'package:exnes/components/page_layout.dart';
import 'package:exnes/components/surface_card.dart';
import 'package:exnes/models/market_asset.dart';

class MarketsPage extends StatefulWidget {
  const MarketsPage({super.key, required this.onSelectAsset});

  final ValueChanged<MarketAsset> onSelectAsset;

  @override
  State<MarketsPage> createState() => _MarketsPageState();
}

class _MarketsPageState extends State<MarketsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _filter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.toLowerCase();
    final filteredAssets = marketAssets.where((asset) {
      final matchesQuery =
          asset.name.toLowerCase().contains(query) ||
          asset.symbol.toLowerCase().contains(query);
      final matchesFilter = _filter == 'All' || asset.category == _filter;
      return matchesQuery && matchesFilter;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: PageWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeader(
              title: 'Markets',
              subtitle: 'Forex · metals · crypto · indices',
            ),
            const SizedBox(height: 22),
            const MarketInsightCard(),
            const SizedBox(height: 12),
            const EconomicCalendarCard(),
            const SizedBox(height: 20),
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Search assets',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: ['All', 'Forex', 'Metals', 'Crypto', 'Indices'].map((
                filter,
              ) {
                final selected = filter == _filter;
                return ChoiceChip(
                  label: Text(filter),
                  selected: selected,
                  onSelected: (_) => setState(() => _filter = filter),
                  selectedColor: Theme.of(context).colorScheme.primary
                      .withValues(alpha: 0.2),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),
                  side: BorderSide.none,
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            const SectionHeading(title: 'Sample quotes · Demo feed'),
            const SizedBox(height: 10),
            if (filteredAssets.isEmpty)
              const SurfaceCard(
                child: Center(child: Text('No matching assets')),
              )
            else
              SurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: filteredAssets
                      .map(
                        (asset) => MarketRow(
                          asset: asset,
                          onTap: () => widget.onSelectAsset(asset),
                          showChevron: true,
                        ),
                      )
                      .toList(),
                ),
              ),
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }
}
