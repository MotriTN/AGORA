# Rapport d'intégration de l'IA

**Projet :** Agora — binôme Mohamed Trigui et Asma Derbel
**Outil :** Claude (Anthropic), dans un projet Claude contenant `AGORA_DECISIONS.md` et `Description_du_projet.md`
**Date de génération :** 9 décembre 2026

## Déclaration de transparence

La première version du cahier des charges, du code source et des documents de `docs/` a été générée par Claude, à partir des décisions prises par le binôme (idée, clubs, rôles, écrans, répartition, thème, paquets). Le code a été produit **sans compilation** dans l'environnement de l'IA. Toute la validation (compilation, analyse, tests sur appareil, corrections, refactorisation) est faite par l'équipe et documentée ci-dessous.

---

## Cas 1 — Cahier des charges et architecture

### Prompt soumis
> Use the flutter-course-project skill. Build **Agora** exactly as specified in AGORA_DECISIONS.md, following Description_du_projet.md. Start with docs/cahier_des_charges.md, then the code, then rapport_ia.md, rapport_captures.md and TASKS.md (using the owner split in section 3). Deliver one zip.

### Contenu généré par l'IA (extrait)
```mermaid
graph LR
  Detail -->|push · Event| Reg[RegistrationScreen]
  Reg -.->|pop · Registration| Detail
  Dash[OrganizerDashboardScreen] -->|push · Event? null = création| Form[EventFormScreen]
  Form -.->|pop · Event| Dash
```
Plus les sections 1 à 5 du cahier (personas, exigences Must/Should/Could, modèles de données, diagrammes Mermaid).

### Améliorations et validation par l'équipe
*À remplir par l'équipe — ne décrire que ce qui a réellement été fait.*
- [ ] Vérifier que chaque fonctionnalité Must du cahier existe dans l'application finale
- [ ] Vérifier le rendu des diagrammes Mermaid sur GitHub
- [ ] Ajuster les personas et la problématique avec votre propre expérience de responsables de clubs
- [ ] Modifications effectuées :

---

## Cas 2 — État partagé réactif (`AppState`)

### Prompt soumis
Sous-tâche exécutée par l'IA à partir de la section 2 de `AGORA_DECISIONS.md` :
> State: `setState` + one `AppState extends ChangeNotifier` (events, favorites, registrations, role, theme mode) with `ListenableBuilder`.

### Contenu généré par l'IA (extrait de `lib/services/app_state.dart`)
```dart
/// Removes the event and returns its index so it can be restored (Undo).
int removeEvent(Event event) {
  final i = _events.indexWhere((e) => e.id == event.id);
  if (i != -1) _events.removeAt(i);
  _favoriteIds.remove(event.id);
  notifyListeners();
  return i;
}

void restoreEvent(Event event, int index) {
  _events.insert(index.clamp(0, _events.length), event);
  notifyListeners();
}
```

