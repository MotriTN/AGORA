import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:agora/main.dart' as app;
import 'package:agora/services/app_state.dart';
import 'package:agora/widgets/club_card.dart';

/// Drives the app through every screen of docs/rapport_captures.md and
/// saves one screenshot per screen (see test_driver/integration_test.dart).
///
/// flutter drive --driver=test_driver/integration_test.dart
///   --target=integration_test/screenshots_test.dart
///   -d emulator-5554 --dart-define-from-file=env.json
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('captures for the report', (tester) async {
    Future<void> shot(String name) async {
      await tester.pumpAndSettle();
      await binding.takeScreenshot(name);
    }

    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    /// Waits for a network call (AI) to finish: until [busy] disappears.
    Future<void> waitUntilGone(Finder busy, {int seconds = 45}) async {
      await tester.pump(const Duration(milliseconds: 300));
      for (var i = 0; i < seconds * 2 && busy.evaluate().isNotEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      await tester.pumpAndSettle();
    }

    await app.main();
    await tester.pumpAndSettle();
    if (Platform.isAndroid) {
      await binding.convertFlutterSurfaceToImage();
      await tester.pumpAndSettle();
    }

    // 4.1 Accueil
    await shot('role_select');

    // 4.2 Fil en liste
    await tap(find.text('Je suis étudiant'));
    await shot('events_feed_list');

    // 4.3 Fil en grille, filtre Tech
    await tap(find.byTooltip('Afficher en grille'));
    await tap(find.widgetWithText(ChoiceChip, 'Tech'));
    await shot('events_feed_grid');

    // 4.4 Menu de l'appui prolongé
    await tap(find.widgetWithText(ChoiceChip, 'Tous'));
    await tap(find.byTooltip('Afficher en liste'));
    await tester.longPress(find.text('Atelier Flutter : ta première app'));
    await shot('events_feed_bottom_sheet');
    await tap(find.text('Ajouter aux favoris')); // ferme le menu + favori

    // 4.5 Pour toi (deuxième favori : Cloud Day)
    appState.toggleFavorite('ev-06');
    await shot('for_you');

    // 4.6 Assistant IA
    await tap(find.byTooltip('Assistant Agora (IA)'));
    await tester.tap(find.text('Je cherche un événement tech'));
    await waitUntilGone(find.byType(LinearProgressIndicator));
    await shot('assistant');
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 4.7 Clubs, 4.8 Fiche club, 4.9 Fiche événement
    await tap(find.text('Clubs'));
    await shot('clubs');
    await tap(find.descendant(of: find.byType(ClubCard), matching: find.text('IEEE ESCS')));
    await shot('club_detail');
    await tap(find.text('Atelier Flutter : ta première app'));
    await shot('event_detail');

    // 4.10 Inscription : erreurs, puis inscription réelle
    await tap(find.text("S'inscrire"));
    await tap(find.text("Confirmer l'inscription"));
    await shot('registration_form');
    await tester.enterText(find.widgetWithText(TextFormField, 'Nom et prénom'), 'Asma Derbel');
    await tester.enterText(find.widgetWithText(TextFormField, 'E-mail'), 'asma.derbel@example.com');
    await tap(find.text('Bénévole'));
    await tap(find.byType(CheckboxListTile));
    await tap(find.text("Confirmer l'inscription"));
    await tester.pageBack(); // fiche événement -> fiche club
    await tester.pumpAndSettle();
    await tester.pageBack(); // fiche club -> clubs
    await tester.pumpAndSettle();

    // 4.11 Favoris
    await tap(find.text('Favoris'));
    await shot('favorites');

    // 4.12 Tableau de bord organisateur
    await tap(find.text('Profil'));
    await tap(find.text('Organisateur'));
    await tap(find.text('Mon club'));
    await shot('organizer_dashboard');

    // 4.13 Suppression : dialogue de confirmation, puis Annuler
    final webinar = find.text("Webinaire : carrières dans l'ingénierie");
    await tester.ensureVisible(webinar);
    await tester.drag(webinar, const Offset(-500, 0));
    await shot('organizer_delete_dialog');
    await tap(find.text('Annuler'));

    // 4.14 Création avec « Rédiger avec l'IA »
    await tap(find.text('Nouvel événement'));
    await tester.enterText(find.widgetWithText(TextFormField, 'Titre'), 'Atelier Python débutants');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Description'), 'gratuit, apporter son PC, 2 heures');
    final write = find.text("Rédiger avec l'IA");
    await tester.ensureVisible(write);
    await tester.pumpAndSettle();
    await tester.tap(write);
    await waitUntilGone(find.byType(CircularProgressIndicator));
    await shot('event_form_ai');
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 4.15 Liste des inscrits
    await tester.longPress(find.text('Atelier Flutter : ta première app'));
    await tester.pumpAndSettle();
    await tap(find.text('Voir les inscrits'));
    await shot('registrations');
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 4.16 Profil, clair puis sombre
    await tap(find.text('Profil'));
    await shot('profile');
    await tap(find.text('Mode sombre'));
    await shot('profile_dark');
  });
}
