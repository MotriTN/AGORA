import 'package:material_ui/material_ui.dart';

import '../models/club.dart';
import '../models/event.dart';
import '../services/app_state.dart';
import '../utils/format.dart';
import 'category_badge.dart';

/// Event card: tap = open, double-tap = favorite (heart animation),
/// long-press = handled by parent (bottom sheet).
class EventCard extends StatefulWidget {
  final Event event;
  final Club club;
  final bool compact;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const EventCard({
    super.key,
    required this.event,
    required this.club,
    required this.onTap,
    required this.onLongPress,
    this.compact = false,
  });

  @override
  State<EventCard> createState() => _EventCardState();
}

class _EventCardState extends State<EventCard> {
  bool _showHeart = false;

  void _onDoubleTap() {
    final added = appState.toggleFavorite(widget.event.id);
    setState(() => _showHeart = true);
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _showHeart = false);
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(added ? 'Ajouté aux favoris' : 'Retiré des favoris'),
        duration: const Duration(seconds: 1),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    final scheme = Theme.of(context).colorScheme;
    final fav = appState.isFavorite(e.id);

    return Card(
      child: InkWell(
        onTap: widget.onTap,
        onDoubleTap: _onDoubleTap,
        onLongPress: widget.onLongPress,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: widget.compact ? 16 / 10 : 16 / 8,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(e.imageAsset, fit: BoxFit.cover),
                  Positioned(left: 10, top: 10, child: CategoryBadge(category: e.category)),
                  Positioned(
                    right: 4,
                    top: 4,
                    child: IconButton.filledTonal(
                      tooltip: fav ? 'Retirer des favoris' : 'Ajouter aux favoris',
                      icon: Icon(fav ? Icons.favorite : Icons.favorite_border,
                          color: fav ? Colors.redAccent : null),
                      onPressed: () => appState.toggleFavorite(e.id),
                    ),
                  ),
                  Center(
                    child: AnimatedScale(
                      scale: _showHeart ? 1.2 : 0,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutBack,
                      child: Icon(fav ? Icons.favorite : Icons.heart_broken,
                          color: Colors.white, size: 80,
                          shadows: const [Shadow(blurRadius: 12, color: Colors.black45)]),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.event, size: 16, color: scheme.secondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          widget.compact ? formatShort(e.dateTime) : formatDateTime(e.dateTime),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      CircleAvatar(radius: 9, backgroundImage: AssetImage(widget.club.logoAsset)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(widget.club.shortName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: widget.club.color, fontWeight: FontWeight.w600)),
                      ),
                      if (!widget.compact && e.isOnline) const Icon(Icons.videocam_outlined, size: 18),
                    ],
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
