import '../models/models.dart';

/// Parcours préparatoires spécialisés. Ces séquences ne remplacent pas les
/// référentiels officiels et doivent être validées par des enseignants.
class _SeriesUnit {
  final String series, title, icon;
  final SchoolTrack track;
  final List<String> topics, explanations, practice;
  const _SeriesUnit(this.series,this.title,this.icon,this.track,this.topics,this.explanations,this.practice);
}
const _units = <_SeriesUnit>[
  _SeriesUnit('G1','Techniques administratives et secrétariat','clipboard-list',SchoolTrack.technicalTertiary,
    ['Organiser le travail administratif','Rédiger un document professionnel','Classer les informations'],
    ['Identifier une demande, fixer une priorité, préparer les documents utiles et suivre la tâche avec une liste de contrôle.','Un courrier professionnel comporte un destinataire, un objet clair, un message structuré, une formule adaptée et une signature. La relecture vérifie le fond, l’orthographe et la présentation.','Un classement fiable utilise un plan cohérent, des noms explicites, des dates et des règles de confidentialité.'],
    ['Préparer une liste de tâches pour une réunion.','Rédiger puis relire une lettre professionnelle.','Créer un plan de classement et retrouver un dossier.']),
  _SeriesUnit('G2','Comptabilité et gestion','calculator',SchoolTrack.technicalTertiary,
    ['Enregistrer une opération comptable','Lire un bilan et un compte de résultat','Suivre les coûts et préparer un budget'],
    ['Toute écriture doit être justifiée par une pièce contrôlée. En partie double, le total débit égale le total crédit.','Le bilan décrit le patrimoine à une date : actif et passif sont équilibrés. Le compte de résultat compare produits et charges sur une période.','Un budget prévoit recettes et dépenses. Le contrôle compare le réalisé au prévisionnel, explique les écarts et propose une action corrective.'],
    ['Analyser une facture et identifier les informations utiles.','Classer des éléments en actif, passif, charges ou produits.','Construire un budget simple et commenter un écart.']),
  _SeriesUnit('G3','Techniques commerciales et marketing','store',SchoolTrack.technicalTertiary,
    ['Comprendre le besoin du client','Présenter une offre commerciale','Suivre une vente et la relation client'],
    ['La découverte du besoin repose sur l’écoute, les questions ouvertes et la reformulation.','Une offre présente le produit, ses avantages vérifiables, son prix, ses conditions et les limites de la promesse commerciale.','Le suivi vérifie commande, livraison, paiement et satisfaction. Les données clients sont traitées avec discrétion.'],
    ['Préparer des questions pour découvrir un besoin.','Comparer deux offres avec des critères objectifs.','Compléter une fiche de suivi et traiter une réclamation simple.']),
  _SeriesUnit('E','Génie mécanique','settings',SchoolTrack.technicalIndustrial,
    ['Lire un dessin technique','Mesurer et contrôler une pièce','Préparer une gamme de fabrication'],
    ['Un dessin technique utilise vues, coupes, échelles et cotations. La lecture commence par le cartouche, les vues et les dimensions.','Une mesure exige un instrument adapté, une mise en position correcte et une lecture attentive. Le résultat se compare à la cote et à sa tolérance.','Une gamme décrit l’ordre des opérations, les machines, les outils, les contrôles et les consignes de sécurité.'],
    ['Identifier les vues et cotes d’un dessin simple.','Choisir un instrument et noter une mesure.','Ordonner les opérations de fabrication d’une pièce élémentaire.']),
  _SeriesUnit('F1','Construction mécanique et fabrication','wrench',SchoolTrack.technicalIndustrial,
    ['Identifier les procédés de fabrication','Préparer une opération d’usinage','Contrôler la qualité dimensionnelle'],
    ['Le procédé dépend de la forme, du matériau, de la quantité, de la précision et des moyens disponibles.','Avant l’usinage, vérifier plan, matière, montage, outil, paramètres prescrits et protections. Respecter les consignes de sécurité.','Le contrôle compare les dimensions mesurées aux spécifications. Une non-conformité est isolée et signalée.'],
    ['Associer des pièces simples à un procédé adapté.','Établir une fiche de préparation d’usinage.','Remplir une fiche de contrôle dimensionnel.']),
  _SeriesUnit('F2','Électronique','cpu',SchoolTrack.technicalIndustrial,
    ['Reconnaître les grandeurs électriques','Lire un schéma électronique','Tester un circuit basse tension'],
    ['La tension se mesure en volts, le courant en ampères et la résistance en ohms. La loi d’Ohm donne U = R × I pour un conducteur ohmique.','Un schéma représente les composants par des symboles et leurs connexions. Repérer alimentation, masse et composants avant le montage.','Un test suit une procédure encadrée en basse tension. Respecter polarités et limites des appareils.'],
    ['Calculer une grandeur avec la loi d’Ohm.','Repérer alimentation, résistance et LED sur un schéma.','Décrire une vérification sécurisée d’un circuit pédagogique.']),
  _SeriesUnit('F3','Électrotechnique','zap',SchoolTrack.technicalIndustrial,
    ['Comprendre les circuits électriques','Lire un schéma de commande','Prévenir les risques électriques'],
    ['Un circuit comprend source, conducteurs, récepteurs et protections. Identifier les grandeurs et le type de courant.','Un schéma de commande distingue organes de commande, protection et puissance. Suivre les liaisons sans improviser de câblage.','La prévention impose consignation et vérification d’absence de tension par une personne habilitée. Un élève ne travaille jamais sur une installation sous tension.'],
    ['Classer les composants selon leur fonction.','Suivre le chemin fonctionnel d’un schéma didactique.','Énumérer les étapes de prévention avant intervention.']),
  _SeriesUnit('F4','Génie civil et construction','building',SchoolTrack.technicalIndustrial,
    ['Lire un plan de bâtiment','Identifier les matériaux','Préparer un métré élémentaire'],
    ['Un plan comporte échelle, cotations, légende, axes et repères. Distinguer plan, coupe et façade.','Les matériaux se choisissent selon leurs propriétés, leur usage, leur durabilité et les prescriptions du projet.','Un métré quantifie les ouvrages à partir des dimensions du plan. Indiquer unité, formule, dimensions et hypothèses.'],
    ['Repérer pièces, ouvertures et dimensions sur un plan.','Comparer les usages du béton, de l’acier, du bois et des blocs.','Calculer une surface à partir de dimensions fournies.']),
  _SeriesUnit('Ti/1','Chaudronnerie et tuyauterie','flame',SchoolTrack.technicalIndustrial,
    ['Lire un dessin de chaudronnerie','Identifier tôles et assemblages','Préparer une opération de traçage'],
    ['Repérer vues, coupes, épaisseurs, diamètres, rayons, développés et symboles d’assemblage.','Le choix d’une tôle dépend du matériau, de l’épaisseur, de la forme et de l’usage. Signaler les défauts matière.','Le traçage reporte les dimensions du plan sur la matière. Les contrôles précèdent toute découpe ou opération à risque.'],
    ['Relever les dimensions utiles sur un dessin simple.','Identifier les informations nécessaires au choix d’une tôle.','Préparer une fiche de traçage et ses contrôles.']),
];

