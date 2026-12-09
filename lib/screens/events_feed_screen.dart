import 'package:material_ui/material_ui.dart';

import '../models/event.dart';
import '../services/app_state.dart';
import '../services/launcher_service.dart';
import '../services/recommendation_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/event_card.dart';
import '../widgets/for_you_section.dart';
import 'assistant_screen.dart';
import 'event_detail_screen.dart';

/// Events feed: search, category filters, list/grid toggle,
/// double-tap favorite, long-press bottom sheet.
class EventsFeedScreen extends StatefulWidget {
  const EventsFeedScreen({super.key});

  @override
  State<EventsFeedScreen> createState() => _EventsFeedScreenState();
}

class _EventsFeedScreenState extends State<EventsFeedScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  EventCategory? _category;
  bool _grid = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Event> _filtered() {
    final q = _query.trim().toLowerCase();
    return appState.events.where((e) {
      final club = appState.clubById(e.clubId);
      final matchesQuery = q.isEmpty ||
          e.title.toLowerCase().contains(q) ||
          club.name.toLowerCase().contains(q) ||
          e.tags.any((t) => t.toLowerCase().contains(q));
      return matchesQuery && (_category == null || e.category == _category);
    }).toList();
  }

  void _openDetail(Event e) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(event: e)));

  void _showActions(Event e) {
    final club = appState.clubById(e.clubId);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final fav = appState.isFavorite(e.id);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(e.title, style: Theme.of(context).textTheme.titleMedium),
                subtitle: Text(club.name),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.open_in_new),
                title: const Text('Voir les détails'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openDetail(e);
                },
              ),
              ListTile(
                leading: Icon(fav ? Icons.favorite : Icons.favorite_border),
                title: Text(fav ? 'Retirer des favoris' : 'Ajouter aux favoris'),
                onTap: () {
                  appState.toggleFavorite(e.id);
                  Navigator.pop(sheetContext);
                },
              ),
              ListTile(
                leading: const Icon(Icons.share),
                title: const Text('Partager'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  LauncherService.shareEvent(e, club);
                },
              ),
              if (!e.isOnline)
                ListTile(
                  leading: const Icon(Icons.map_outlined),
                  title: const Text('Ouvrir le lieu dans Maps'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    LauncherService.openMaps(e.venueQuery);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _card(Event e, {bool compact = false}) => EventCard(
        event: e,
        club: appState.clubById(e.clubId),
        compact: compact,
        onTap: () => _openDetail(e),
        onLongPress: () => _showActions(e),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Événements'),
        actions: [
          IconButton(
            tooltip: 'Assistant Agora (IA)',
            icon: const Icon(Icons.auto_awesome),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AssistantScreen()),
            ),
          ),
          IconButton(
            tooltip: _grid ? 'Afficher en liste' : 'Afficher en grille',
            icon: Icon(_grid ? Icons.view_agenda_outlined : Icons.grid_view),
            onPressed: () => setState(() => _grid = !_grid),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Rechercher un événement, un club, un tag…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Effacer',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() {
                          _searchController.clear();
                          _query = '';
                        }),
                      ),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: const Text('Tous'),
                    selected: _category == null,
                    onSelected: (_) => setState(() => _category = null),
                  ),
                ),
                for (final c in EventCategory.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      avatar: Icon(c.icon, size: 18),
                      label: Text(c.label),
                      selected: _category == c,
                      onSelected: (sel) => setState(() => _category = sel ? c : null),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: ListenableBuilder(
              listenable: appState,
              builder: (context, _) {
                final events = _filtered();
                if (events.isEmpty) {
                  return const EmptyState(
                    icon: Icons.search_off,
                    title: 'Aucun événement',
                    message: 'Essaie une autre recherche ou une autre catégorie.',
                  );
                }
                final recommendations = _query.isEmpty && _category == null
                    ? RecommendationService.forYou(appState)
                    : const <Recommendation>[];
                final results = LayoutBuilder(builder: (context, constraints) {
                  const pad = 16.0, gap = 12.0;
                  if (_grid) {
                    final count = (constraints.maxWidth / 240).floor().clamp(2, 6);
                    final itemWidth = (constraints.maxWidth - 2 * pad - (count - 1) * gap) / count;
                    return GridView.builder(
                      padding: const EdgeInsets.all(pad),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: count,
                        crossAxisSpacing: gap,
                        mainAxisSpacing: gap,
                        mainAxisExtent: itemWidth / 1.6 + 124,
                      ),
                      itemCount: events.length,
                      itemBuilder: (_, i) => _card(events[i], compact: true),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(pad),
                    itemCount: events.length,
                    itemBuilder: (_, i) => Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: gap),
                          child: _card(events[i]),
                        ),
                      ),
                    ),
                  );
                });
                if (recommendations.isEmpty) return results;
                return Column(
                  children: [
                    ForYouSection(
                      items: recommendations,
                      onTap: (r) => _openDetail(r.event),
                    ),
                    Expanded(child: results),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
