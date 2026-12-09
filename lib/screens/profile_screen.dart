import 'package:material_ui/material_ui.dart';

import '../models/user_role.dart';
import '../services/app_state.dart';
import 'role_select_screen.dart';

/// Profile and settings: role switch, managed club, dark mode, about.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final isOrganizer = appState.role == UserRole.organizer;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        child: Icon(isOrganizer ? Icons.campaign : Icons.school, size: 30),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(appState.role.label, style: text.titleLarge),
                            Text('${appState.favorites.length} favoris · '
                                '${appState.registrationCount} inscriptions'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Rôle', style: text.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<UserRole>(
                segments: const [
                  ButtonSegment(value: UserRole.student, label: Text('Étudiant'), icon: Icon(Icons.school)),
                  ButtonSegment(value: UserRole.organizer, label: Text('Organisateur'), icon: Icon(Icons.campaign)),
                ],
                selected: {appState.role},
                onSelectionChanged: (s) => appState.setRole(s.first),
              ),
              if (isOrganizer) ...[
                const SizedBox(height: 16),
                Text('Club géré', style: text.titleMedium),
                DropdownButton<String>(
                  isExpanded: true,
                  value: appState.managedClubId,
                  items: [
                    for (final c in appState.clubs) DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ],
                  onChanged: (id) {
                    if (id != null) appState.setManagedClub(id);
                  },
                ),
              ],
              const SizedBox(height: 16),
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Mode sombre'),
                value: appState.themeMode == ThemeMode.dark,
                onChanged: appState.setDarkMode,
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('À propos d\'Agora'),
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: 'Agora',
                  applicationVersion: '1.0.0',
                  applicationIcon: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset('assets/images/agora_logo.png', width: 48),
                  ),
                  children: const [
                    Text('Projet Flutter réalisé par Mohamed Trigui et Asma Derbel (ESCS). '
                        'Les événements affichés sont des données de démonstration.'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Revenir à l\'accueil'),
                onPressed: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const RoleSelectScreen()),
                  (route) => false,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
