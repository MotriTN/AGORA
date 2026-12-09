import 'package:material_ui/material_ui.dart';

import '../models/event.dart';
import '../services/app_state.dart';
import '../utils/format.dart';
import '../widgets/empty_state.dart';
import 'event_form_screen.dart';
import 'registrations_screen.dart';

/// Organizer dashboard: club events, swipe to delete + Undo,
/// long-press menu, create/edit via EventFormScreen (awaits the returned Event).
class OrganizerDashboardScreen extends StatefulWidget {
  const OrganizerDashboardScreen({super.key});

  @override
  State<OrganizerDashboardScreen> createState() => _OrganizerDashboardScreenState();
}

class _OrganizerDashboardScreenState extends State<OrganizerDashboardScreen> {
  Future<void> _openForm([Event? event]) async {
    final result = await Navigator.push<Event>(
      context,
      MaterialPageRoute(
        builder: (_) => EventFormScreen(event: event, clubId: appState.managedClubId),
      ),
    );
    if (!mounted || result == null) return;
    appState.saveEvent(result);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(event == null ? 'Événement publié' : 'Événement mis à jour'),
    ));
  }

  void _duplicate(Event e) {
    final copy = e.copyWith(id: appState.newId('ev'), title: '${e.title} (copie)');
    appState.saveEvent(copy);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Événement dupliqué')));
  }

  Future<bool> _confirmDelete(Event e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.delete_outline),
        title: const Text('Supprimer l\'événement ?'),
        content: Text('« ${e.title} » sera retiré du fil des étudiants.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Annuler')),
          ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Supprimer')),
        ],
      ),
    );
    return ok ?? false;
  }

  void _delete(Event e) {
    final index = appState.removeEvent(e);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('« ${e.title} » supprimé'),
        action: SnackBarAction(label: 'Annuler', onPressed: () => appState.restoreEvent(e, index)),
      ));
  }

  void _showMenu(Event e) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Modifier'),
              onTap: () {
                Navigator.pop(sheetContext);
                _openForm(e);
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy_outlined),
              title: const Text('Dupliquer'),
              onTap: () {
                Navigator.pop(sheetContext);
                _duplicate(e);
              },
            ),
            ListTile(
              leading: const Icon(Icons.list_alt),
              title: const Text('Voir les inscrits'),
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.push(context, MaterialPageRoute(builder: (_) => RegistrationsScreen(event: e)));
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
              title: const Text('Supprimer'),
              onTap: () async {
                Navigator.pop(sheetContext);
                if (await _confirmDelete(e) && mounted) _delete(e);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final club = appState.managedClub;
        final events = appState.eventsOfClub(club.id);
        final registrations =
            events.fold<int>(0, (sum, e) => sum + appState.registrationsFor(e.id).length);

        return Scaffold(
          appBar: AppBar(title: const Text('Mon club')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openForm(),
            icon: const Icon(Icons.add),
            label: const Text('Nouvel événement'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(radius: 28, backgroundImage: AssetImage(club.logoAsset)),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(club.name, style: text.titleMedium),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  _Stat(value: '${events.length}', label: 'événements', color: scheme.primary),
                                  const SizedBox(width: 24),
                                  _Stat(value: '$registrations', label: 'inscrits', color: scheme.secondary),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('Balaie vers la gauche pour supprimer, appui long pour plus d\'actions.',
                    style: text.bodySmall),
              ),
              Expanded(
                child: events.isEmpty
                    ? const EmptyState(
                        icon: Icons.event_busy,
                        title: 'Aucun événement',
                        message: 'Publie ton premier événement avec le bouton +.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: events.length,
                        itemBuilder: (context, i) {
                          final e = events[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Dismissible(
                              key: ValueKey(e.id),
                              direction: DismissDirection.endToStart,
                              confirmDismiss: (_) => _confirmDelete(e),
                              onDismissed: (_) => _delete(e),
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.symmetric(horizontal: 24),
                                decoration: BoxDecoration(
                                  color: scheme.error,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(Icons.delete, color: scheme.onError),
                              ),
                              child: Card(
                                child: ListTile(
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.asset(e.imageAsset, width: 52, height: 52, fit: BoxFit.cover),
                                  ),
                                  title: Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                                  subtitle: Text(
                                    '${formatDateTime(e.dateTime)}\n'
                                    '${appState.registrationsFor(e.id).length}/${e.capacity} inscrits',
                                  ),
                                  isThreeLine: true,
                                  trailing: IconButton(
                                    tooltip: 'Modifier',
                                    icon: const Icon(Icons.edit_outlined),
                                    onPressed: () => _openForm(e),
                                  ),
                                  onTap: () => _openForm(e),
                                  onLongPress: () => _showMenu(e),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _Stat({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: color)),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
