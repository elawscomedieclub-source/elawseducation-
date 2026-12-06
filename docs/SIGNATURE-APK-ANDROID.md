# Signature permanente de l’APK PROFTOGO

## Pourquoi cette étape est obligatoire

Android n’accepte une mise à jour par-dessus une application déjà installée que si le nouvel APK conserve :
- le même identifiant : `tg.proftogo.proftogo` ;
- le même certificat de signature (donc la même clé privée) ;
- un numéro de version supérieur.

Le workflow utilise le numéro de compilation GitHub comme numéro de version. Il ne faut jamais remplacer la clé de signature d’une version déjà distribuée.

## Secrets GitHub à configurer

Dans le dépôt, ouvrir **Settings → Secrets and variables → Actions → New repository secret** et créer exactement ces quatre secrets :

| Nom du secret | Valeur attendue |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Contenu Base64 du fichier keystore JKS original |
| `ANDROID_KEYSTORE_PASSWORD` | Mot de passe du keystore |
| `ANDROID_KEY_ALIAS` | Alias de la clé dans le keystore |
| `ANDROID_KEY_PASSWORD` | Mot de passe de la clé |

Ne jamais publier ces valeurs dans un fichier du dépôt, un ticket, un commentaire, une capture d’écran ou une conversation.

## Attention à la clé d’origine

Utiliser exclusivement le keystore qui a signé l’APK PROFTOGO déjà installé chez les élèves. Si ce fichier ou ses mots de passe sont perdus, ne pas créer une nouvelle clé en prétendant qu’elle permettra une mise à jour : un nouvel APK signé avec une autre clé ne pourra généralement pas remplacer l’ancienne installation.

Conserver une copie de sauvegarde chiffrée du keystore original dans un emplacement sûr, séparé du dépôt GitHub.

## Vérification après configuration

1. Relancer le workflow **ProfTogo - publication Web prioritaire et APK**.
2. Vérifier que l’étape **Configurer la signature permanente des mises à jour Android** réussit.
3. Vérifier que l’APK est créé et publié dans une Release GitHub.
4. Tester l’installation de cet APK par-dessus une ancienne installation PROFTOGO, sans désinstaller l’application.
5. Confirmer que les données locales et la connexion restent accessibles après la mise à jour.

Le lien de téléchargement prévu dans le menu de l’application est :

`https://github.com/elawscomedieclub-source/elawseducation-/releases/latest/download/PROFTOGO.apk`

Tant que le test réel d’installation par-dessus l’ancienne version n’est pas réussi, la compatibilité de mise à jour ne doit pas être annoncée comme validée.
