# Rapport de présentation — captures d'écran

Application **Agora**, binôme Mohamed Trigui et Asma Derbel.
Captures à placer dans `docs/screenshots/` (nom de fichier indiqué sous chaque titre). Prévoir au moins une capture en mode sombre.

---

## 1. Accueil — choix du rôle
![](screenshots/role_select.png)
Écran d'accueil (StatelessWidget). L'utilisateur choisit **Étudiant** (ElevatedButton) ou **Organisateur** (TextButton). Le rôle est stocké dans `AppState` et détermine les onglets affichés.

## 2. Fil d'événements (liste)
![](screenshots/events_feed_list.png)
Liste des événements triés par date (`ListView.builder`). Recherche en direct (TextField) et filtres par catégorie (ChoiceChip). Double appui sur une carte : ajout aux favoris avec animation de cœur.

## 3. Fil d'événements (grille) et menu contextuel
![](screenshots/events_feed_grid.png)
![](screenshots/events_feed_bottom_sheet.png)
Le bouton de l'AppBar bascule en `GridView.builder`, dont le nombre de colonnes s'adapte à la largeur. Un appui long ouvre une feuille du bas : détails, favoris, partage, Maps.

## 4. Annuaire des clubs
![](screenshots/clubs.png)
Grille des 5 clubs (`GridView.builder` de `ClubCard`) avec le nombre d'événements de chacun. Un appui ouvre la fiche du club (le modèle `Club` est passé au constructeur).

## 5. Fiche club
![](screenshots/club_detail.png)
En-tête en `Stack` (couverture, dégradé, logo, nom). Boutons de contact par e-mail, téléphone et Instagram via `url_launcher`, puis la liste des événements du club.

## 6. Fiche événement
![](screenshots/event_detail.png)
Image avec badge de catégorie et date superposés (`Stack`). Informations, jauge de remplissage, bouton **Itinéraire** (Google Maps), partage (`share_plus`), favori et bouton **S'inscrire**.

## 7. Formulaire d'inscription
![](screenshots/registration_form.png)
Validation des champs nom et e-mail, choix du niveau, Radio participant / bénévole, Checkbox de consentement obligatoire. À la confirmation, une `Registration` est renvoyée par `Navigator.pop` à la fiche, qui affiche un SnackBar.

## 8. Favoris
![](screenshots/favorites.png)
Liste réactive des favoris (`ListenableBuilder` sur `AppState`), avec un état vide illustré et le retrait annulable par SnackBar.

## 9. Tableau de bord organisateur
![](screenshots/organizer_dashboard.png)
![](screenshots/organizer_swipe_delete.png)
Statistiques du club, liste de ses événements. Balayage vers la gauche : confirmation, suppression et SnackBar **Annuler**. Appui long : modifier, dupliquer, voir les inscrits, supprimer. Le FAB crée un événement.

## 10. Création / modification d'un événement
![](screenshots/event_form.png)
Formulaire validé, sélecteurs de date et d'heure en français, Radio présentiel / en ligne (le champ lieu ou lien change en conséquence), Checkbox « réservé aux membres ». L'`Event` est renvoyé au tableau de bord par `Navigator.pop`.

## 11. Liste des inscrits
![](screenshots/registrations.png)
Inscrits à un événement, avec le niveau, le type de participation et un bouton pour leur écrire (mailto).

## 12. Profil et paramètres
![](screenshots/profile.png)
![](screenshots/profile_dark.png)
Changement de rôle (SegmentedButton), choix du club géré, mode sombre (Switch) appliqué à toute l'application, boîte « À propos ».

## 13. Recommandations « Pour toi »
![](screenshots/for_you.png)
Bandeau en haut du fil, calculé sur l'appareil à partir des favoris et des inscriptions. Chaque carte affiche la raison de la recommandation.

## 14. Assistant Agora (IA)
![](screenshots/assistant.png)
Discussion en français avec Gemini. Les réponses se limitent aux événements de l'application ; les événements cités deviennent des raccourcis vers leur fiche.

## 15. Rédiger avec l'IA et scanner une affiche
![](screenshots/event_form_ai.png)
Dans le formulaire organisateur : « Scanner une affiche » lit le texte d'une photo (OCR sur l'appareil) et pré-remplit les champs ; « Rédiger avec l'IA » propose une description à partir du titre et de mots-clés.
