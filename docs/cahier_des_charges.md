# Cahier des charges — Agora

**Binôme :** Mohamed Trigui et Asma Derbel
**Module :** Développement mobile (Flutter), projet de 3 semaines
**Version :** 1.0, 9 décembre 2026

---

## 1. Présentation générale

**Agora** est une application mobile Flutter qui centralise la vie associative étudiante de l'ESCS. Elle réunit dans une seule interface les clubs, leurs événements, les inscriptions et les favoris.

- **Domaine fonctionnel :** vie étudiante, gestion d'événements associatifs.
- **Clubs présentés (5) :** IEEE ESCS Student Branch, AIESEC in Thyna, Microsoft Tech Club, EPIK Leaders, Enactus.
- **Description technique :** application Flutter (Material 3) multi-écrans, deux rôles (Étudiant / Organisateur), état partagé réactif via `ChangeNotifier`, données locales chargées depuis des fichiers JSON (`assets/data/`), intégration des services de la plateforme (`url_launcher` pour mail, téléphone, Instagram, Google Maps et liens en ligne ; `share_plus` pour le partage).
- **Intelligence artificielle intégrée :** assistant conversationnel (Gemini) limité au catalogue d'événements, rédaction de descriptions assistée, lecture d'affiches par OCR sur l'appareil (ML Kit), recommandations « Pour toi » calculées localement.
- **Valeur ajoutée :** un seul point d'accès au lieu d'Instagram, de groupes Facebook et de Google Forms dispersés ; inscription en quelques secondes ; gestion directe des événements par les organisateurs.

**Choix par défaut :** données locales uniquement (aucun backend, aucune dépendance réseau pendant la démo), Material 3, thème clair et sombre, événements fictifs marqués « données de démonstration ». Les logos officiels des clubs ne sont pas utilisés : des visuels génériques aux couleurs des clubs les remplacent.

## 2. Problématique et solution proposée

### 2.1 Problématique
Les étudiants ratent des événements parce que l'information est éparpillée entre plusieurs réseaux sociaux. Les inscriptions passent par des formulaires externes, sans suivi pour l'étudiant ni vue d'ensemble pour l'organisateur.

### 2.2 Solution
Une application unique avec :
- côté **étudiant** : fil d'événements filtrable, annuaire des clubs, fiche détaillée, inscription par formulaire, favoris ;
- côté **organisateur** : tableau de bord du club, création, modification, duplication et suppression d'événements, liste des inscrits.

### 2.3 Architecture technique

```
lib/
  main.dart                 # MaterialApp, thèmes, ThemeMode, localisation FR
  models/                   # Club, Event, Registration, UserRole (fromJson / copyWith)
  services/
    app_state.dart          # AppState extends ChangeNotifier (état partagé)
    data_service.dart       # chargement des JSON (rootBundle)
    launcher_service.dart   # url_launcher + share_plus
  theme/app_theme.dart      # « Agora theme » clair / sombre
  utils/format.dart         # formatage des dates en français
  widgets/                  # EventCard, ClubCard, EmptyState, InfoRow, CategoryBadge
  screens/                  # un fichier par écran
assets/
  data/clubs.json, events.json
  images/                   # visuels générés (logos, couvertures, catégories)
```

