# Notes pour la présentation orale — Agora

Binôme : **Mohamed Trigui** et **Asma Derbel** (G4). Durée visée : 5 à 7 minutes, puis questions.

## 1. Motivation (Mohamed, 1 min)
- Nous animons tous les deux des clubs à l'ESCS. Les événements sont dispersés entre Instagram, groupes Facebook et bouche-à-oreille ; les inscriptions passent par des Google Forms.
- Agora réunit clubs, événements, inscriptions et favoris dans une seule application, avec un espace organisateur.

## 2. Démonstration (Asma puis Mohamed, 3 min)
1. **Asma, côté étudiant :** fil (liste ⇄ grille, recherche, filtres), double appui = favori, appui long = menu, fiche événement (Maps, partage), inscription validée, favoris, **Pour toi**, **assistant IA**.
2. **Mohamed, côté organisateur :** tableau de bord, balayage pour supprimer + **Annuler**, création avec **Rédiger avec l'IA** et **Scanner une affiche**, liste des inscrits, mode sombre.

## 3. Répartition et méthode (1 min)
- Asma : écrans étudiant (6). Mohamed : écrans organisateur + structure (5). Ensemble : modèles, état, thème, données, choix IA.
- Deux séances de révision en binôme la semaine précédente, puis réalisation en appel Google Meet le 9 décembre (environ 2 h 10 de l'idée au prototype).
- Git : branches et Pull Requests relues ; IA déclarée dans le rapport.

## 4. Questions probables et réponses courtes

| Question | Réponse |
|---|---|
| StatelessWidget ou StatefulWidget ? | Stateless quand l'écran ne fait qu'afficher (ClubCard, RoleSelectScreen). Stateful quand il garde un état qui change (formulaire, filtres du fil, animation du cœur). |
| Comment l'état est-il partagé ? | `AppState extends ChangeNotifier` : chaque modification appelle `notifyListeners()`, et les écrans se reconstruisent via `ListenableBuilder`. `setState` pour l'état local. |
| Comment passer des données entre écrans ? | Par le constructeur : `EventDetailScreen(event: e)` dans `Navigator.push`. Retour avec `Navigator.pop(context, registration)` récupéré par `await`. |
| Quels gestes ? | `InkWell` : `onTap`, `onDoubleTap` (favori + animation), `onLongPress` (feuille du bas) ; `Dismissible` pour le balayage, avec SnackBar **Annuler**. |
| Pourquoi `ListView.builder` ? | Il ne construit que les éléments visibles : performant pour les longues listes. |
| Quels services de la plateforme ? | `url_launcher` (mailto, tel, Instagram, Google Maps), `share_plus` (partage), `image_picker` (caméra/galerie). |
| Comment fonctionne l'assistant IA ? | L'application envoie la question et la liste des événements à Gemini, avec une consigne : répondre uniquement à partir de cette liste, sans rien inventer. |
| « Pour toi » utilise-t-il l'IA en ligne ? | Non : recommandation par contenu calculée sur le téléphone (catégories, clubs et tags des favoris et inscriptions). Fonctionne hors ligne. |
| La clé API est-elle sécurisée ? | Elle n'est pas dans Git (`env.json`), mais elle est incluse dans l'APK et peut être extraite. En production, un serveur intermédiaire garderait la clé. |
| Qu'avez-vous corrigé dans le code de l'IA ? | Migration `material_ui` (27 problèmes d'analyse), permission Internet en release, mise à jour de `share_plus` (KGP), diagnostic de l'émulateur (disque plein), bug du favori perdu après **Annuler**. |
| Pourquoi Flutter 3.47+ ? | Material est désormais un paquet séparé (`material_ui`) ; c'est la version installée sur nos postes. |

## 5. Avant l'oral
- [ ] Accord des 5 clubs pour les montrer
- [ ] Application installée sur un téléphone, avec la clé, en mode avion désactivé
- [ ] Une affiche imprimée pour la démonstration du scan
- [ ] Chacun relit les fichiers de l'autre
