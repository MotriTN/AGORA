# Répartition du travail (TASKS)

Chaque membre committe **depuis son propre compte GitHub**, sur sa branche, puis ouvre une Pull Request relue par l'autre.

## 0. Base commune — ensemble, sur `main`, en premier

- [ ] `pubspec.yaml`, `analysis_options.yaml`, `README.md`
- [ ] `lib/models/` (Club, Event, Registration, UserRole)
- [ ] `lib/services/` (app_state, data_service, launcher_service), `lib/utils/format.dart`
- [ ] `lib/theme/app_theme.dart`, `lib/main.dart`
- [ ] `assets/data/*.json`, `assets/images/*`
- [ ] `docs/cahier_des_charges.md`

Commits suggérés : `chore: init Flutter project`, `feat(models): data models`, `feat(services): app state and platform services`, `feat(theme): Agora theme`.
Astuce : committer la base avec des écrans vides (stubs) pour que `main` compile, puis chacun remplace ses stubs sur sa branche.

## 1. Asma Derbel — côté étudiant (`feature/student-*`)

| Branche | Fichiers |
|---|---|
| `feature/student-feed` | `screens/events_feed_screen.dart`, `widgets/event_card.dart`, `widgets/category_badge.dart`, `widgets/empty_state.dart` |
| `feature/student-clubs` | `screens/clubs_screen.dart`, `screens/club_detail_screen.dart`, `widgets/club_card.dart` |
| `feature/student-event` | `screens/event_detail_screen.dart`, `screens/registration_screen.dart`, `widgets/info_row.dart` |
| `feature/student-favorites` | `screens/favorites_screen.dart` |

Livrable : `docs/rapport_captures.md` + `docs/screenshots/`.

## 2. Mohamed Trigui — côté organisateur + coque (`feature/organizer-*`)

| Branche | Fichiers |
|---|---|
| `feature/organizer-shell` | `screens/role_select_screen.dart`, `screens/home_shell.dart` |
| `feature/organizer-dashboard` | `screens/organizer_dashboard_screen.dart` |
| `feature/organizer-form` | `screens/event_form_screen.dart` |
| `feature/organizer-registrations` | `screens/registrations_screen.dart` |
| `feature/organizer-profile` | `screens/profile_screen.dart` |

Livrable : section « Améliorations et validation » de `docs/rapport_ia.md`.

## 3. Ensemble — fin

- [ ] `flutter analyze` sans erreur sur `main` après chaque merge
- [ ] Test complet sur appareil ou émulateur (les deux rôles, mode sombre, liens externes)
- [ ] Accord des responsables des 5 clubs pour la démo
- [ ] Répétition de la présentation orale : chacun explique ses écrans et répond sur l'autre partie
