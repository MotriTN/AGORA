import 'package:material_ui/material_ui.dart';

import '../models/user_role.dart';
import '../services/app_state.dart';
import 'clubs_screen.dart';
import 'events_feed_screen.dart';
import 'favorites_screen.dart';
import 'organizer_dashboard_screen.dart';
import 'profile_screen.dart';

class _Tab {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget page;
  const _Tab(this.label, this.icon, this.selectedIcon, this.page);
}

/// Main shell: tabs depend on the role. NavigationBar on phones,
/// NavigationRail on wide screens (LayoutBuilder).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  UserRole? _lastRole;

  List<_Tab> _tabsFor(UserRole role) => role == UserRole.student
      ? const [
          _Tab('Événements', Icons.event_outlined, Icons.event, EventsFeedScreen()),
          _Tab('Clubs', Icons.groups_outlined, Icons.groups, ClubsScreen()),
          _Tab('Favoris', Icons.favorite_border, Icons.favorite, FavoritesScreen()),
          _Tab('Profil', Icons.person_outline, Icons.person, ProfileScreen()),
        ]
      : const [
          _Tab('Mon club', Icons.dashboard_outlined, Icons.dashboard, OrganizerDashboardScreen()),
          _Tab('Événements', Icons.event_outlined, Icons.event, EventsFeedScreen()),
          _Tab('Profil', Icons.person_outline, Icons.person, ProfileScreen()),
        ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final role = appState.role;
        final tabs = _tabsFor(role);
        if (_lastRole != role) {
          // Role switched from the profile: keep the user on the Profile tab.
          if (_lastRole != null) _index = tabs.length - 1;
          _lastRole = role;
        }
        if (_index >= tabs.length) _index = 0;
        final body = IndexedStack(index: _index, children: [for (final t in tabs) t.page]);

        return LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth >= 840) {
            return Scaffold(
              body: Row(
                children: [
                  NavigationRail(
                    selectedIndex: _index,
                    labelType: NavigationRailLabelType.all,
                    onDestinationSelected: (i) => setState(() => _index = i),
                    destinations: [
                      for (final t in tabs)
                        NavigationRailDestination(
                            icon: Icon(t.icon), selectedIcon: Icon(t.selectedIcon), label: Text(t.label)),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: body),
                ],
              ),
            );
          }
          return Scaffold(
            body: body,
            bottomNavigationBar: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                for (final t in tabs)
                  NavigationDestination(icon: Icon(t.icon), selectedIcon: Icon(t.selectedIcon), label: t.label),
              ],
            ),
          );
        });
      },
    );
  }
}
