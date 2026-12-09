import 'package:material_ui/material_ui.dart';

import '../services/recommendation_service.dart';
import '../utils/format.dart';

/// Horizontal "Pour toi" strip shown above the feed.
class ForYouSection extends StatelessWidget {
  final List<Recommendation> items;
  final void Function(Recommendation) onTap;

  const ForYouSection({super.key, required this.items, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Row(
            children: [
              Icon(Icons.auto_awesome, size: 20, color: scheme.tertiary),
              const SizedBox(width: 6),
              Text('Pour toi', style: text.titleMedium),
            ],
          ),
        ),
        SizedBox(
          height: 186,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final r = items[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: SizedBox(
                  width: 220,
                  child: Card(
                    child: InkWell(
                      onTap: () => onTap(r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Image.asset(r.event.imageAsset, height: 84, width: 220, fit: BoxFit.cover),
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.event.title,
                                    maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleSmall),
                                Text(formatShort(r.event.dateTime), style: text.bodySmall),
                                const SizedBox(height: 4),
                                Text(r.reason,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.bodySmall?.copyWith(color: scheme.secondary)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
