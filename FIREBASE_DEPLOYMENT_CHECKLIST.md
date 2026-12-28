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

## Activation de ProfTogo Évolutif – intelligence collective

L'application et le site Web affichent désormais le module d'analyse individuelle. L'analyse collective est préparée dans le Worker Cloudflare, mais elle reste volontairement inactive tant que la migration D1 et le secret de hachage ne sont pas configurés.

1. Ouvrir le tableau de bord Cloudflare et sélectionner le compte qui héberge le Worker `proftogo-api`.
2. Ouvrir D1, sélectionner la base `proftogo-metrics`, puis exécuter les nouvelles instructions de `cloudflare/schema.sql` (les instructions `CREATE TABLE IF NOT EXISTS` sont compatibles avec les tables de métriques déjà présentes).
3. Ouvrir Workers & Pages → `proftogo-api` → Settings → Variables and Secrets.
4. Ajouter le secret `LEARNING_HASH_SECRET` avec une valeur aléatoire forte d'au moins 32 caractères. Ne jamais mettre cette valeur dans GitHub, dans le code Flutter ou dans le site.
5. Remplacer le code du Worker par le fichier `cloudflare/worker.js` du dépôt et déployer.
6. Vérifier `GET /api/health` et confirmer que l'API répond.
7. Vérifier les nouvelles routes uniquement avec un compte authentifié et des événements de test consentis. Les tendances collectives ne sont retournées que lorsqu'au moins 10 contributeurs distincts sont présents pour une compétence sur une journée de la période observée.

Les pseudonymes utilisés pour dédupliquer les contributeurs sont des HMAC limités à la journée ; aucun UID Firebase n'est écrit dans les tables d'analyse pédagogique. Le Worker limite les envois à 100 événements par compte pseudonymisé et par jour. Les tables `learning_rate_daily` et `learning_skill_contributors_daily` contiennent néanmoins des pseudonymes temporaires : elles ne doivent pas être décrites comme des données totalement anonymes.

### Entretien et suppression des données temporaires

Exécuter périodiquement dans D1, par exemple chaque semaine :

```sql
DELETE FROM learning_skill_contributors_daily WHERE day_key < date('now','-30 days');
DELETE FROM learning_rate_daily WHERE day_key < date('now','-30 days');
DELETE FROM learning_skill_daily WHERE day_key < date('now','-30 days');
```

Ne pas activer l'envoi d'événements depuis l'application avant d'avoir déployé et testé le Worker et d'avoir ajouté une interface de consentement explicite. Les événements doivent rester limités aux identifiants pédagogiques normalisés et au résultat juste/faux ; aucune identité, réponse libre, transcription ou donnée vocale ne doit être envoyée.

## Scanner intelligent de cours – ProfTogo

Le menu étudiant contient maintenant **Scanner mon cours**. L'élève peut choisir une photo depuis sa galerie ou ouvrir la caméra sur Android/iOS. Le texte imprimé est reconnu localement sur l'appareil avec ML Kit ; la photo n'est pas envoyée au serveur OCR. L'élève peut aussi coller ou saisir ses notes, corriger la transcription, préciser la classe, la matière et le chapitre, puis enregistrer le cours.

Les cours enregistrés sont placés dans `users/{uid}/scanned_courses` pour les comptes connectés, avec des règles Firestore réservant l'accès au propriétaire. Le mode invité utilise un stockage local séparé. Le module prépare une mise en forme conservant les phrases sources et propose des questions de compréhension construites à partir des phrases réellement présentes ; il ne génère pas de corrigé automatique ni de contenu scientifique non vérifié.

**Limites actuelles à connaître :**
- La reconnaissance intégrée fonctionne sur Android/iOS ; sur le site Web, l'image peut être choisie mais la transcription doit encore être collée ou saisie. L'OCR Web côté serveur/navigateur reste à développer.
- Le texte manuscrit peut être mal reconnu ; l'OCR Latin fonctionne mieux sur une écriture imprimée, nette, bien éclairée et cadrée. L'élève doit relire la transcription.
- L'organisation actuelle est une mise en forme locale, pas une génération par IA d'un nouveau cours complet. Les explications pédagogiques enrichies, les exercices gradués avec corrigés vérifiés et le classement automatique par programme attendent le moteur IA sécurisé.
- Les règles Firestore mises à jour doivent être publiées dans la console Firebase avant que la sauvegarde cloud soit disponible en production.


## Bibliothèque pédagogique commune – cours scannés

Le scanner propose maintenant un partage facultatif. Le cours original reste dans le cartable privé ; une copie est envoyée seulement après consentement. Les e-mails et numéros de téléphone courants sont masqués automatiquement. L'élève doit également retirer les noms et autres informations personnelles que le système ne peut pas détecter de manière fiable.

La copie est placée dans D1 avec l'état `pending`. Elle n'est pas accessible aux élèves avant validation par un administrateur. L'administration dispose des routes `GET /api/admin/courses/pending` et `POST /api/admin/courses/review`, protégées par `ADMIN_UID`. Après validation, la bibliothèque est consultable par un utilisateur connecté avec `GET /api/courses/library?level=...&subject=...`.

Activation :
1. Exécuter les nouvelles tables de `cloudflare/schema.sql` dans D1 `proftogo-metrics`.
2. Déployer `cloudflare/worker.js` sur `proftogo-api`.
3. Configurer `LEARNING_HASH_SECRET` (32 caractères minimum) et `ADMIN_UID` côté Worker.
4. Tester une proposition, vérifier qu'elle reste en attente, puis la valider avec le compte administrateur.

Cette première étape collecte et valide les cours. **Elle ne génère pas encore automatiquement des leçons complètes, des exercices corrigés ni des sujets d'examen** : le moteur de génération et son système de vérification pédagogique restent à construire.