### Améliorations et validation par l'équipe
*À remplir par l'équipe.*
- [x] Bug confirmé : un événement favori supprimé puis restauré avec **Annuler** perdait son favori (`removeEvent` retirait l'id, `restoreEvent` ne le remettait pas). Correction : `removeEvent` ne touche plus aux favoris ; le getter `favorites` ne liste que les événements existants.
- [ ] Vérifier que `restoreEvent` avec un index `-1` ne plante pas
- [ ] Évaluer le choix d'une instance globale `appState` par rapport à un passage par constructeur ou `InheritedWidget`
- [ ] Modifications effectuées :

---

## Cas 3 — Gestes et retour immédiat sur la carte d'événement

### Prompt soumis
Sous-tâche exécutée par l'IA à partir de la section 3 de `AGORA_DECISIONS.md` :
> `EventsFeedScreen`: ListView.builder ⇄ GridView.builder toggle, category `Chip` filters, search `TextField`, double-tap to favorite (heart animation), long-press bottom sheet.

### Contenu généré par l'IA (extrait de `lib/widgets/event_card.dart`)
```dart
void _onDoubleTap() {
  final added = appState.toggleFavorite(widget.event.id);
  setState(() => _showHeart = true);
  Future.delayed(const Duration(milliseconds: 700), () {
    if (mounted) setState(() => _showHeart = false);
  });
  ...
}
...
child: InkWell(
  onTap: widget.onTap,
  onDoubleTap: _onDoubleTap,
  onLongPress: widget.onLongPress,
```

### Améliorations et validation par l'équipe
*À remplir par l'équipe.*
- [ ] Tester sur un vrai téléphone : le simple appui est retardé à cause de `onDoubleTap` (comportement normal d'`InkWell`) — est-ce acceptable ?
- [ ] Vérifier l'absence de débordement (overflow) des cartes en mode grille sur petit écran
- [ ] Remplacer éventuellement `Future.delayed` par un `AnimationController`
- [ ] Modifications effectuées :

---

## Cas 4 — Balayage pour supprimer avec confirmation et annulation

### Prompt soumis
Sous-tâche exécutée par l'IA à partir de la section 3 de `AGORA_DECISIONS.md` :
> `OrganizerDashboardScreen`: Club's events list, swipe to delete (`Dismissible`) + SnackBar **Annuler**, long-press menu (edit / duplicate / delete), confirmation dialog.

### Contenu généré par l'IA (extrait de `lib/screens/organizer_dashboard_screen.dart`)
```dart
Dismissible(
  key: ValueKey(e.id),
  direction: DismissDirection.endToStart,
  confirmDismiss: (_) => _confirmDelete(e),
  onDismissed: (_) => _delete(e),
  ...
)
```

### Améliorations et validation par l'équipe
*À remplir par l'équipe.*
- [ ] Vérifier le parcours complet : balayage → dialogue → suppression → **Annuler**
- [ ] Vérifier qu'un événement dupliqué puis supprimé n'affecte pas l'original
- [ ] Modifications effectuées :

---

## Cas 5 — Correction des erreurs de `flutter analyze` (Flutter 3.47+)

### Prompt soumis
Sortie complète de `flutter analyze` collée dans Claude : 27 problèmes, dont 24 notes `deprecated_member_use` (« 'package:flutter/material.dart' is deprecated… Use package:material_ui/material_ui.dart ») et 3 erreurs dans `test/widget_test.dart` (`uri_does_not_exist` pour `material_ui`, `creation_with_non_type` pour `MyApp`, `undefined_identifier` pour `Icons`).

### Contenu généré par l'IA
- Diagnostic : depuis Flutter 3.47, Material est publié à part dans le paquet `material_ui`. Le test généré par `flutter create` importait ce paquet, absent du `pubspec.yaml` de l'IA, et testait la classe `MyApp` du modèle par défaut.
- Corrections (branche `fix/analyze-material-ui`) : ajout de `material_ui: ^1.0.0` dans `pubspec.yaml` ; remplacement de `package:flutter/material.dart` par `package:material_ui/material_ui.dart` dans `lib/` (`package:flutter/widgets.dart` dans `club.dart`) ; suppression de `flutter_localizations`, car `GlobalMaterialLocalizations.delegates` vient désormais de `material_ui` ; nouveau `test/widget_test.dart` :
```dart
testWidgets('RoleSelectScreen shows both role buttons', (tester) async {
  await tester.pumpWidget(const MaterialApp(home: RoleSelectScreen()));
  expect(find.text('Je suis étudiant'), findsOneWidget);
  ...
});
```

### Améliorations et validation par l'équipe
*À remplir par l'équipe.*
- [ ] Relancer `flutter pub get`, `flutter analyze` (objectif : 0 problème) et `flutter test`
- [ ] Vérifier que les sélecteurs de date s'affichent bien en français
- [ ] Modifications effectuées :

---

## Cas 6 — Fonctionnalités IA dans l'application

### Prompt soumis
> I now remembered that the professor wants us to integrate some type of AI functionalities in the APP

Puis, en réponse aux questions de Claude : les quatre fonctionnalités proposées (rédiger avec l'IA, assistant, « Pour toi », scanner une affiche), avec Google Gemini, « do it fast ».

### Contenu généré par l'IA (extrait de `lib/services/ai_service.dart`)
```dart
return generate(
  system: 'Tu es l\'assistant de l\'application Agora, la vie associative de l\'ESCS. '
      'Réponds en français, en 2 à 5 phrases, uniquement à partir de la liste d\'événements ci-dessous. '
      'Cite les titres exacts entre guillemets. ... N\'invente jamais d\'événement, de date ou de lieu.\n\n'
      'Événements :\n$catalog',
  messages: history,
);
```
Choix proposés par l'IA : clé hors du dépôt (`env.json` + `--dart-define-from-file`), réponses limitées au catalogue pour éviter les hallucinations, repli sans clé (règles locales pour l'affiche, recommandations calculées sur l'appareil).

### Améliorations et validation par l'équipe
*À remplir par l'équipe.*
- [ ] Tester l'assistant avec des questions hors sujet : invente-t-il des événements ?
- [ ] Tester « Rédiger avec l'IA » : la description respecte-t-elle les notes, sans inventer de prix ou d'intervenants ?
- [ ] Scanner 2 ou 3 vraies affiches de clubs et noter les champs mal reconnus
- [ ] Vérifier que la clé n'apparaît nulle part dans l'historique Git
- [ ] Discuter la limite : clé embarquée dans l'APK et piste d'un serveur intermédiaire
- [ ] Modifications effectuées :

---

## Validation globale du code généré

Résultats réels obtenus par l'équipe le 9 décembre 2026 (appel Google Meet), sur le PC de Mohamed (Windows 10, Flutter ≥ 3.47).

| Vérification | Résultat |
|---|---|
| `flutter analyze` sur le premier code généré | **27 problèmes** : 24 notes de dépréciation (`package:flutter/material.dart` remplacé par `material_ui` depuis Flutter 3.47) et 3 erreurs dans le test par défaut. Le code généré ne connaissait pas cette évolution récente de Flutter. |
| `flutter analyze` après correction (PR #1 + #2) | **No issues found** |
| `flutter test` | **All tests passed** (2 tests) |
| Exécution sur émulateur Android 15 (x86_64) | Application lancée, parcours étudiant et organisateur testés |
| Assistant IA | Question « Je cherche un événement tech » : 4 événements tech cités, raccourcis corrects. Question hors sujet « what's the best club ? » (en anglais) : réponse en français, aucun événement inventé, alternatives proposées |
| Scan d'affiche | Image transférée sur l'émulateur avec `adb push`, puis lecture par OCR |
| Points du code modifiés après génération | voir ci-dessous |

### Problèmes réels rencontrés et corrigés

1. **API Material dépréciée (Flutter 3.47)** — détecté par `flutter analyze`. Migration vers `material_ui` et remplacement du test par défaut (cas 5).
2. **Permission Internet absente en release** — l'IA fonctionnait sur l'émulateur (manifest *debug*) mais aurait échoué dans l'APK final. L'équipe a ajouté `<uses-permission android:name="android.permission.INTERNET"/>` dans `android/app/src/main/AndroidManifest.xml`.
3. **Avertissement KGP (`share_plus`)** — Flutter signale que les plugins appliquant le Kotlin Gradle Plugin ne compileront plus dans une future version. Mise à jour de `share_plus` 11 → 13.3.1, qui prend en charge le Kotlin intégré.
4. **Installation bloquée (38 min) sur l'émulateur** — l'analyse du journal de l'émulateur (`emulator -avd … -no-snapshot-load`) a montré « not enough disk space » : le problème venait du disque du PC, pas de l'application. Après nettoyage, l'installation prend **3,2 s**.
5. **Clé API** — la clé Gemini est gardée dans `env.json`, exclu de Git, et passée par `--dart-define-from-file`. Limite identifiée : la clé reste extractible de l'APK (voir analyse critique).

### À compléter par l'équipe
- [ ] Captures d'écran de chaque écran (`docs/screenshots/`)
- [ ] Toute modification faite après le 9 décembre

## Analyse critique

*Points relevés pendant la session ; à reformuler avec vos propres mots avant le rendu.*

- **Ce que l'IA a bien fait :** passer en environ 2 h 10 de l'idée à un prototype fonctionnel (cahier des charges, 13 écrans, données, documentation) ; respecter les exigences du sujet point par point (tableau « Exigence → fichier » du README) ; proposer des choix prudents pour l'IA embarquée (réponses limitées au catalogue, clé hors du dépôt, mode dégradé sans clé).
- **Ce qu'elle a mal fait ou omis :** le code n'a pas pu être compilé dans l'environnement de l'IA ; il ignorait la migration `material_ui` de Flutter 3.47 ; il a oublié la permission Internet en release ; un bug logique est resté (un favori est perdu si on annule la suppression d'un événement, cas 2).
- **Ce que nous avons appris en corrigeant :** lire `flutter analyze` et distinguer erreurs et notes ; la différence entre manifest *debug* et *main* ; le fonctionnement d'`adb` (plusieurs appareils, `-s`, `push`) ; diagnostiquer un problème d'environnement (espace disque) plutôt que de soupçonner le code.
- **Limites de l'usage de l'IA :** tout code généré doit être compilé, testé et compris par l'équipe ; une clé API embarquée dans l'application peut être extraite, il faudrait un serveur intermédiaire en production ; l'assistant dépend du réseau et d'un service externe pendant la démo.
