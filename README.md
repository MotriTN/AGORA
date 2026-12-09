<div align="center">

<img src="docs/banner.png" alt="Agora : la vie associative de l'ESCS, enfin au même endroit" width="100%" />

# Agora

**Clubs · Événements · Inscriptions · Favoris · Assistant IA**

<br />

![Flutter](https://img.shields.io/badge/Flutter-3.47+-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.9+-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Material 3](https://img.shields.io/badge/Material_3-material__ui-757575?style=for-the-badge&logo=materialdesign&logoColor=white)
![Gemini](https://img.shields.io/badge/IA-Google_Gemini-8E75B2?style=for-the-badge&logo=googlegemini&logoColor=white)
![ML Kit](https://img.shields.io/badge/OCR-ML_Kit-4285F4?style=for-the-badge&logo=google&logoColor=white)
![Android](https://img.shields.io/badge/Android-15-3DDC84?style=for-the-badge&logo=android&logoColor=white)

![flutter analyze](https://img.shields.io/badge/flutter_analyze-0_issue-success?style=flat-square)
![tests](https://img.shields.io/badge/tests-passing-success?style=flat-square)
![écrans](https://img.shields.io/badge/écrans-13-B5543A?style=flat-square)
![MVP](https://img.shields.io/badge/MVP-1_h-6B7F3A?style=flat-square)
![IA](https://img.shields.io/badge/app_complète_avec_IA-2_h_10-C9A227?style=flat-square)

**Projet Flutter du module Développement mobile · ESC Sfax · 2026–2027**
<br />
Réalisé ensemble par **Mohamed Trigui** et **Asma Derbel**

[Captures](#-captures-décran) · [Fonctionnalités](#-fonctionnalités) · [IA](#-lintelligence-artificielle-dans-agora) · [Architecture](#-architecture) · [Démarrer](#-démarrer-en-2-minutes) · [Livrables](#-livrables) · [Feuille de route](#-feuille-de-route)

</div>

<br />

<div align="center">

| 📱 **13 écrans** | 🤖 **4 fonctions d'IA** | 🧭 **2 rôles** | 🏛️ **5 clubs** | ⚡ **MVP en 1 h** |
|:---:|:---:|:---:|:---:|:---:|
| étudiant et organisateur | Gemini + ML Kit + local | un seul compte, bascule au profil | 12 événements de démo | app complète avec IA en 2 h 10 |

</div>

---

## 💡 Le problème, la solution

Les événements des clubs de l'ESCS sont **éparpillés** entre Instagram, les groupes Facebook et le bouche-à-oreille, et les inscriptions passent par des Google Forms sans suivi.

**Agora** réunit tout dans une seule application, avec **deux rôles** :

| 🎓 Étudiant | 📣 Organisateur |
|---|---|
| Découvre les événements de 5 clubs, cherche, filtre, s'inscrit en quelques secondes et garde ses favoris | Publie, modifie, duplique et supprime les événements de son club, et voit qui est inscrit |
| Reçoit des recommandations **Pour toi** et pose ses questions à l'**assistant IA** | Rédige ses descriptions **avec l'IA** et pré-remplit un événement en **scannant une affiche** |

Clubs présentés : **IEEE ESCS Student Branch · AIESEC in Thyna · Microsoft Tech Club · EPIK Leaders · Enactus** (données de démonstration, visuels génériques aux couleurs des clubs).

---

## 📸 Captures d'écran

<div align="center">

| Accueil | Fil d'événements | Pour toi (IA locale) | Assistant (Gemini) |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/role_select.png" width="190" /> | <img src="docs/screenshots/events_feed_list.png" width="190" /> | <img src="docs/screenshots/for_you.png" width="190" /> | <img src="docs/screenshots/assistant.png" width="190" /> |
| **Grille + filtre** | **Appui prolongé** | **Fiche événement** | **Inscription validée** |
| <img src="docs/screenshots/events_feed_grid.png" width="190" /> | <img src="docs/screenshots/events_feed_bottom_sheet.png" width="190" /> | <img src="docs/screenshots/event_detail.png" width="190" /> | <img src="docs/screenshots/registration_form.png" width="190" /> |
| **Clubs** | **Fiche club** | **Favoris** | **Rédiger avec l'IA** |
| <img src="docs/screenshots/clubs.png" width="190" /> | <img src="docs/screenshots/club_detail.png" width="190" /> | <img src="docs/screenshots/favorites.png" width="190" /> | <img src="docs/screenshots/event_form_ai.png" width="190" /> |
| **Tableau de bord** | **Suppression + Annuler** | **Inscrits** | **Mode sombre** |
| <img src="docs/screenshots/organizer_dashboard.png" width="190" /> | <img src="docs/screenshots/organizer_delete_dialog.png" width="190" /> | <img src="docs/screenshots/registrations.png" width="190" /> | <img src="docs/screenshots/profile_dark.png" width="190" /> |

</div>

---

## ✨ Fonctionnalités

<table>
<tr>
<td width="50%" valign="top">

### 🎓 Côté étudiant
- 🔎 **Fil d'événements** : recherche en direct, filtres par catégorie, bascule **liste ⇄ grille** adaptative
- ❤️ **Double appui** sur une carte : favori avec animation de cœur
- 📋 **Appui prolongé** : menu (détails, favori, partage, Maps)
- 🗺️ **Fiche événement** : itinéraire Google Maps, partage, jauge de places
- ✍️ **Inscription** : formulaire validé, Radio participant / bénévole, consentement
- 🏛️ **Annuaire des clubs** : contact par e-mail, téléphone, Instagram

</td>
<td width="50%" valign="top">

### 📣 Côté organisateur
- 📊 **Tableau de bord** : statistiques du club et ses événements
- 👆 **Balayage** pour supprimer, avec confirmation et **Annuler**
- 🧩 **Appui prolongé** : modifier, dupliquer, voir les inscrits
- 🗓️ **Formulaire** : date et heure en français, présentiel ou en ligne
- 👥 **Liste des inscrits** avec un bouton pour leur écrire
- 🌙 **Mode sombre** et changement de rôle depuis le profil

</td>
</tr>
</table>

---

## 🤖 L'intelligence artificielle dans Agora

| | Fonctionnalité | Comment ça marche | Hors ligne |
|:---:|---|---|:---:|
| ✨ | **Assistant Agora** | La question et la liste des événements sont envoyées à **Gemini**, avec la consigne de ne rien inventer. Les événements cités deviennent des raccourcis. | ❌ |
| 📝 | **Rédiger avec l'IA** | Titre, catégorie, date et mots-clés → un paragraphe de description en français, annulable. | ❌ |
| 📷 | **Scanner une affiche** | Photo (`image_picker`) → texte lu **sur le téléphone** (ML Kit) → champs remplis par Gemini, ou par des règles locales sans clé. | ✅ OCR |
| 🎯 | **Pour toi** | Score calculé sur le téléphone à partir des catégories, clubs et tags des favoris et inscriptions, avec la raison affichée. | ✅ |

> 🔐 **Clé API.** La clé Gemini n'est jamais dans Git : elle est lue depuis `env.json` (ignoré) avec `--dart-define-from-file`. Limite assumée : une clé incluse dans un APK peut être extraite ; en production, un serveur intermédiaire la garderait.

---

## 🧱 Architecture

```mermaid
graph TD
  main["main()<br/>charge les JSON"] --> App["AgoraApp<br/>ListenableBuilder + MaterialApp"]
  App --> Role[RoleSelectScreen]
  Role -->|pushReplacement| Shell["HomeShell<br/>onglets selon le rôle"]
  Shell --> Feed[EventsFeedScreen]
  Shell --> Clubs[ClubsScreen]
  Shell --> Fav[FavoritesScreen]
  Shell --> Dash[OrganizerDashboardScreen]
  Shell --> Profile[ProfileScreen]
  State[("AppState<br/>ChangeNotifier")] -.notifyListeners.-> Feed
  State -.-> Fav
  State -.-> Dash
  State -.-> App
  classDef state fill:#B5543A,stroke:#7a3523,color:#fff
  classDef root fill:#1F2328,stroke:#1F2328,color:#fff
  classDef screen fill:#F7F3EE,stroke:#B5543A,color:#1F2328
  class State state
  class main,App root
  class Role,Shell,Feed,Clubs,Fav,Dash,Profile screen
```

### 🧭 Navigation et passage de données

```mermaid
graph LR
  Feed[Fil] -->|push · Event| Detail[Fiche événement]
  Feed -->|push| Assist[Assistant IA]
  Clubs -->|push · Club| ClubD[Fiche club]
  Detail -->|push · Event| Reg[Inscription]
  Reg -.->|pop · Registration| Detail
  Dash[Tableau de bord] -->|push · Event?| Form[Formulaire]
  Form -.->|pop · Event| Dash
  classDef ai fill:#8E75B2,stroke:#5b4a7a,color:#fff
  classDef form fill:#6B7F3A,stroke:#46552a,color:#fff
  class Assist ai
  class Reg,Form form
```

Les modèles voyagent **par constructeur** (`EventDetailScreen(event: e)`) ; les résultats reviennent avec `Navigator.pop(context, résultat)` attendu par `await`.

<details>
<summary><b>📁 Structure du code</b></summary>

```text
lib/
├── main.dart                 # MaterialApp, thèmes clair/sombre, localisation FR
├── models/                   # Club, Event (+ EventCategory), Registration, UserRole
├── screens/                  # 12 écrans + HomeShell
├── widgets/                  # EventCard, ClubCard, CategoryBadge, InfoRow, EmptyState, ForYouSection
├── services/
│   ├── app_state.dart        # état partagé (ChangeNotifier)
│   ├── data_service.dart     # lecture des JSON
│   ├── launcher_service.dart # url_launcher + share_plus
│   ├── ai_service.dart       # Gemini (REST)
│   ├── poster_scan_service.dart     # image_picker + ML Kit
│   └── recommendation_service.dart  # « Pour toi »
├── theme/app_theme.dart      # « Agora theme » : terracotta, olive, or, marbre
└── utils/format.dart         # dates en français
assets/
├── data/                     # clubs.json (5), events.json (12)
└── images/                   # visuels générés
```
</details>

<details>
<summary><b>✅ Exigences du sujet → fichiers</b></summary>

| Exigence | Où la voir |
|---|---|
| StatelessWidget / StatefulWidget | `clubs_screen.dart` / `events_feed_screen.dart`, `event_card.dart` |
| Row, Column, Stack, Padding, Container | `event_card.dart` (image + badge + cœur), `club_detail_screen.dart` |
| TextField, Radio, Checkbox, boutons | `registration_screen.dart`, `event_form_screen.dart` |
| onPressed / onChanged / onTap | partout (boutons, champs, chips, ListTile) |
| Gestes : appui, double appui, appui long, balayage | `event_card.dart`, `organizer_dashboard_screen.dart` (`Dismissible`) |
| Image.asset, icônes, thème | `assets/images/`, `theme/app_theme.dart`, mode sombre |
| ListView / GridView | `events_feed_screen.dart` (`.builder`, bascule), `clubs_screen.dart` |
| Navigator.push / pop avec modèles | `event_detail_screen.dart` ⇄ `registration_screen.dart`, `event_form_screen.dart` |
| API de l'appareil | `launcher_service.dart` (mailto, tel, Instagram, Maps, partage), `poster_scan_service.dart` |
| UX responsive | `LayoutBuilder` (NavigationRail ≥ 840 px, grille 2 à 6 colonnes), états vides, dialogues, SnackBars |
</details>

---

## 🧰 Stack technique

| Domaine | Choix |
|---|---|
| Framework | Flutter ≥ 3.47, Material 3 via `material_ui` |
| État | `setState` (local) + `AppState extends ChangeNotifier` écouté par `ListenableBuilder` |
| Navigation | `Navigator.push` / `pop` + `MaterialPageRoute`, modèles passés par constructeur |
| Plateforme | `url_launcher`, `share_plus`, `image_picker` |
| IA | `http` → Gemini (`gemini-3.5-flash-lite`), `google_mlkit_text_recognition` |
| Données | JSON locaux (`assets/data`), aucune dépendance réseau hors IA |
| Qualité | `flutter analyze` : 0 problème · `flutter test` : OK · captures automatisées (`integration_test`) |

---

## 🚀 Démarrer en 2 minutes

```bash
git clone https://github.com/MotriTN/AGORA.git
cd AGORA
flutter pub get
```

**Activer l'IA (facultatif)** : créez une clé gratuite sur [Google AI Studio](https://aistudio.google.com/app/apikey), puis :

<table>
<tr><th>🪟 Windows (cmd)</th><th>🍎 macOS / 🐧 Linux</th></tr>
<tr><td>

```bat
copy env.example.json env.json
notepad env.json
flutter run --dart-define-from-file=env.json
```

</td><td>

```bash
cp env.example.json env.json
nano env.json
flutter run --dart-define-from-file=env.json
```

</td></tr>
</table>

Collez la clé dans `env.json` : ce fichier est ignoré par Git.

Sans clé, l'application fonctionne entièrement : **Pour toi** et l'OCR restent actifs, et les écrans IA affichent un message clair.

<details>
<summary><b>📸 Regénérer les 17 captures automatiquement</b></summary>

L'application se pilote seule et enregistre chaque écran dans `docs/screenshots/`. Sous Windows, émulateur ouvert : double-cliquer sur `capture_screenshots.bat`, ou :

```bash
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/screenshots_test.dart -d emulator-5554 --dart-define-from-file=env.json
```
</details>

<details>
<summary><b>⚙️ Notes de build Android / iOS</b></summary>

- **Android** : la permission `INTERNET` est déclarée dans `android/app/src/main/AndroidManifest.xml` (nécessaire pour l'IA en release).
- **iOS** : ajouter `NSCameraUsageDescription` et `NSPhotoLibraryUsageDescription` dans `ios/Runner/Info.plist`, cible iOS 15.5 minimum (ML Kit).
- **Kotlin** : `share_plus` 13.3.1 prend en charge le Kotlin intégré de Flutter (`android.builtInKotlin=true`).
</details>

---

## 📚 Livrables

| Document | Contenu |
|---|---|
| 📄 [Cahier des charges](docs/cahier_des_charges.md) | Problématique, personas, exigences Must / Should / Could, modèles, diagrammes de navigation |
| 🤖 [Rapport d'intégration de l'IA](docs/rapport_ia.md) | 6 cas : prompt, contenu généré, améliorations et validation, analyse critique |
| 🖼️ [Rapport de captures](docs/rapport_captures.md) | Chaque écran avec sa description |
| ⏱️ [Journal de développement](docs/journal_developpement.md) | MVP en 1 h, application complète avec l'IA en 2 h 10 |
| 🎤 [Notes pour l'oral](docs/presentation_orale.md) | Démo, méthode, questions probables |
| 📘 [Mini-livre de révision](docs/Mini_Livre_Revision_Agora.pdf) | 23 pages pour expliquer chaque fichier du code |

---

## 🔭 Feuille de route

- [x] MVP : fil, clubs, fiches, inscription, favoris, tableau de bord organisateur
- [x] Quatre fonctions d'IA : assistant, rédaction, scan d'affiche, recommandations
- [x] Mode sombre, interface responsive, captures automatisées
- [ ] Sauvegarde locale des favoris et inscriptions (`shared_preferences`)
- [ ] Back-end et comptes (Firebase) pour partager les données entre téléphones
- [ ] Serveur intermédiaire pour protéger la clé Gemini
- [ ] Notifications de rappel avant un événement

---

## 🤝 L'équipe

<div align="center">

| <a href="https://github.com/MotriTN"><img src="https://github.com/MotriTN.png" width="100" alt="Mohamed Trigui" /></a> | <a href="https://github.com/asmaaaderbel2005"><img src="https://github.com/asmaaaderbel2005.png" width="100" alt="Asma Derbel" /></a> |
|:---:|:---:|
| **Mohamed Trigui**<br /><sub>[@MotriTN](https://github.com/MotriTN)</sub> | **Asma Derbel**<br /><sub>[@asmaaaderbel2005](https://github.com/asmaaaderbel2005)</sub> |

Tout le projet a été réalisé **ensemble**, en appel Google Meet : idée, conception, code, tests, captures et rapport.

</div>

> **Transparence IA.** La première version du code et des documents a été générée avec l'assistance de Claude (Anthropic), puis compilée, analysée, testée sur émulateur et corrigée par l'équipe. Le détail figure dans le [rapport d'intégration de l'IA](docs/rapport_ia.md).

<div align="center">
<br />
<sub>Fait avec ❤️ et Flutter à Sfax · Projet académique · Données de démonstration : merci aux clubs de l'ESCS</sub>
<br />
<sub><a href="#agora">⬆ Retour en haut</a></sub>
</div>