String _professionalCase(_SeriesUnit u, SchoolLevel level, int i) {
  const cases = <String, List<String>>{
    'G1': ['Un secrétariat reçoit trois demandes urgentes avant une réunion : préparer les dossiers, confirmer la salle et transmettre un compte rendu. Il faut organiser les priorités et tracer les tâches.','Une entreprise répond à un fournisseur après un retard de livraison. Le courrier doit être factuel, structuré et relu avant signature.','Un service archive des contrats papier et numériques. Les collègues doivent retrouver le bon document sans exposer les informations confidentielles.'],
    'G2': ['Une boutique reçoit une facture d’achat et un justificatif de règlement. Il faut contrôler les pièces avant l’enregistrement comptable.','Une entreprise prépare son bilan. Il faut distinguer patrimoine, dettes, charges et produits à partir des éléments fournis.','Le responsable compare le budget mensuel aux dépenses réelles. Il doit expliquer un écart et proposer une mesure de gestion.'],
    'G3': ['Un client cherche un téléphone adapté à son budget et à ses usages. Le vendeur doit questionner, reformuler et éviter les promesses non vérifiées.','Deux fournisseurs proposent des prix, garanties et délais différents. Il faut construire une offre transparente et justifier le choix.','Un client signale une livraison incomplète. Le service commercial vérifie la commande, propose une solution et consigne le suivi.'],
    'E': ['Un atelier reçoit le dessin d’une pièce. Il faut repérer le cartouche, les vues, les cotes et les informations manquantes.','Une pièce usinée doit être contrôlée avec un instrument adapté et comparée à la cote et à la tolérance du plan.','Un chef d’atelier demande une gamme de fabrication : ordonner les opérations, les moyens et les contrôles.'],
    'F1': ['Un atelier fabrique des supports métalliques. Il faut choisir un procédé cohérent avec la forme, la matière et la précision demandée.','Avant un usinage, l’opérateur prépare la machine, la pièce et l’outil selon la fiche de travail et les consignes.','Le contrôle final révèle une dimension hors tolérance. La pièce est isolée, le défaut signalé et la décision documentée.'],
    'F2': ['Sur un circuit pédagogique basse tension, l’élève calcule une grandeur électrique à partir des valeurs indiquées et vérifie l’unité.','Un schéma comporte une alimentation, une résistance et une LED. Il faut identifier symboles, connexions et polarité avant le montage pédagogique.','Une maquette basse tension ne fonctionne pas. Il faut suivre un diagnostic avec un appareil adapté, sans dépasser ses limites.'],
    'F3': ['Un schéma didactique présente une source, une protection et un récepteur. Il faut expliquer le rôle de chaque élément.','Une commande de moteur est représentée. Il faut distinguer commande, protection et puissance en suivant le schéma.','Une intervention est prévue sur une installation. La consignation et la vérification d’absence de tension relèvent d’une personne habilitée.'],
    'F4': ['Un plan de maison est remis à l’équipe. Il faut repérer l’échelle, les dimensions, les ouvertures, le plan, la coupe et la façade.','Un projet de construction exige un choix de matériaux selon l’usage, les propriétés, la durabilité et les prescriptions.','Le conducteur de travaux prépare un métré à partir d’un plan coté. Chaque quantité précise unité, formule et hypothèses.'],
    'Ti/1': ['Un dessin de chaudronnerie indique des vues, une épaisseur et des dimensions. Il faut relever les informations avant préparation.','Un atelier sélectionne une tôle selon le matériau, l’épaisseur, l’usage et l’état de la matière.','Avant découpe, le traçage est contrôlé à partir du plan. Dimensions et repères sont vérifiés avant toute opération à risque.'],
  };
  final base = cases[u.series]![i];
  final task = level == SchoolLevel.seconde
      ? 'Travail demandé : repérer les informations et nommer les outils ou documents utiles.'
      : level == SchoolLevel.premiere
          ? 'Travail demandé : proposer une méthode ordonnée et justifier les choix.'
          : 'Travail demandé : analyser les contraintes, prévoir les contrôles et traiter une anomalie.';
  return '$base $task';
}

