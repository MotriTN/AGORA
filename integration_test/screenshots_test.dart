import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:agora/main.dart' as app;
import 'package:agora/services/app_state.dart';
import 'package:agora/widgets/club_card.dart';

/// Drives the app through every screen of the report and saves one
/// screenshot per screen. Each step is independent: if one fails, it is
/// logged, the app goes back to its home screen and the next step runs.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('captures for the report', (tester) async {
    final failed = <String>[];

    Future<void> settle() async {
      try {
        await tester.pumpAndSettle(const Duration(milliseconds: 100), EnginePhase.sendSemanticsUpdate,
            const Duration(seconds: 8));
      } catch (_) {
        // An endless animation (progress indicator) must not stop the run.
      }
    }

    Future<void> shot(String name) async {
      await settle();
      await binding.takeScreenshot(name);
      // ignore: avoid_print
      print('OK   $name');
    }

    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f.first);
      await settle();
      await tester.tap(f.first);
      await settle();
    }

    /// Waits until [busy] (an AI loading indicator) disappears.
    Future<void> waitUntilGone(Finder busy, {int seconds = 45}) async {
      await tester.pump(const Duration(milliseconds: 300));
      for (var i = 0; i < seconds * 2 && busy.evaluate().isNotEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      await settle();
    }

    /// Closes sheets, dialogs and pages: back to the home tabs.
    Future<void> home() async {
      final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
      navigator.popUntil((route) => route.isFirst);
      await settle();
    }

    Future<void> step(String name, Future<void> Function() body) async {
      try {
        await body();
      } catch (e) {
        failed.add(name);
        // ignore: avoid_print
        print('FAIL $name : $e');
        try {
          await home();
        } catch (_) {}
      }
    }

    await app.main();
    await settle();
    if (Platform.isAndroid) {
      await binding.convertFlutterSurfaceToImage();
      await settle();
    }

    // ---------- Côté étudiant ----------
    await step('role_select', () => shot('role_select'));

    await step('events_feed_list', () async {
      await tap(find.text('Je suis étudiant'));
      await shot('events_feed_list');
    });

    await step('events_feed_grid', () async {
      await tap(find.byTooltip('Afficher en grille'));
      await tap(find.widgetWithText(ChoiceChip, 'Tech'));
      await shot('events_feed_grid');
      // Back to "Tous" by unselecting Tech (no need to scroll the chips).
      await tap(find.widgetWithText(ChoiceChip, 'Tech'));
      await tap(find.byTooltip('Afficher en liste'));
    });

    await step('events_feed_bottom_sheet', () async {
      await home();
      await tester.longPress(find.text('Atelier Flutter : ta première app').first);
      await shot('events_feed_bottom_sheet');
      await tap(find.text('Ajouter aux favoris'));
    });

    await step('for_you', () async {
      await home();
      if (!appState.isFavorite('ev-01')) appState.toggleFavorite('ev-01');
      if (!appState.isFavorite('ev-06')) appState.toggleFavorite('ev-06');
      await shot('for_you');
    });

    await step('assistant', () async {
      await home();
      await tap(find.byTooltip('Assistant Agora (IA)'));
      await tester.tap(find.text('Je cherche un événement tech'));
      await waitUntilGone(find.byType(LinearProgressIndicator));
      await shot('assistant');
    });

    await step('clubs', () async {
      await home();
      await tap(find.text('Clubs'));
      await shot('clubs');
    });

    await step('club_detail', () async {
      await home();
      await tap(find.text('Clubs'));
      await tap(find.descendant(of: find.byType(ClubCard), matching: find.text('IEEE ESCS')));
      await shot('club_detail');
    });

    await step('event_detail', () async {
      await tap(find.text('Atelier Flutter : ta première app'));
      await shot('event_detail');
    });

    await step('registration_form', () async {
      await tap(find.text("S'inscrire"));
      await tap(find.text("Confirmer l'inscription"));
      await shot('registration_form');
      await tester.enterText(find.widgetWithText(TextFormField, 'Nom et prénom'), 'Asma Derbel');
      await tester.enterText(find.widgetWithText(TextFormField, 'E-mail'), 'asma.derbel@example.com');
      await tap(find.text('Bénévole'));
      await tap(find.byType(CheckboxListTile));
      await tap(find.text("Confirmer l'inscription"));
    });

    await step('favorites', () async {
      await home();
      await tap(find.text('Favoris'));
      await shot('favorites');
    });

    // ---------- Côté organisateur ----------
    await step('organizer_dashboard', () async {
      await home();
      await tap(find.text('Profil'));
      await tap(find.text('Organisateur'));
      await tap(find.text('Mon club'));
      await shot('organizer_dashboard');
    });

    await step('organizer_delete_dialog', () async {
      await home();
      final webinar = find.text("Webinaire : carrières dans l'ingénierie");
      await tester.ensureVisible(webinar);
      await settle();
      await tester.drag(webinar, const Offset(-600, 0));
      await shot('organizer_delete_dialog');
      await tap(find.text('Annuler'));
    });

    await step('event_form_ai', () async {
      await home();
      await tap(find.text('Nouvel événement'));
      await tester.enterText(find.widgetWithText(TextFormField, 'Titre'), 'Atelier Python débutants');
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Description'), 'gratuit, apporter son PC, 2 heures');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tap(find.text("Rédiger avec l'IA"));
      await waitUntilGone(find.byType(CircularProgressIndicator));
      await shot('event_form_ai');
    });

    await step('registrations', () async {
      await home();
      await tester.longPress(find.text('Atelier Flutter : ta première app').first);
      await settle();
      await tap(find.text('Voir les inscrits'));
      await shot('registrations');
    });

    await step('profile', () async {
      await home();
      await tap(find.text('Profil'));
      await shot('profile');
    });

    await step('profile_dark', () async {
      await tap(find.text('Mode sombre'));
      await shot('profile_dark');
    });

    // ignore: avoid_print
    print(failed.isEmpty ? 'Toutes les captures sont faites.' : 'Captures manquées : ${failed.join(', ')}');
  });
}
