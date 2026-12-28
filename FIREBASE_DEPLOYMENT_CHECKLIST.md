# Publication des règles Firebase de ProfTogo

Projet Firebase : `elawseducation`  
Fichier source à publier : `firestore.rules`

## Pourquoi cette étape est obligatoire

Les règles Firestore présentes dans GitHub ne sont pas automatiquement appliquées au projet Firebase. Le workflow de compilation Web/Android ne publie pas les règles. Une compilation réussie ne prouve donc pas que les écritures cloud sont autorisées en production.

Une correction a été apportée le 28 décembre 2026 : les règles des évaluations acceptent maintenant les champs facultatifs `chapterId` et `chapterTitle` que l'application enregistre déjà, avec validation de type et longueur maximale. Sans cette correction publiée, les évaluations contenant les informations du chapitre peuvent être refusées par Firestore.

## Méthode recommandée : console Firebase

1. Ouvrir [Firebase Console](https://console.firebase.google.com/).
2. Sélectionner le projet **elawseducation**.
3. Ouvrir **Firestore Database**, puis l'onglet **Règles**.
4. Remplacer le contenu existant par le contenu complet du fichier [firestore.rules](firestore.rules) dans le dépôt.
5. Vérifier que le projet sélectionné est bien `elawseducation`, et non un autre projet.
6. Cliquer sur **Publier**.
7. Vérifier que la console confirme la publication et que les règles affichées correspondent au fichier du dépôt.

Ne pas remplacer les règles par `allow read, write: if true` : cela rendrait les données des élèves accessibles sans authentification.

## Alternative avec Firebase CLI

Sur un ordinateur où Firebase CLI est installé et authentifié avec un compte autorisé :

```bash
firebase use elawseducation
firebase deploy --only firestore:rules
```

La commande doit être lancée depuis la racine du dépôt, où se trouvent `firebase.json` et `firestore.rules`.

## Essais de validation à faire après publication

Effectuer ces essais avec deux comptes élèves distincts, A et B, idéalement sur deux téléphones :

1. Connecter A, enregistrer une évaluation avec matière, classe, note et chapitre.
2. Vérifier que l'évaluation réapparaît après fermeture et réouverture de l'application avec A.
3. Connecter B et vérifier que B ne voit ni le profil, ni les évaluations, ni les progrès de A.
4. Enregistrer des exercices, des acquis du professeur vocal et une étape du coach de lecture avec A ; reconnecter A sur le second téléphone et vérifier la récupération.
5. Faire une courte activité hors connexion, rétablir Internet et vérifier que la sauvegarde locale est conservée puis synchronisée.
6. Refaire une connexion A → déconnexion → B sur le même téléphone pour vérifier l'absence de fuite de données entre comptes.

## Ce qui n'est pas encore prouvé automatiquement

- Les tests Flutter vérifient la structure des données et un contrat de cohérence entre les champs d'évaluation et les règles du dépôt. Ils ne remplacent pas la publication des règles dans Firebase.
- Le test contractuel n'est pas un test Firebase Emulator : il ne simule pas les autorisations réelles du serveur.
- La synchronisation multi-appareils et l'isolation réelle entre deux comptes restent à confirmer par les essais ci-dessus.
- La fusion actuelle des compteurs utilise le maximum entre les valeurs locales et cloud. Si deux appareils hors ligne incrémentent le même compteur indépendamment, le total peut sous-compter ; une synchronisation exacte de ces événements nécessitera des identifiants d'événements uniques.

**Ne déclarer la synchronisation de production validée qu'après publication des règles et réussite des essais sur deux comptes et deux appareils.**