String _caseAction(_SeriesUnit u, int i) {
  const actions = <String, List<String>>{
    'G1': ['Classer les demandes selon leur urgence et leur importance, puis établir une liste de suivi.','Rédiger une réponse factuelle, structurée, relue et soumise à validation avant envoi.','Créer un classement avec dates, noms explicites, droits d’accès et règles de confidentialité.'],
    'G2': ['Vérifier la facture et le justificatif, rapprocher les montants et transmettre les pièces pour saisie.','Classer chaque élément dans la bonne rubrique du bilan ou du compte de résultat avant vérification de l’équilibre.','Comparer prévu et réalisé, chiffrer l’écart à partir des données et proposer une correction argumentée.'],
    'G3': ['Questionner le client sur son budget et ses usages, reformuler son besoin puis présenter des caractéristiques vérifiables.','Comparer prix, garantie, délai et conditions, puis présenter clairement les avantages et limites de l’offre.','Contrôler la commande et le bon de livraison, enregistrer la réclamation et suivre la solution convenue.'],
    'E': ['Lire le cartouche puis identifier vues, cotations et tolérances avant de préparer la fabrication.','Mesurer avec l’instrument adapté, noter le résultat et le comparer à la tolérance du plan.','Ordonner les opérations, associer les moyens nécessaires et prévoir les contrôles à chaque étape.'],
    'F1': ['Comparer matière, géométrie, quantité et précision demandée avant de choisir le procédé de fabrication.','Vérifier la fiche, le montage, l’outil et les protections selon les consignes de l’atelier avant l’usinage.','Isoler la pièce non conforme, consigner la mesure et signaler le défaut au responsable.'],
    'F2': ['Identifier les données, choisir la relation électrique adaptée, calculer puis vérifier l’unité.','Repérer les symboles et suivre les connexions du schéma en respectant la polarité indiquée.','Suivre la procédure de diagnostic basse tension avec un appareil réglé et utilisé dans ses limites.'],
    'F3': ['Identifier source, protection et récepteur puis expliquer le rôle de chacun à partir du schéma.','Suivre séparément les circuits de commande et de puissance et repérer les organes de protection.','Faire appliquer la consignation et la vérification d’absence de tension par une personne habilitée.'],
    'F4': ['Lire l’échelle et les cotations puis distinguer les informations du plan, de la coupe et de la façade.','Comparer les matériaux selon l’usage, les propriétés attendues, la durabilité et les prescriptions du projet.','Décomposer l’ouvrage, calculer les quantités avec unités et formules, puis expliciter les hypothèses du métré.'],
    'Ti/1': ['Relever vues, épaisseur, dimensions et symboles sur le dessin avant toute préparation.','Choisir la tôle en vérifiant matériau, épaisseur, usage et état de la matière.','Reporter les dimensions, contrôler les repères et faire vérifier le traçage avant toute découpe.'],
  };
  return actions[u.series]![i];
}

