import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:agora/models/event.dart';
import 'package:agora/screens/role_select_screen.dart';

void main() {
  testWidgets('RoleSelectScreen shows both role buttons', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: RoleSelectScreen()));

    expect(find.text('Agora'), findsOneWidget);
    expect(find.text('Je suis étudiant'), findsOneWidget);
    expect(find.text('Je suis organisateur d\'un club'), findsOneWidget);
  });

  test('Event.fromJson parses category, date and tags', () {
    final event = Event.fromJson({
      'id': 'ev-test',
      'clubId': 'ieee',
      'title': 'Test',
      'description': 'Description',
      'category': 'tech',
      'dateTime': '2027-01-16T14:00:00',
      'venueName': 'ESCS',
      'venueQuery': 'ESCS Sfax',
      'isOnline': false,
      'capacity': 30,
      'imageAsset': 'assets/images/event_tech.png',
      'tags': ['Atelier'],
    });

    expect(event.category, EventCategory.tech);
    expect(event.dateTime, DateTime(2027, 1, 16, 14));
    expect(event.tags, ['Atelier']);
  });
}
