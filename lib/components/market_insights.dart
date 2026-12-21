import 'package:material_ui/material_ui.dart';

import 'package:exnes/components/surface_card.dart';
import 'package:exnes/utils/app_colors.dart';
import 'package:exnes/utils/theme_helpers.dart';

class MarketInsightCard extends StatelessWidget {
  const MarketInsightCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: appDivider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: appAccent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              color: appAccent,
              size: 19,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MARKET INSIGHT · SIMULATED',
                  style: TextStyle(
                    color: appAccent,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Currency pairs in focus',
                  style: TextStyle(
                    color: primaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Use this practice brief to explore how price moves can affect a demo portfolio.',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.auto_graph_rounded, color: colors.primary, size: 20),
        ],
      ),
    );
  }
}

class EconomicCalendarCard extends StatelessWidget {
  const EconomicCalendarCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.event_note_rounded, color: colors.primary, size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Economic calendar',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                'SAMPLE',
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _CalendarEvent(
            time: '14:30',
            currency: 'USD',
            title: 'Inflation data',
            impact: 'High',
          ),
          const SizedBox(height: 11),
          const _CalendarEvent(
            time: '16:00',
            currency: 'EUR',
            title: 'Central bank remarks',
            impact: 'Medium',
          ),
        ],
      ),
    );
  }
}

class _CalendarEvent extends StatelessWidget {
  const _CalendarEvent({
    required this.time,
    required this.currency,
    required this.title,
    required this.impact,
  });

  final String time;
  final String currency;
  final String title;
  final String impact;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final impactColor = impact == 'High'
        ? const Color(0xFFE9A763)
        : const Color(0xFF79A7E8);
    return Row(
      children: [
        Text(
          time,
          style: TextStyle(
            color: mutedText(context),
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            currency,
            style: TextStyle(
              color: colors.primary,
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          impact,
          style: TextStyle(
            color: impactColor,
            fontSize: 9,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
