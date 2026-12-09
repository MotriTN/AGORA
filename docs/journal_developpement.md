# Journal de développement — Agora

Projet réalisé par Mohamed Trigui et Asma Derbel (groupe G4), le 9 décembre 2026, en appel Google Meet, avec l'assistance de Claude (Anthropic). Durée totale : **environ 2 h 10**, de l'idée au prototype avec IA.

| Heure | Étape |
|---|---|
| Semaine précédente | Deux séances de révision du module Développement mobile en binôme (widgets, état, navigation, gestes) |
| ~21:00 | Choix de l'idée (vie associative de l'ESCS, 5 clubs), des rôles, des écrans et de la répartition → `AGORA_DECISIONS.md` |
| 21:32 | Lancement de la génération : cahier des charges, puis code Flutter (11 écrans), données, visuels, rapports |
| 21:42 | Premier commit sur GitHub (`first codes`) |
| 21:52 | `flutter analyze` : 27 problèmes → PR #1 (migration `material_ui`, nouveau test) |
| 22:00 | Premier lancement sur émulateur, test des deux rôles |
| 22:11 | Décision d'intégrer l'IA dans l'application (assistant, rédaction, scan d'affiche, recommandations) |
| 22:25 | PR #2 : fonctionnalités IA avec Google Gemini ; création de la clé API |
| 22:36 | Ajout de la permission Internet (build release) |
| 22:40 | Avertissement KGP (`share_plus`) et installation lente → mise à jour de `share_plus`, diagnostic de l'émulateur |
| 22:52 | Cause trouvée : disque du PC plein ; nettoyage |
| 23:00 | Installation en 3,2 s, `flutter analyze` : 0 problème, `flutter test` : OK |
| 23:04 | Test de l'assistant IA |
| 23:10 | Test du scan d'affiche (image transférée avec `adb push`) |

## Répartition

- **Asma Derbel :** côté étudiant (fil, clubs, fiche événement, inscription, favoris), captures d'écran.
- **Mohamed Trigui :** côté organisateur et structure de l'application (accueil, navigation, tableau de bord, formulaire, profil), dépôt GitHub, tests sur émulateur, rapport IA.
- **Ensemble :** idée, cahier des charges, revue des Pull Requests, choix des fonctionnalités IA.
