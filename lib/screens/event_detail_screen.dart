import 'package:material_ui/material_ui.dart';

import '../models/event.dart';
import '../models/registration.dart';
import '../models/user_role.dart';
import '../services/app_state.dart';
import '../services/launcher_service.dart';
import '../utils/format.dart';
import '../widgets/category_badge.dart';
import '../widgets/info_row.dart';
import 'club_detail_screen.dart';
import 'registration_screen.dart';
import 'registrations_screen.dart';

/// Event detail. Receives an Event; awaits the Registration returned by
/// RegistrationScreen through Navigator.pop.
class EventDetailScreen extends StatefulWidget {
  final Event event;

  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  bool _registering = false;

  Future<void> _register() async {
    setState(() => _registering = true);
    final registration = await Navigator.push<Registration>(
      context,
      MaterialPageRoute(builder: (_) => RegistrationScreen(event: widget.event)),
    );
    if (!mounted) return;
    setState(() => _registering = false);
    if (registration == null) return;
    appState.addRegistration(registration);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Inscription confirmée, ${registration.fullName.split(' ').first} !'),
    ));
  }

  Future<void> _launch(Future<bool> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await action()) {
      messenger.showSnackBar(const SnackBar(content: Text('Impossible d\'ouvrir le lien.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        // Latest version (the organizer may have edited it).
        final e = appState.eventById(widget.event.id) ?? widget.event;
        final club = appState.clubById(e.clubId);
        final fav = appState.isFavorite(e.id);
        final registered = appState.isRegistered(e.id);
        final count = appState.registrationsFor(e.id).length;
        final full = count >= e.capacity;
        final text = Theme.of(context).textTheme;
        final scheme = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: Text(club.shortName),
            actions: [
              IconButton(
                tooltip: fav ? 'Retirer des favoris' : 'Ajouter aux favoris',
                icon: Icon(fav ? Icons.favorite : Icons.favorite_border,
                    color: fav ? Colors.redAccent : null),
                onPressed: () => appState.toggleFavorite(e.id),
              ),
              IconButton(
                tooltip: 'Partager',
                icon: const Icon(Icons.share),
                onPressed: () => LauncherService.shareEvent(e, club),
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(e.imageAsset, fit: BoxFit.cover),
                        Positioned(left: 16, bottom: 16, child: CategoryBadge(category: e.category)),
                        Positioned(
                          right: 16,
                          bottom: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: scheme.surface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Text('${e.dateTime.day}',
                                    style: text.titleLarge?.copyWith(color: scheme.primary)),
                                Text(formatShort(e.dateTime).split(' ').last, style: text.labelSmall),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.title, style: text.headlineSmall),
                        const SizedBox(height: 8),
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ClubDetailScreen(club: club)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                CircleAvatar(radius: 14, backgroundImage: AssetImage(club.logoAsset)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(club.name,
                                      style: TextStyle(color: club.color, fontWeight: FontWeight.w600)),
                                ),
                                const Icon(Icons.chevron_right),
                              ],
                            ),
                          ),
                        ),
                        const Divider(),
                        InfoRow(icon: Icons.schedule, text: formatDateTime(e.dateTime)),
                        if (e.isOnline)
                          InfoRow(
                            icon: Icons.videocam_outlined,
                            text: 'En ligne',
                            trailing: e.onlineUrl == null
                                ? null
                                : TextButton(
                                    onPressed: () => _launch(() => LauncherService.openUrl(e.onlineUrl!)),
                                    child: const Text('Rejoindre'),
                                  ),
                          )
                        else
                          InfoRow(
                            icon: Icons.place_outlined,
                            text: e.venueName,
                            trailing: TextButton(
                              onPressed: () => _launch(() => LauncherService.openMaps(e.venueQuery)),
                              child: const Text('Itinéraire'),
                            ),
                          ),
                        InfoRow(icon: Icons.people_outline, text: '$count / ${e.capacity} inscrits'),
                        Padding(
                          padding: const EdgeInsets.only(left: 32, bottom: 8),
                          child: LinearProgressIndicator(
                            value: e.capacity == 0 ? 0 : count / e.capacity,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('À propos', style: text.titleMedium),
                        const SizedBox(height: 6),
                        Text(e.description, style: text.bodyLarge),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [for (final t in e.tags) Chip(label: Text('#$t'))],
                        ),
                        if (appState.role == UserRole.organizer) ...[
                          const SizedBox(height: 8),
                          TextButton.icon(
                            icon: const Icon(Icons.list_alt),
                            label: const Text('Voir les inscrits'),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => RegistrationsScreen(event: e)),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: ElevatedButton.icon(
                icon: Icon(registered ? Icons.check_circle : Icons.how_to_reg),
                label: Text(registered
                    ? 'Déjà inscrit'
                    : full
                        ? 'Complet'
                        : 'S\'inscrire'),
                onPressed: registered || full || _registering ? null : _register,
              ),
            ),
          ),
        );
      },
    );
  }
}
