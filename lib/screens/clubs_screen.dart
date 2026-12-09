import 'package:material_ui/material_ui.dart';

import '../services/app_state.dart';
import '../widgets/club_card.dart';
import 'club_detail_screen.dart';

/// Club directory (GridView.builder of ClubCard).
class ClubsScreen extends StatelessWidget {
  const ClubsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clubs')),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final clubs = appState.clubs;
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisExtent: 200,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: clubs.length,
            itemBuilder: (context, i) {
              final club = clubs[i];
              return ClubCard(
                club: club,
                eventCount: appState.eventsOfClub(club.id).length,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ClubDetailScreen(club: club)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
