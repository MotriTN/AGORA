# Agora

Hub mobile de la vie associative de l'ESCS : les étudiants découvrent les clubs et leurs événements, s'inscrivent et gardent leurs favoris ; les organisateurs publient et gèrent les événements de leur club.

**Binôme :** Mohamed Trigui et Asma Derbel (G4) — projet Flutter du module Développement mobile.

**Livrables :** [Cahier des charges](docs/cahier_des_charges.md) · [Rapport d'intégration de l'IA](docs/rapport_ia.md) · [Rapport de captures](docs/rapport_captures.md) · [Journal de développement](docs/journal_developpement.md) · [Notes pour l'oral](docs/presentation_orale.md)

> La première version du code a été générée avec l'aide de Claude, puis compilée, analysée (`flutter analyze` : 0 problème), testée (`flutter test`) et exécutée sur émulateur Android par l'équipe. Détails dans `docs/rapport_ia.md`.

## Lancer le projet

```bash
flutter create --project-name agora --org tn.escs .   # génère android/, ios/, web/… sans écraser lib/
flutter pub get
flutter analyze
flutter run
```

Flutter **3.47 ou plus récent** requis : Material vient du paquet `material_ui` (`package:material_ui/material_ui.dart`), qui remplace `package:flutter/material.dart`, déprécié depuis 3.47.

## Fonctionnalités IA

| Fonctionnalité | Où | Technologie | Réseau |
|---|---|---|---|
| **Assistant Agora** : questions en français sur les événements, réponses limitées au catalogue, raccourcis vers les fiches citées | ✨ dans l'AppBar du fil → `screens/assistant_screen.dart` | Gemini (`services/ai_service.dart`) | Oui |
| **Rédiger avec l'IA** : brouillon de description à partir du titre, des détails et de mots-clés | `screens/event_form_screen.dart` | Gemini | Oui |
| **Scanner une affiche** : photo → texte (OCR) → formulaire pré-rempli | `screens/event_form_screen.dart`, `services/poster_scan_service.dart` | ML Kit sur l'appareil (OCR) + Gemini pour structurer ; règles locales si pas de clé | OCR hors ligne |
| **Pour toi** : recommandations d'après les favoris et inscriptions, avec la raison affichée | haut du fil → `widgets/for_you_section.dart`, `services/recommendation_service.dart` | Filtrage par contenu, sur l'appareil | Non |

### Configurer la clé Gemini

1. Créez une clé gratuite sur Google AI Studio.
2. Copiez `env.example.json` en `env.json` et collez la clé. `env.json` est ignoré par Git : **ne committez jamais la clé**.
3. Lancez : `flutter run --dart-define-from-file=env.json`

Sans clé, l'app fonctionne : « Pour toi » et l'OCR restent actifs, et les écrans IA affichent un message clair.

### À ajouter dans les dossiers générés par `flutter create`

- **Android** (`android/app/src/main/AndroidManifest.xml`, avant `<application>`) : `<uses-permission android:name="android.permission.INTERNET"/>` — sans cette ligne, l'IA ne marche pas en build release.
- **iOS** (`ios/Runner/Info.plist`) : clés `NSCameraUsageDescription` et `NSPhotoLibraryUsageDescription`, et cible de déploiement iOS 15.5 minimum (ML Kit).

### Limite connue (production)

Avec `--dart-define`, la clé est incluse dans l'application compilée et peut être extraite. C'est acceptable pour la démo ; pour une vraie publication, il faut passer par un serveur intermédiaire (par exemple Firebase AI Logic ou une Cloud Function) qui garde la clé.

## Captures d'écran automatiques

L'application se pilote seule et enregistre les 17 captures du rapport dans `docs/screenshots/`. Sous Windows, émulateur ouvert : double-cliquer sur `capture_screenshots.bat`. Ou bien :

```bash
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/screenshots_test.dart -d emulator-5554 --dart-define-from-file=env.json
```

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
