# ProfTogo — audit pédagogique et couverture annuelle

**Mise à jour : 27 novembre 2026**

## État technique vérifié — 27 novembre 2026

- La branche principale contient les changements récents de répartition annuelle par trimestre (commits #81 à #83) : les chapitres annuels sont répartis sur T1/T2/T3, les compositions filtrent les exercices par trimestre, des contrôles de qualité des exercices annuels ont été ajoutés et le calcul de répartition de la physique C/D a été corrigé.
- Le coach de progression adapte aussi ses conseils aux résultats récents et aux difficultés déclarées par l’élève (lecture, compréhension, méthode), avec tests dédiés.
- Le commit `700d6629aa` (13 cours transversaux + test de corrigés) est validé : run 1189, jobs Web, APK et publication immédiate réussis ; run 1190, build et déploiement GitHub Pages réussis. La compilation est confirmée, mais un test manuel de l’APK sur téléphone reste nécessaire.
- Le workflow Android fixe le numéro de build à partir du numéro d’exécution GitHub Actions. Utiliser l’APK téléchargée depuis l’exécution récente, pas l’ancien fichier joint (code 1090). Le test manuel sur téléphone reste nécessaire.

## État quantitatif vérifié

- Total arithmétique base principale + bonus : **1 106 leçons et 3 328 exercices/questions** (volume total, sans prétendre à l’homologation ni à l’exhaustivité).

- Base principale : **165 matières, 280 chapitres, 793 leçons et 2 328 exercices** (chiffres indiqués par la documentation actuelle du projet).
- Banque bonus : **313 leçons et 1 000 questions**, réparties sur les 13 niveaux.
- La banque bonus comprend 87 ajouts : 27 leçons initiales, 26 compléments, 13 leçons de mise à jour 2026–2027, 13 cours transversaux et 8 cours ciblés de mathématiques 6e (24 questions).
- Tests dédiés : identifiants, présence des niveaux, choix distincts, explications, réponses attendues des leçons ajoutées et seuils de volume.

## Répartition actuelle de la banque bonus

| Niveau | Leçons bonus | Questions bonus |
|---|---:|---:|
| CP1 | 39 | 118 |
| CP2 | 39 | 140 |
| CE1 | 20 | 63 |
| CE2 | 42 | 137 |
| CM1 | 19 | 59 |
| CM2 | 18 | 54 |
| 6e | 26 | 82 |
| 5e | 18 | 57 |
| 4e | 19 | 61 |
| 3e | 18 | 57 |
| 2nde | 18 | 56 |
| 1ère | 18 | 56 |
| Terminale | 19 | 60 |
| **Total** | **313** | **1 000**

Les nombres de questions sont calculés à partir des leçons du dépôt et peuvent différer d’une question de certains rapports historiques si ceux-ci comptaient les éléments de façon différente. Les tests Flutter restent la source de validation technique.

## Compléments récents

Les 13 dernières leçons de mise à jour 2026–2027 couvrent notamment :
- hygiène, sécurité routière, économie d’eau et lecture de tableaux au primaire ;
- découverte des métiers et projet de découverte en CM1-CM2 ;
- démarche scientifique, énergie solaire, expériences contrôlées et projets technologiques ;
- orientation, pratique active et planification des révisions.
- graphisme des lettres et comparaison de nombres au CP1 ;
- phrase simple et dizaines-unités au CP2 ;
- synonymes, saisons, eau et sécurité routière au CE1-CE2 ;
- lettre personnelle, fractions, histoire et aire au CM1-CM2 ;
- grammaire, fonctions du corps, citoyenneté et circuits électriques au collège ;
- ressources économiques, reproduction des plantes, Pythagore, argumentation ;
- atomes et molécules, analyse du récit, fonctions affines, histoire des échanges atlantiques ;
- fréquence des ondes et synthèse de documents en Terminale.
- Les 13 nouveaux cours transversaux : EPS au CP1, musique au CP2, arts plastiques au CE1, jeu collectif au CE2, rythme musical au CM1, affiche au CM2, échauffement en 6e, perspective en 5e, séquence rythmique en 4e, endurance en 3e, exposé en 2nde, prise de notes en 1ère et oral argumenté en Terminale.


### Sources officielles examinées — mise à jour du 27 novembre 2026
- Le catalogue NUSROPE publie une planification de mathématiques 6e pour le premier trimestre : droites du plan, arithmétique (nombres naturels, multiples/diviseurs, divisibilité), segments, décimaux et opérations, angles et programme de calcul. Huit cours d’entraînement ciblent ces thèmes. Cette planification publiée doit être confirmée par l’enseignant pour l’année 2026–2027. Source : https://nusrope.education.gouv.tg/opac_css/doc_num.php?explnum_id=19.

- Le ministère a rappelé que le programme allégé du collège avait été établi en tenant compte de **25 semaines effectives**, des horaires disciplinaires et des profils de sortie ; il cite aussi les thèmes transversaux (TIC, climat, citoyenneté, énergie, santé, prévention). La matrice doit donc contrôler les contenus et la durée, pas seulement le nombre de chapitres. Source : https://education.gouv.tg/programme-allege-et-actualise-du-college/ (10 avril 2018).
- La circulaire interministérielle **N°033/2025/MEPS/METFPA** rend les nouveaux programmes d’EPS applicables à partir de 2025–2026 et demande aux inspections de les mettre à disposition des établissements. La banque EPS ajoutée dans ProfTogo est un complément général ; les contenus précis devront être rapprochés du programme EPS remis par l’inspection, sans déduire la progression de la seule circulaire. Source PDF : https://education.gouv.tg/wp-content/uploads/2025/09/NOTE-N%C2%B0-033_Nouveaux-programmes-EPS.pdf.
- Le ministère rapporte qu’en novembre 2025 le CNEA a analysé les curricula du secondaire 1 pour le français, les mathématiques et la physique-chimie-technologie, dans le cadre de l’élaboration d’échelles de compétences et d’items d’évaluation. Priorité de l’audit : vérifier la cohérence verticale/horizontale de ces trois disciplines et aligner les exercices sur les compétences, pas seulement sur les intitulés de cours. Source : https://education.gouv.tg/education-nationale-le-secteur-renforce-ses-outils-strategiques-devaluation-des-apprentissages/ (2 décembre 2025).

## Vérification du programme officiel : méthode à poursuivre

La banque de cours ne suffit pas à prouver que le programme annuel officiel est complet. Il faut contrôler, pour chaque niveau et chaque matière :

1. les compétences et contenus prescrits ;
2. la progression et les prérequis ;
3. la vérification de l’affectation au trimestre réel (T1, T2, T3) — le filtre technique est en place, mais le calendrier exact doit être validé ;
4. les cours, exemples, schémas, travaux pratiques et évaluations ;
5. la correspondance avec les manuels et documents officiels en vigueur ;
6. la validation par un enseignant de la discipline.

### Points de vigilance spécifiques

- Le catalogue national des ressources éducatives distingue le primaire, le secondaire 1, le secondaire 2 et le secondaire technique/professionnel.
- Les parcours du lycée général et les séries techniques doivent être contrôlés séparément. Les bonus actuels sont des compléments communs : ils ne remplacent pas les contenus propres aux séries G1/G2/G3, E, F1/F2/F3/F4 et Ti/1.
- Le ministère a annoncé de nouveaux programmes d’EPS applicables à partir de la rentrée 2025–2026.
- À la rentrée 2026–2027, les classes-métiers sont expérimentées à partir du CM1-CM2 et dans les collèges/lycées scientifiques ; les collèges et lycées scientifiques sont renforcés. Les leçons ProfTogo sur les métiers sont des supports de découverte, pas un référentiel professionnel homologué.
- L’arrêté ministériel n°319/2025 du 8 octobre 2025 établit un cadre d’homologation des manuels et documents pédagogiques. ProfTogo ne doit pas être présenté comme homologué sans décision officielle. Les cours d’EPS de l’application doivent être rapprochés de ces documents.
- Le collège comprend des thématiques transversales (citoyenneté, compétences de vie, climat, TIC, énergie, prévention et santé) à relier explicitement aux chapitres.
- La répartition technique des chapitres annuels sur T1/T2/T3 et le filtre trimestriel des compositions sont implémentés. La répartition est calculée à partir de l’ordre des unités et reste provisoire : l’audit doit vérifier les chapitres de chaque niveau, matière et série avec les progressions officielles et l’enseignant.

## Sources de référence

- Ministère de l’Éducation nationale : [documentation officielle](https://education.gouv.tg/ministere/documentation)
- [Programme allégé et actualisé du collège](https://education.gouv.tg/programme-allege-et-actualise-du-college/)
- [Catalogue national des ressources éducatives (NUSROPE)](https://nusrope.education.gouv.tg/opac_css/index.php)
- [Cours du primaire – portail officiel](https://ecole.gouv.tg/primaire/course/index.php?categoryid=8&lang=fr)
- [Rentrée 2026–2027 : classes-métiers et établissements scientifiques](https://education.gouv.tg/rentree-scolaire-2026-2027-mama-omorou-donne-le-ton-au-lycee-scientifique-de-lome/)
- [Cadre d’homologation des manuels et documents pédagogiques (8 octobre 2025)](https://education.gouv.tg/homologation-des-manuels-et-documents-pedagogiques-un-nouveau-cadre-reglementaire-pour-leducation-au-togo/)
- [Nouveaux programmes d’EPS (rentrée 2025–2026)](https://education.gouv.tg/meps-reforme-educative-de-nouveaux-programmes-deps-entrent-en-vigueur-au-togo/)
- [Ressource officielle sur les offres de l’enseignement technique](https://education.gouv.tg/wp-content/uploads/2023/10/lien_9_1_1.pdf)

## Mise en œuvre des classes-métiers — travail préparatoire

Un guide de séance a été ajouté pour soutenir l’expérimentation annoncée en 2026–2027 : [GUIDE_CLASSES_METIERS_2026_2027.md](GUIDE_CLASSES_METIERS_2026_2027.md). Il propose une progression de travail (30 séances primaires, modules secondaires différenciés), des projets, une grille formative sur 20 et des consignes de sécurité. **Ce guide est une proposition de l’application, non un programme officiel homologué.** La publication ministérielle confirme la phase expérimentale en CM1-CM2 et dans les collèges/lycées scientifiques, mais la progression proposée doit être validée localement et rapprochée des instructions officielles.

## Conclusion

ProfTogo dispose d’une base principale substantielle et d’une banque bonus renforcée. Le filtrage technique par trimestre est en place ; la finalisation pédagogique exige encore la validation officielle du placement des chapitres, un relevé de couverture chapitre par chapitre et une relecture de chaque matière/série. Ne pas annoncer l’application comme « programme annuel intégralement homologué » avant cette vérification.


## Actualisation documentaire — 27 novembre 2026

Les sources institutionnelles consultées aujourd’hui précisent les priorités de l’audit :

- Le catalogue NUSROPE sépare explicitement le secondaire 2 par série (2nde A4/CD, 1ère A4/C/D, Terminale A4/C4/D) et distingue l’enseignement secondaire technique et la formation professionnelle. La couverture du lycée doit donc être comptée et vérifiée par série, et non uniquement par niveau générique. [Catalogue NUSROPE](https://nusrope.education.gouv.tg/opac_css/index.php).
- L’aide-mémoire de la revue sectorielle conjointe de l’éducation (juin 2025) indique des états d’avancement différenciés pour les manuels : certains manuels du primaire étaient distribués, d’autres en cours d’édition ; au secondaire 1, les manuels de sciences de 6e étaient élaborés/édités, ceux de 5e élaborés et ceux de 4e en cours d’élaboration. Ces informations sont un état daté de 2025, pas une preuve de disponibilité actuelle. [Aide-mémoire RSCE 2025](https://education.gouv.tg/wp-content/uploads/2025/10/Aide-me%CC%81moire-RSCE_Togo_2025.pdf).
- Le portail officiel de planification publie désormais le tableau de bord éducatif 2025–2026. Il peut servir de contexte statistique pour les rapports, mais ne remplace pas les curricula disciplinaires. [Tableaux de bord de l’éducation](https://planifeducation.gouv.tg/index.php/publications/).
- Le ministère annonce pour 2026–2027 une rentrée le 14 septembre 2026 et une fin d’année le 16 juillet 2027, avec une période de détente du 12 au 21 février 2027. Le calendrier annuel de ProfTogo doit être aligné sur la décision officielle et les dates de congés, sans convertir automatiquement ces dates en répartition des chapitres. [Découpage officiel 2026–2027](https://www.republiquetogolaise.tg/education/3007-12143-annee-scolaire-2026-2027-le-decoupage).

### Suite de l’audit

1. Établir une matrice de couverture séparée pour chaque série du secondaire 2.
2. Pour chaque chapitre, enregistrer le titre exact, la source, le niveau de confiance, les prérequis, le trimestre proposé et la validation enseignant.
3. Marquer comme « à confirmer » tout contenu reposant sur un catalogue ancien ou une progression non datée.
4. Ne pas augmenter artificiellement le total des chapitres : les comptes doivent être recalculés depuis les données réelles du dépôt, en distinguant leçons, chapitres, questions et exercices.


### Nouvelle ressource pédagogique repérée — 27 novembre 2026

- Le catalogue NUSROPE référence un **Guide pédagogique du MEN (Togo), édition Projet apprendre, 2025**, classé pour la 3e du secondaire 1. La notice indique une première mise en circulation le 19 février 2026 et signale un PDF numérique nommé `Guide_1_v180225.pdf`. Cette ressource doit être récupérée puis comparée au cours ProfTogo de 3e, en particulier aux compétences, séquences, exemples et évaluations. La notice du catalogue confirme l’existence et le classement du guide, mais ne suffit pas à valider le contenu de l’application tant que le PDF n’a pas été examiné. Source : https://nusrope.education.gouv.tg/opac_css/index.php?id=18&lvl=publisher_see.

- Priorité de travail : commencer par le guide 3e récemment référencé, puis étendre la recherche à chaque niveau et série en privilégiant les documents MEN datés plutôt que les progressions génériques. Si une notice indique un document numérique sans fournir son contenu exploitable, garder la ligne marquée « source à récupérer », sans inventer de chapitre.


## Contrôle technique confirmé — 27 novembre 2026

- Le commit `06b317e2add18f95d76417d7feed7d3d3c59bcf2` a passé les workflows Web et Android : tests d’intégrité des données, vérification Flutter, construction du site et construction APK. Exécution : https://github.com/elawscomedieclub-source/elawseducation-/actions/runs/46010280388.
- L’artefact `PROFTOGO-APK-Android` a été créé pour cette exécution (SHA du code : `06b317e2add18f95d76417d7feed7d3d3c59bcf2`). Il s’agit d’un artefact GitHub Actions, pas d’une installation testée physiquement sur téléphone.
- Le test ajouté vérifie que chaque chapitre annuel référence une matière déclarée et ne dépasse pas le total de chapitres planifié pour cette matière. Cela contrôle la cohérence des données ; cela ne prouve pas l’exactitude de la progression officielle.

## Référence réglementaire à intégrer à l’audit des sources

Le ministère a publié l’arrêté N°319/2025/MEPS/CAB/SG du 8 octobre 2025 fixant le cadre d’homologation des manuels et documents pédagogiques destinés au préscolaire, au primaire et au secondaire général. Le ministère indique que l’homologation doit être visible sur la troisième page de couverture et que les documents concernés doivent respecter la procédure. Pour ProfTogo, chaque document-source utilisé pour établir une leçon devra donc être enregistré avec son titre, son niveau, son année, son statut d’homologation vérifiable et les pages utilisées. Une ressource de catalogue ou un guide pédagogique ne doit pas être présenté automatiquement comme un programme officiel homologué. Source ministérielle : https://education.gouv.tg/homologation-des-manuels-et-documents-pedagogiques-un-nouveau-cadre-reglementaire-pour-leducation-au-togo/.

Le catalogue NUSROPE classe les ressources séparément pour le primaire, le secondaire 1, le secondaire 2 et les filières techniques/professionnelles. La matrice de couverture doit conserver cette distinction, en particulier pour les séries du lycée et les cours professionnels : https://nusrope.education.gouv.tg/opac_css/.


## Actualisation de la veille pédagogique — 26 décembre 2026

Deux ressources du ministère/catalogue national ont été repérées et ajoutées au suivi de finalisation :

- **Géographie — Terminale A4, C4 et D :** le catalogue NUSROPE référence le document *GEO_Tle_togo_minier*, publié en 2026 par le CNDP TICE / Ministère de l’Éducation nationale, mis en circulation le 10 décembre 2026. Il est classé dans les trois séries de Terminale. Le document doit être récupéré et lu avant de créer ou corriger une leçon ; son seul titre ne permet pas de déduire les notions, chiffres ou compétences à enseigner. Source : https://nusrope.education.gouv.tg/opac_css/index.php?id=349&lvl=notice_display.
- **Anglais au primaire :** le ministère indique que l’anglais a été introduit progressivement au CP1/CP2 puis au CE1/CE2, et que son extension à CM1/CM2 et sa généralisation au primaire étaient prévues pour 2025–2026. ProfTogo doit conserver un parcours adapté à chacun des six niveaux du primaire, mais faire vérifier les progressions et outils validés réellement utilisés par les écoles. Source : https://education.gouv.tg/le-togo-renforce-lenseignement-de-langlais-au-prescolaire-et-au-primaire-un-atelier-de-validation-des-outils-pedagogiques-reunit-les-acteurs-cles/.

### Nouveau contrôle automatisé des parcours

Le test `test/school_track_coverage_test.dart` vérifie désormais que :
- chacun des 13 niveaux dispose d’au moins une matière visible ;
- les séries A4, C, D, G1, G2, G3, E, F1, F2, F3, F4 et Ti/1 restent sélectionnables en Seconde, Première et Terminale ;
- les matières du catalogue annuel n’annoncent pas une série absente de la liste de leur parcours.

Ce contrôle empêche qu’un parcours disparaisse silencieusement de l’interface. Il ne prouve pas que toutes les matières ni tous les chapitres de ce parcours sont complets : cette vérification reste disciplinaire et doit être validée à partir des documents pédagogiques.


## Mise à jour de finalisation — 26 décembre 2026

### Validation technique récente

- Commit `3243b916b67a9b88a0a224c20fdcd2963ada0f75` : les workflows de publication Web/APK et GitHub Pages ont tous deux terminé avec succès.
- La suite de tests du workflow Web/APK a été corrigée après identification d'un cas de matière commune à plusieurs séries ; la vérification de couverture des parcours ne traite plus à tort une matière sans série dédiée comme une série invalide.
- L'artefact Android `PROFTOGO-APK-Android` a été généré par cette exécution (35 465 845 octets). L'utilisateur a également confirmé le téléchargement depuis le site, l'installation d'une mise à jour par-dessus l'ancienne version et le bon fonctionnement sur téléphone Android. Ces points sont donc considérés comme validés et ne sont pas à redemander sans nouveau problème.

### Écart pédagogique confirmé : lycée technique

La présence des séries dans le sélecteur n'est pas une preuve de couverture disciplinaire. Le contrôle du catalogue annuel dédié montre actuellement une matière technique spécialisée repérée en Terminale G2 (comptabilité/gestion), mais pas de banque annuelle dédiée repérée pour G1, G3, E, F1, F2, F3, F4 et Ti/1. Même pour G2, la couverture est partielle et ne prouve pas une progression complète sur les trois classes. Voir la matrice détaillée dans `CURRICULUM_COVERAGE_MATRIX.md`.

Le ministère décrit officiellement les domaines des séries et le portail officiel d'examens classe des dossiers par série. Ces sources doivent être exploitées pour construire les cours et entraînements propres à chaque filière, sans inventer une progression à partir des seuls intitulés ou débouchés. Les sujets d'examen servent à bâtir des exercices de préparation ; ils ne remplacent pas les référentiels de formation.

Sources institutionnelles :
- https://edutech.gouv.tg/letfp-dans-la-dynamique-de-la-journee-internationale-de-la-femme-au-togo/
- https://education.gouv.tg/wp-content/uploads/2023/10/lien_9_1_1.pdf
- https://ecole.gouv.tg/lycee/mod/folder/view.php?id=1


### Précision sur les archives d'examens techniques

La consultation détaillée du portail officiel des examens montre que les rubriques des séries techniques sont bien indexées par année, mais que leur présence dans l'arborescence ne signifie pas qu'un sujet PDF est joint pour chaque série. Dans l'archive BAC 1 2025, quelques documents communs aux séries industrielles sont listés sous F1 à F4 et Ti (histoire-géographie/ECM, informatique appliquée, mathématiques générales ; technologie pour Ti/1). Les rubriques G1, G2 et G3 sont visibles sans sujet spécialisé listé dans la page consultée. Pour BAC 2 2025, les rubriques de séries sont également visibles, mais les PDF spécialisés ne sont pas affichés dans l'extrait consulté. Il faudra vérifier les dossiers et récupérer les fichiers eux-mêmes avant de créer des exercices attribués à une série ou une session.

Source : portail officiel des examens du lycée, archives BAC 1/BAC 2, 2025 : https://ecole.gouv.tg/lycee/mod/folder/view.php?id=1


### Vérification documentaire complémentaire — filière G2 — 26 décembre 2026

Une archive du programme G2 publiée en ligne sous l'intitulé « Programme de formation — Filière G2 (Techniques quantitatives de gestion) », datée d'août 1996, détaille des thèmes de Seconde et Première. **Le document se présente lui-même comme provisoire et incomplet** : il précise que les contenus retenus ne sont pas complets, que plusieurs matières complémentaires n'ont pas encore d'objectifs ni de contenus définis et qu'un travail de finalisation reste nécessaire. Il ne peut donc pas être utilisé seul comme référentiel actuel homologué pour remplir ProfTogo.

Cette archive fournit néanmoins des repères historiques utiles pour établir une liste de points à recontrôler : bases de l'entreprise et de la comptabilité, bilan, flux et comptes, documents commerciaux et opérations courantes en Seconde ; paie, contrôle et correction des écritures, système centralisateur, inventaire, amortissements, provisions, régularisations et comptabilité analytique en Première. Ces thèmes doivent être confrontés aux documents plus récents avant publication dans l'application.

Le ministère a par ailleurs documenté une formation des enseignants en 2019 à la mise en œuvre d'un programme révisé de comptabilité, mathématiques financières, économie et organisation des entreprises, avec prise en compte du SYSCOHADA révisé et des états financiers. Cette source confirme qu'une mise à jour postérieure au document de 1996 existe, mais l'article ne fournit pas à lui seul le détail du référentiel ni les progressions annuelles complètes.

**Décision de contrôle :** ne pas générer automatiquement des cours G2 de Seconde/Première à partir du seul programme de 1996. Obtenir les guides et progressions récents auprès du ministère ou des établissements, vérifier les normes comptables en vigueur et faire relire les exercices par un enseignant de G2. Les deux matières G2 actuellement présentes en Terminale restent un socle partiel, pas une couverture de la filière entière.

Sources :
- Programme G2 (archive datée août 1996, avec avertissement explicite d'incomplétude) : https://examens-concours.net/curricula/TOG-Series-G2.pdf
- Ministère, formation des enseignants à la mise en œuvre du programme révisé de comptabilité et gestion, 29 mars 2019 : https://edutech.gouv.tg/formation-des-enseignants-de-letfip-du-togo-a-la-mise-en-oeuvre-du-programme-revise-denseignement-de-comptabilite-et-de-gestion-du-25-au-30-mars-2019/


### Sources techniques retrouvées — veille complémentaire du 26 décembre 2026

L'index « Curricula d'Afrique — Togo » référence des programmes de formation G2, F4 (Génie civil) et E (Sciences et technique). Il s'agit de sources à exploiter et à dater précisément, pas d'une preuve de couverture dans l'application. Le programme G2 accessible est daté d'août 1996 et annonce explicitement ses limites. Les documents E et F4 restent à examiner intégralement avant d'en extraire une progression et de la faire valider. L'index consulté ne faisait pas apparaître de documents dédiés à G1, G3, F1, F2, F3 et Ti/1 ; poursuivre la recherche sans conclure à leur inexistence.

Index : https://examens-concours.net/curricula_afrique.php?pays=TGO
Fichiers repérés : https://examens-concours.net/curricula/TOG-Series-G2.pdf ; https://www.examens-concours.net/curricula/TOG-Series-F4.pdf ; https://www.examens-concours.net/curricula/TOG-Series-E.pdf
