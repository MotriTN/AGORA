# Agora

Hub mobile de la vie associative de l'ESCS : les étudiants découvrent les clubs et leurs événements, s'inscrivent et gardent leurs favoris ; les organisateurs publient et gèrent les événements de leur club.

**Binôme :** Mohamed Trigui et Asma Derbel — projet Flutter du module Développement mobile.

> ⚠️ Ce code a été généré avec l'aide de Claude **sans être compilé** (aucun SDK Flutter disponible dans l'environnement de génération). Lancez `flutter analyze` et corrigez les éventuelles erreurs avant tout commit ; consignez chaque correction dans `docs/rapport_ia.md`.

## Lancer le projet

```bash
flutter create --project-name agora --org tn.escs .   # génère android/, ios/, web/… sans écraser lib/
flutter pub get
flutter analyze
flutter run
```

Flutter **3.47 ou plus récent** requis : Material vient du paquet `material_ui` (`package:material_ui/material_ui.dart`), qui remplace `package:flutter/material.dart`, déprécié depuis 3.47.

## Structure

```
lib/
  main.dart                 MaterialApp, thèmes clair/sombre, localisation FR
  models/                   Club, Event (+ EventCategory), Registration, UserRole
  services/                 AppState (ChangeNotifier), DataService (JSON), LauncherService (url_launcher, share_plus)
  theme/app_theme.dart      « Agora theme » (terracotta, olive, or, marbre)
  utils/format.dart         dates en français
  widgets/                  EventCard, ClubCard, CategoryBadge, InfoRow, EmptyState
  screens/                  11 écrans + HomeShell
assets/data/                clubs.json (5 clubs), events.json (12 événements de démonstration)
assets/images/              visuels générés (pas de logos officiels)
docs/                       cahier des charges, rapports, captures
```

## Exigence → fichier

| Exigence du sujet | Où |
|---|---|
| ≥ 3 écrans, dossiers models/ widgets/ screens/ | 11 écrans dans `lib/screens/` |
| StatelessWidget | `RoleSelectScreen`, `ClubsScreen`, `ClubDetailScreen`, `FavoritesScreen`, `ProfileScreen`, `ClubCard`, `CategoryBadge`, `InfoRow`, `EmptyState` |
| StatefulWidget | `EventsFeedScreen`, `EventDetailScreen`, `RegistrationScreen`, `EventFormScreen`, `OrganizerDashboardScreen`, `HomeShell`, `EventCard` |
| Row, Column, Stack, Padding, Container | `event_card.dart` (Stack image + badge + cœur), `club_detail_screen.dart` (en-tête Stack), `event_detail_screen.dart`, `empty_state.dart` |
| Composants Material | Scaffold, AppBar, Card, ListTile, Chip/ChoiceChip, FAB étendu, SnackBar, AlertDialog, BottomSheet, NavigationBar/Rail, SegmentedButton, Switch |
| TextField / TextFormField + validation | recherche dans `events_feed_screen.dart` ; `registration_screen.dart`, `event_form_screen.dart` |
| Radio / Checkbox | `registration_screen.dart` (participant/bénévole, consentement), `event_form_screen.dart` (présentiel/en ligne, réservé aux membres) |
| TextButton / ElevatedButton | `role_select_screen.dart`, formulaires, `club_detail_screen.dart` |
| onPressed / onChanged / onTap | partout (boutons, champs, chips, ListTile) |
| Gestes : appui, double appui, appui long | `event_card.dart` (`InkWell` onTap / onDoubleTap + animation cœur / onLongPress → feuille du bas) |
| Balayage + SnackBar Annuler | `organizer_dashboard_screen.dart` (`Dismissible` + confirmation + `SnackBarAction`) |
| Image.asset, icônes, thème | `assets/images/`, `theme/app_theme.dart` (ColorScheme.fromSeed + thèmes de composants), mode sombre dans `profile_screen.dart` |
| ListView / GridView | `events_feed_screen.dart` (ListView.builder ⇄ GridView.builder), `clubs_screen.dart` (GridView.builder), `favorites_screen.dart`, `organizer_dashboard_screen.dart` |
| Navigator.push avec modèle en argument | `EventDetailScreen(event:)`, `ClubDetailScreen(club:)`, `RegistrationScreen(event:)`, `EventFormScreen(event:)`, `RegistrationsScreen(event:)` |
| Navigator.pop avec résultat + await | `RegistrationScreen` → `Registration` (attendu dans `event_detail_screen.dart`) ; `EventFormScreen` → `Event` (attendu dans `organizer_dashboard_screen.dart`) |
| État réactif | `setState` + `AppState extends ChangeNotifier` écouté par `ListenableBuilder` (`services/app_state.dart`) |
| API de l'appareil | `services/launcher_service.dart` : mailto, tel, https (Instagram, lien en ligne), Google Maps ; partage avec `share_plus` |
| UX responsive | `LayoutBuilder` (NavigationRail ≥ 840 px, grille adaptative), états vides, dialogues, SnackBars, tooltips, cibles ≥ 48 px |

## Données

Les contacts des clubs (`example.com`, `+216 00 000 00x`) et les événements sont **fictifs**. Les liens Instagram pointent vers des pages de hashtags. Avant la démo : obtenir l'accord de chaque responsable de club, et remplacer les contacts par les vrais si les clubs le souhaitent.