const _levels = <SchoolLevel>[SchoolLevel.seconde,SchoolLevel.premiere,SchoolLevel.terminale];
String _slug(String s) => s.toLowerCase().replaceAll('/', '_');

final technicalPreparationSubjects = <Subject>[
  for (final u in _units)
    for (final level in _levels)
      Subject(id:'technical_prep_' + _slug(u.series) + '_' + level.name,
        name:u.title + ' — ' + level.label + ' (parcours préparatoire)',
        iconName:u.icon,colorHex:'1976D2',level:level,track:u.track,series:u.series,totalChapters:3),
];
final technicalPreparationChapters = <Chapter>[
  for (final u in _units)
    for (final level in _levels)
      for (var i=0;i<3;i++)
        Chapter(id:'technical_prep_' + _slug(u.series) + '_' + level.name + '_chapter_' + (i+1).toString(),
          subjectId:'technical_prep_' + _slug(u.series) + '_' + level.name,
          title:u.topics[i],
          order:i+1,term:i+1,totalLessons:1),
];
final technicalPreparationLessons = <Lesson>[
  for (final u in _units)
    for (final level in _levels)
      for (var i=0;i<3;i++)
        Lesson(id:'technical_prep_' + _slug(u.series) + '_' + level.name + '_lesson_' + (i+1).toString(),
          chapterId:'technical_prep_' + _slug(u.series) + '_' + level.name + '_chapter_' + (i+1).toString(),
          title:u.topics[i],summary:_professionalCase(u,level,i),
          content:(level == SchoolLevel.seconde ? 'Seconde — découverte des notions et du vocabulaire. ' : level == SchoolLevel.premiere ? 'Première — application des méthodes et justification des choix. ' : 'Terminale — analyse d’une situation professionnelle et contrôle du résultat. ') + u.explanations[i] + '\n\nSituation professionnelle : ' + _professionalCase(u,level,i) + '\n\nMise en pratique : ' + u.practice[i] + '\n\nExplique les étapes, justifie tes choix et indique les règles de sécurité ou de contrôle applicables.',
          durationMinutes:20,keyPoints:[u.topics[i],u.practice[i],level == SchoolLevel.seconde ? 'Identifier et expliquer les notions.' : level == SchoolLevel.premiere ? 'Appliquer une méthode et justifier le choix.' : 'Analyser, contrôler et argumenter le résultat.']),
];
final technicalPreparationExercises = <Exercise>[
  for (final u in _units)
    for (final level in _levels)
      for (var i=0;i<3;i++)
        for (var q=0;q<3;q++)
          Exercise(id:'technical_prep_' + _slug(u.series) + '_' + level.name + '_exercise_' + (i+1).toString() + '_' + (q+1).toString(),
            lessonId:'technical_prep_' + _slug(u.series) + '_' + level.name + '_lesson_' + (i+1).toString(),
            question:q == 0
                ? 'Situation : ' + _professionalCase(u,level,i) + ' Quelle action convient pour « ' + u.topics[i] + ' » ?'
                : q == 1
                    ? 'Notion technique — quel principe faut-il comprendre pour « ' + u.topics[i] + ' » ?'
                    : 'Justification professionnelle — quelle démarche associe correctement « ' + u.topics[i] + ' » et son contrôle ?',
            options:[
              q == 1
                  ? u.explanations[i]
                  : q == 2
                      ? u.practice[i] + ' Puis vérifier le résultat à partir des documents, des critères et des règles de sécurité.'
                      : _caseAction(u,i),
              q == 1
                  ? 'Improviser sans identifier les notions, les documents ni les critères applicables.'
                  : 'Commencer directement sans préparation, vérification ni consigne de sécurité.',
              q == 1
                  ? 'Remplacer les règles techniques par une supposition non vérifiée.'
                  : 'Valider le travail sans mesurer, relire ou contrôler le résultat.',
            ],
            correctIndex:0,difficulty:level == SchoolLevel.seconde ? ExerciseDifficulty.easy : level == SchoolLevel.premiere ? ExerciseDifficulty.medium : ExerciseDifficulty.hard,
            explanation:q == 1
                ? 'Principe à retenir : ' + u.explanations[i] + ' Mise en pratique : ' + u.practice[i]
                : 'Démarche attendue : ' + u.practice[i] + ' ' + u.explanations[i] + ' Le contrôle des documents, des consignes et de la sécurité fait partie du travail.'),
];
