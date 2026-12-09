import 'package:material_ui/material_ui.dart';

import '../services/app_state.dart';
import '../utils/format.dart';
import '../widgets/empty_state.dart';
import 'event_detail_screen.dart';

/// Favorites: reacts to AppState, empty state when nothing is saved.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes favoris')),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final favorites = appState.favorites;
          if (favorites.isEmpty) {
            return const EmptyState(
              icon: Icons.favorite_border,
              title: 'Pas encore de favoris',
              message: 'Appuie deux fois sur un événement pour l\'ajouter ici.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: favorites.length,
            itemBuilder: (context, i) {
              final e = favorites[i];
              final club = appState.clubById(e.clubId);
              return ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(e.imageAsset, width: 56, height: 56, fit: BoxFit.cover),
                ),
                title: Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('${club.shortName} · ${formatDateTime(e.dateTime)}'),
                trailing: IconButton(
                  tooltip: 'Retirer des favoris',
                  icon: const Icon(Icons.favorite, color: Colors.redAccent),
                  onPressed: () {
                    appState.toggleFavorite(e.id);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(
                        content: Text('« ${e.title} » retiré des favoris'),
                        action: SnackBarAction(
                          label: 'Annuler',
                          onPressed: () => appState.toggleFavorite(e.id),
                        ),
                      ));
                  },
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => EventDetailScreen(event: e)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
