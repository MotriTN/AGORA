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
- [ ] Tester : supprimer un événement favori puis **Annuler** — le favori est-il perdu ? (`removeEvent` retire l'id des favoris et `restoreEvent` ne le remet pas) — corriger si besoin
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

## Validation globale du code généré

*À remplir par l'équipe avec les résultats réels.*

| Vérification | Résultat |
|---|---|
| `flutter analyze` (nombre d'erreurs / avertissements avant et après corrections) | |
| `flutter run` sur Android (modèle, version) | |
| Liens externes testés (mail, téléphone, Instagram, Maps, partage) | |
| Mode sombre, tablette / grand écran | |
| Points du code modifiés, restructurés ou réécrits | |

**Points à surveiller lors de la première compilation** (signalés par l'IA, car le code n'a pas été compilé) :
- les API récentes `RadioGroup` et `DropdownButtonFormField.initialValue` exigent Flutter 3.35 ou plus ;
- l'API `SharePlus.instance.share(ShareParams(...))` correspond à `share_plus` 11 ;
- d'éventuels avertissements de dépréciation sur `AppBarTheme` / `InputDecorationTheme` selon la version de Flutter.

## Analyse critique (à rédiger par l'équipe)

- Ce que l'IA a bien fait :
- Ce qu'elle a mal fait ou omis :
- Ce que vous avez appris en corrigeant :
- Limites de l'usage de l'IA pour ce projet :