| Aspect | Choix |
|---|---|
| Gestion d'état | `setState` pour l'état local des écrans + un `AppState extends ChangeNotifier` (événements, favoris, inscriptions, rôle, thème) écouté par `ListenableBuilder` |
| Navigation | `Navigator.push` / `MaterialPageRoute` avec modèles passés en argument du constructeur ; `Navigator.pop(context, résultat)` attendu par `await` |
| Paquets | `material_ui` (Material, Flutter ≥ 3.47), `url_launcher`, `share_plus`, `http` (API Gemini), `image_picker` + `google_mlkit_text_recognition` (scan d'affiche). Ni go_router ni paquet de gestion d'état. |
| IA | `services/ai_service.dart` (Gemini, clé fournie par `--dart-define-from-file=env.json`, hors dépôt), `services/poster_scan_service.dart` (OCR sur l'appareil), `services/recommendation_service.dart` (recommandations locales) |
| Données | `assets/data/clubs.json` (5 clubs) et `events.json` (12 événements) ; modifications conservées en mémoire pendant la session |

## 3. Utilisateurs cibles

| Persona | Profil | Besoins | Contexte d'usage |
|---|---|---|---|
| **Yasmine, 20 ans** | Étudiante en L2, curieuse, peu de temps | Voir rapidement ce qui se passe cette semaine, s'inscrire sans formulaire externe, garder ses événements favoris | Sur son téléphone entre deux cours, souvent d'une seule main |
| **Karim, 22 ans** | Président d'un club | Publier un événement en 2 minutes, corriger une date, voir qui est inscrit | Pendant la préparation d'un événement, parfois sur tablette |
| **Sami, 19 ans** | Nouvel étudiant en L1 | Découvrir les clubs, les contacter (mail, téléphone, Instagram) | Pendant les premières semaines de l'année |

## 4. Exigences fonctionnelles

### 4.1 Fonctionnalités hiérarchisées

| ID | Fonctionnalité | Priorité | Rôle |
|---|---|---|---|
| F1 | Choix du rôle au lancement (Étudiant / Organisateur) | Must | Tous |
| F2 | Fil d'événements : liste ⇄ grille, recherche texte, filtres par catégorie | Must | Tous |
| F3 | Fiche événement : image, badge, date, lieu, capacité, description, tags | Must | Tous |
| F4 | Inscription par formulaire validé, résultat renvoyé à la fiche | Must | Étudiant |
| F5 | Annuaire des clubs + fiche club avec contact (mail, téléphone, Instagram) | Must | Tous |
| F6 | Favoris : double appui sur une carte (animation cœur), écran Favoris | Must | Étudiant |
| F7 | Tableau de bord organisateur : événements du club, statistiques | Must | Organisateur |
| F8 | Créer / modifier un événement (date, heure, format présentiel / en ligne) | Must | Organisateur |
| F9 | Supprimer par balayage avec confirmation et bouton **Annuler** | Must | Organisateur |
| F10 | Ouvrir le lieu dans Google Maps, partager un événement | Should | Tous |
| F11 | Appui prolongé : menu contextuel (feuille du bas) | Should | Tous |
| F12 | Profil : changement de rôle, mode sombre, à propos | Should | Tous |
| F13 | Dupliquer un événement | Could | Organisateur |
| F14 | Liste des inscrits d'un événement | Could | Organisateur |
| F15 | Mise en page adaptée aux grands écrans (NavigationRail, grille élargie) | Could | Tous |
| F16 | Assistant Agora : questions en français, réponses à partir des événements, raccourcis vers les fiches | Should | Tous |
| F17 | Rédiger la description d'un événement avec l'IA | Should | Organisateur |
| F18 | Scanner une affiche pour pré-remplir le formulaire | Could | Organisateur |
| F19 | Recommandations « Pour toi » d'après favoris et inscriptions | Should | Étudiant |

### 4.2 Modèles de données

**Club**

| Champ | Type |
|---|---|
| id | `String` |
| name, shortName | `String` |
| description, category | `String` |
| logoAsset, coverAsset | `String` (chemin d'asset) |
| email, phone, instagramUrl | `String` |
| colorHex | `String` (ex. `#00629B`) |

**Event**

| Champ | Type |
|---|---|
| id, clubId | `String` |
| title, description | `String` |
| category | `EventCategory` (tech, culture, sport, humanitaire, carriere) |
| dateTime | `DateTime` |
| venueName, venueQuery | `String` (venueQuery sert à la recherche Maps) |
| isOnline | `bool` |
| onlineUrl | `String?` |
| capacity | `int` |
| imageAsset | `String` |
| tags | `List<String>` |

**Registration**

| Champ | Type |
|---|---|
| id, eventId | `String` |
| fullName, email, studyLevel | `String` |
| participationType | `ParticipationType` (participant, benevole) |
| consent | `bool` |
| createdAt | `DateTime` |

**UserRole** : `enum { student, organizer }`

### 4.3 Interactions

| Interaction | Widget / callback | Retour immédiat |
|---|---|---|
| Appui simple sur une carte | `InkWell.onTap` | Effet d'encre, ouverture de la fiche |
| Double appui sur une carte | `InkWell.onDoubleTap` | Animation cœur + mise à jour des favoris |
| Appui prolongé | `onLongPress` | Feuille du bas (actions) |
| Balayage gauche (organisateur) | `Dismissible` | Dialogue de confirmation, SnackBar **Annuler** |
| Recherche | `TextField.onChanged` | Liste filtrée en direct |
| Filtre catégorie | `ChoiceChip.onSelected` | Liste filtrée |
| Bascule liste / grille | `IconButton.onPressed` | Changement de mise en page |
| Mode sombre | `SwitchListTile.onChanged` | Thème appliqué à toute l'application |
| Formulaires | `TextFormField` + validateurs, `Radio`, `Checkbox` | Messages d'erreur sous les champs |

## 5. Structure de l'application et navigation

### 5.1 Diagramme structurel (hiérarchie des écrans et widgets)

```mermaid
graph TD
  App[AgoraApp<br/>MaterialApp + ListenableBuilder] --> Role[RoleSelectScreen]
  Role --> Shell[HomeShell<br/>NavigationBar / NavigationRail]
  Shell -->|Étudiant| Feed[EventsFeedScreen]
  Shell -->|Étudiant| Clubs[ClubsScreen]
  Shell -->|Étudiant| Fav[FavoritesScreen]
  Shell -->|Organisateur| Dash[OrganizerDashboardScreen]
  Shell -->|Organisateur| Feed
  Shell --> Profile[ProfileScreen]
  Feed --> ForYou[ForYouSection]
  Feed --> EventCard[EventCard]
  Clubs --> ClubCard[ClubCard]
  Fav --> EmptyState[EmptyState]
  EventCard --> Badge[CategoryBadge]
  Detail[EventDetailScreen] --> InfoRow[InfoRow]
  State[(AppState<br/>ChangeNotifier)] -.écouté par.-> Feed
  State -.-> Fav
  State -.-> Dash
  State -.-> Detail
  State -.-> Profile
  State -.-> App
```

### 5.2 Schéma de navigation et flux de données

```mermaid
graph LR
  Role[RoleSelectScreen] -->|pushReplacement| Shell[HomeShell]
  Feed[EventsFeedScreen] -->|push · Event| Detail[EventDetailScreen]
  Fav[FavoritesScreen] -->|push · Event| Detail
  Feed -->|push| Assist[AssistantScreen]
  Assist -->|push · Event| Detail
  Clubs[ClubsScreen] -->|push · Club| ClubD[ClubDetailScreen]
  ClubD -->|push · Event| Detail
  Detail -->|push · Club| ClubD
  Detail -->|push · Event| Reg[RegistrationScreen]
  Reg -.->|pop · Registration| Detail
  Dash[OrganizerDashboardScreen] -->|push · Event? null = création| Form[EventFormScreen]
  Form -.->|pop · Event| Dash
  Dash -->|push · Event| Regs[RegistrationsScreen]
  Detail -->|push · Event| Regs
  Profile[ProfileScreen] -->|pushAndRemoveUntil| Role
```

- Les flèches pleines portent le modèle passé au constructeur de l'écran cible.
- Les flèches pointillées portent la valeur renvoyée par `Navigator.pop` et récupérée avec `await` : `RegistrationScreen` renvoie une `Registration` que `EventDetailScreen` enregistre dans `AppState` ; `EventFormScreen` renvoie un `Event` que le tableau de bord ajoute ou remplace.

### 5.3 Services de la plateforme

| Action | Service | URI |
|---|---|---|
| Écrire au club | `url_launcher` | `mailto:` |
| Appeler le club | `url_launcher` | `tel:` |
| Instagram, lien en ligne | `url_launcher` | `https://` (application externe) |
| Itinéraire vers le lieu | `url_launcher` | `https://www.google.com/maps/search/?api=1&query=…` |
| Partager un événement | `share_plus` | feuille de partage du système |
| Assistant, rédaction, structuration d'affiche | `http` → API Gemini | `https://generativelanguage.googleapis.com/v1beta/models/…:generateContent` |
| Photo d'affiche + OCR | `image_picker` + ML Kit | caméra / galerie, traitement sur l'appareil |
