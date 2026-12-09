import 'package:material_ui/material_ui.dart';

import '../models/club.dart';

class ClubCard extends StatelessWidget {
  final Club club;
  final int eventCount;
  final VoidCallback onTap;

  const ClubCard({super.key, required this.club, required this.eventCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 6, color: club.color),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(radius: 34, backgroundImage: AssetImage(club.logoAsset)),
                    const SizedBox(height: 10),
                    Text(club.shortName,
                        style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
                    Text(club.category, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 6),
                    Text('$eventCount événement${eventCount > 1 ? 's' : ''}',
                        style: TextStyle(color: club.color, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
