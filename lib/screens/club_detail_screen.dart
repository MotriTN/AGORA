import 'package:material_ui/material_ui.dart';

import '../models/club.dart';
import '../services/app_state.dart';
import '../services/launcher_service.dart';
import '../utils/format.dart';
import 'event_detail_screen.dart';

/// Club page: Stack header, contact via url_launcher, upcoming events.
class ClubDetailScreen extends StatelessWidget {
  final Club club;

  const ClubDetailScreen({super.key, required this.club});

  Future<void> _run(BuildContext context, Future<bool> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await action()) {
      messenger.showSnackBar(const SnackBar(content: Text('Aucune application disponible pour cette action.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final events = appState.eventsOfClub(club.id);
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              SizedBox(
                height: 230,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(club.coverAsset, fit: BoxFit.cover),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.black26, Colors.transparent, Colors.black54],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 16,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                            child: CircleAvatar(radius: 30, backgroundImage: AssetImage(club.logoAsset)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(club.name,
                                style: text.titleLarge?.copyWith(color: Colors.white)),
                          ),
                        ],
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
                    Chip(label: Text(club.category), avatar: Icon(Icons.label, color: club.color)),
                    const SizedBox(height: 8),
                    Text(club.description, style: text.bodyLarge),
                    const SizedBox(height: 16),
                    Text('Contacter le club', style: text.titleMedium),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ElevatedButton.icon(
                          icon: const Icon(Icons.mail_outline),
                          label: const Text('E-mail'),
                          onPressed: () => _run(context,
                              () => LauncherService.email(club.email, subject: 'Contact via Agora')),
                        ),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.phone_outlined),
                          label: const Text('Appeler'),
                          onPressed: () => _run(context, () => LauncherService.call(club.phone)),
                        ),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.camera_alt_outlined),
                          label: const Text('Instagram'),
                          onPressed: () => _run(context, () => LauncherService.openUrl(club.instagramUrl)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text('Événements à venir (${events.length})', style: text.titleMedium),
                  ],
                ),
              ),
              if (events.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Aucun événement prévu pour le moment.'),
                ),
              for (final e in events)
                ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(e.imageAsset, width: 56, height: 56, fit: BoxFit.cover),
                  ),
                  title: Text(e.title),
                  subtitle: Text(formatDateTime(e.dateTime)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => EventDetailScreen(event: e)),
                  ),
                ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}
