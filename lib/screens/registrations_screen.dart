import 'package:material_ui/material_ui.dart';

import '../models/event.dart';
import '../models/registration.dart';
import '../services/app_state.dart';
import '../services/launcher_service.dart';
import '../widgets/empty_state.dart';

/// Registrants of one event (organizer).
class RegistrationsScreen extends StatelessWidget {
  final Event event;

  const RegistrationsScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inscrits')),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final list = appState.registrationsFor(event.id);
          return Column(
            children: [
              ListTile(
                title: Text(event.title, style: Theme.of(context).textTheme.titleMedium),
                subtitle: Text('${list.length} / ${event.capacity} places'),
              ),
              const Divider(height: 1),
              Expanded(
                child: list.isEmpty
                    ? const EmptyState(
                        icon: Icons.person_search,
                        title: 'Aucun inscrit',
                        message: 'Les inscriptions des étudiants apparaîtront ici.',
                      )
                    : ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final r = list[i];
                          return ListTile(
                            leading: CircleAvatar(child: Text(r.fullName.characters.first.toUpperCase())),
                            title: Text(r.fullName),
                            subtitle: Text('${r.studyLevel} · ${r.participationType.label} · ${r.email}'),
                            trailing: IconButton(
                              tooltip: 'Écrire à ${r.fullName}',
                              icon: const Icon(Icons.mail_outline),
                              onPressed: () => LauncherService.email(r.email, subject: event.title),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
