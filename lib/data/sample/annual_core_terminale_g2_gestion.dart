import '../models/models.dart';

class AnnualTerminaleG2GestionUnit {
  final int order;
  final String title, lessonId, lessonTitle, summary, content;
  final List<String> keyPoints;
  final List<Exercise> exercises;
  const AnnualTerminaleG2GestionUnit({
    required this.order, required this.title, required this.lessonId,
    required this.lessonTitle, required this.summary, required this.content,
    required this.keyPoints, required this.exercises,
  });
  String get subjectId => 'core_gestion_terminale_g2';
  String get chapterId => 'core_gestion_terminale_g2_unit_$order';
}

final annualTerminaleG2GestionUnits = <AnnualTerminaleG2GestionUnit>[
  AnnualTerminaleG2GestionUnit(
    order: 1,
    title: 'Gestion des stocks et inventaire',
    lessonId: 'core_gestion_g2_tle_stocks',
    lessonTitle: 'Suivre les entrées, sorties et niveaux de stock',
    summary: 'Comprendre la fiche de stock, l’inventaire et les méthodes de valorisation.',
    content: 'Le stock regroupe les marchandises, matières et fournitures détenues par l’entreprise. Chaque entrée et chaque sortie doit être appuyée par un document et enregistrée sur une fiche de stock avec la date, la quantité et le motif. Le stock théorique résulte des mouvements enregistrés ; l’inventaire physique consiste à compter réellement les articles. L’écart entre stock théorique et stock physique doit être recherché et justifié avant régularisation. Selon les règles comptables applicables, les sorties peuvent être valorisées par une méthode autorisée, par exemple le coût moyen pondéré ou le premier entré-premier sorti. Il faut appliquer une méthode cohérente et ne pas mélanger les quantités physiques et les valeurs monétaires.',
    keyPoints: ['Tracer chaque entrée et chaque sortie', 'Comparer le stock théorique au comptage physique', 'Justifier les écarts avant régularisation'],
    exercises: [
      Exercise(id:'core_gestion_g2_stock_1',lessonId:'core_gestion_g2_tle_stocks',question:'Quel document permet de suivre les mouvements d’un article ?',options:['La fiche de stock','Le bulletin météo','Le carnet de présence'],correctIndex:0,explanation:'La fiche de stock retrace les entrées, sorties et quantités disponibles.'),
      Exercise(id:'core_gestion_g2_stock_2',lessonId:'core_gestion_g2_tle_stocks',question:'L’inventaire physique consiste à…',options:['Compter réellement les articles','Estimer les ventes futures','Modifier les factures'],correctIndex:0,explanation:'Il s’agit de compter les biens effectivement présents.'),
      Exercise(id:'core_gestion_g2_stock_3',lessonId:'core_gestion_g2_tle_stocks',question:'Que faire lorsqu’un écart apparaît entre stock théorique et physique ?',options:['Rechercher et justifier son origine','L’effacer sans contrôle','Changer arbitrairement les quantités'],correctIndex:0,explanation:'L’écart doit être analysé et documenté avant toute régularisation.'),
    ],
  ),
  AnnualTerminaleG2GestionUnit(
    order: 2,
    title: 'Coûts et prix de revient',
    lessonId: 'core_gestion_g2_tle_couts',
    lessonTitle: 'Calculer un coût d’achat et un coût de revient simplifiés',
    summary: 'Classer les charges et calculer le coût d’achat, le coût de production et le coût de revient.',
    content: 'Le calcul des coûts aide l’entreprise à connaître ce que lui coûte une activité ou un produit. Le coût d’achat peut comprendre le prix d’achat et les frais directement liés à l’approvisionnement, après prise en compte des réductions commerciales. Pour une entreprise qui transforme des matières, le coût de production comprend les matières consommées et les charges de production retenues. Le coût de revient regroupe les coûts supportés jusqu’au stade considéré, notamment les coûts de distribution lorsqu’ils sont intégrés. La marge commerciale se calcule en comparant le prix de vente et le coût d’achat des marchandises vendues. Les charges doivent être classées sans compter deux fois le même élément.',
    keyPoints: ['Identifier les charges liées à chaque étape', 'Coût de revient = ensemble des coûts retenus', 'Marge = prix de vente − coût correspondant'],
    exercises: [
      Exercise(id:'core_gestion_g2_cout_1',lessonId:'core_gestion_g2_tle_couts',question:'Le coût d’achat d’une marchandise tient compte…',options:['Du prix d’achat et des frais d’approvisionnement retenus','Uniquement du salaire du directeur','Du bénéfice de l’année suivante'],correctIndex:0,explanation:'Le coût d’achat inclut le prix d’achat et les frais d’acquisition retenus.'),
      Exercise(id:'core_gestion_g2_cout_2',lessonId:'core_gestion_g2_tle_couts',question:'Une marge commerciale simplifiée est égale à…',options:['Prix de vente − coût d’achat','Stock final + caisse','TVA − quantité'],correctIndex:0,explanation:'La marge compare le prix de vente au coût d’achat des marchandises vendues.'),
      Exercise(id:'core_gestion_g2_cout_3',lessonId:'core_gestion_g2_tle_couts',question:'Pourquoi classer les charges par étape ?',options:['Pour éviter les oublis et les doubles comptages','Pour supprimer les justificatifs','Pour modifier le prix légal'],correctIndex:0,explanation:'Un classement rigoureux rend le calcul du coût fiable.'),
    ],
  ),
  AnnualTerminaleG2GestionUnit(
    order: 3,
    title: 'Budget de trésorerie',
    lessonId: 'core_gestion_g2_tle_tresorerie',
    lessonTitle: 'Prévoir les encaissements et les décaissements',
    summary: 'Construire un budget périodique et repérer un besoin ou un excédent de trésorerie.',
    content: 'Le budget de trésorerie prévoit les encaissements et les décaissements sur une période, souvent mois par mois. Les encaissements peuvent provenir des ventes réglées comptant, des règlements de clients à crédit, d’emprunts ou d’apports. Les décaissements comprennent les paiements aux fournisseurs, les salaires, les impôts, les loyers et les investissements payés. La trésorerie finale prévisionnelle est égale à la trésorerie initiale augmentée des encaissements et diminuée des décaissements. Un solde négatif signale un besoin de financement à anticiper ; un solde positif constitue un excédent prévisionnel. Les dates réelles de paiement sont essentielles : une vente facturée n’est pas nécessairement encaissée le même mois.',
    keyPoints: ['Prévoir les flux à leurs dates d’encaissement ou de paiement', 'Solde final = solde initial + encaissements − décaissements', 'Anticiper les périodes de déficit'],
    exercises: [
      Exercise(id:'core_gestion_g2_tres_1',lessonId:'core_gestion_g2_tle_tresorerie',question:'Le budget de trésorerie prévoit principalement…',options:['Les encaissements et les décaissements','Les notes des élèves','Les quantités produites uniquement'],correctIndex:0,explanation:'Il prévoit les mouvements de liquidités sur une période.'),
      Exercise(id:'core_gestion_g2_tres_2',lessonId:'core_gestion_g2_tle_tresorerie',question:'Solde initial 80 000 F, encaissements 120 000 F, décaissements 150 000 F : le solde final est…',options:['50 000 F','110 000 F','350 000 F'],correctIndex:0,explanation:'80 000 + 120 000 − 150 000 = 50 000 F.'),
      Exercise(id:'core_gestion_g2_tres_3',lessonId:'core_gestion_g2_tle_tresorerie',question:'Une vente à crédit doit être inscrite au budget de trésorerie…',options:['À la date prévue de son encaissement','Toujours à la date de facturation','Jamais'],correctIndex:0,explanation:'Le budget de trésorerie suit les flux d’argent, donc la date prévue du règlement.'),
    ],
  ),
  AnnualTerminaleG2GestionUnit(
    order: 4,
    title: 'Gestion de la paie',
    lessonId: 'core_gestion_g2_tle_paie',
    lessonTitle: 'Lire un bulletin de paie simplifié',
    summary: 'Distinguer salaire brut, retenues salariales et salaire net.',
    content: 'Le bulletin de paie présente les éléments de rémunération d’un salarié pour une période. Le salaire brut peut comprendre le salaire de base et les éléments complémentaires dus. Des cotisations et retenues salariales sont ensuite déduites selon les textes applicables. Le net à payer correspond au montant effectivement versé après les retenues concernées et les éventuels ajustements. Les cotisations patronales sont supportées par l’employeur et ne doivent pas être confondues avec les retenues salariales. Les taux, plafonds, exonérations et mentions obligatoires dépendent de la réglementation en vigueur au Togo : un exercice doit fournir les données nécessaires et une paie réelle doit être vérifiée avec les textes à jour.',
    keyPoints: ['Distinguer brut, retenues et net à payer', 'Ne pas confondre cotisations salariales et patronales', 'Appliquer les taux et règles en vigueur'],
    exercises: [
      Exercise(id:'core_gestion_g2_paie_1',lessonId:'core_gestion_g2_tle_paie',question:'Le salaire net à payer est obtenu après…',options:['Déduction des retenues salariales applicables','Ajout des cotisations patronales au brut','Suppression du salaire de base'],correctIndex:0,explanation:'Le net à payer tient compte des retenues salariales applicables.'),
      Exercise(id:'core_gestion_g2_paie_2',lessonId:'core_gestion_g2_tle_paie',question:'Les cotisations patronales sont normalement supportées par…',options:['L’employeur','Le client du salarié','Le fournisseur du matériel'],correctIndex:0,explanation:'Elles constituent une charge de l’employeur et ne sont pas des retenues salariales.'),
      Exercise(id:'core_gestion_g2_paie_3',lessonId:'core_gestion_g2_tle_paie',question:'Pour établir une paie réelle au Togo, il faut vérifier…',options:['Les règles et taux en vigueur','Un taux choisi au hasard','Les taux d’un autre pays sans contrôle'],correctIndex:0,explanation:'Les paramètres de paie dépendent de la réglementation applicable et de sa date.'),
    ],
  ),
  AnnualTerminaleG2GestionUnit(
    order: 5,
    title: 'Documents et opérations commerciales',
    lessonId: 'core_gestion_g2_tle_documents',
    lessonTitle: 'Du devis à la facture et au règlement',
    summary: 'Suivre les étapes d’une opération commerciale et contrôler les documents.',
    content: 'Une opération commerciale peut commencer par une demande de prix ou un devis, puis se poursuivre par une commande, un bon de livraison et une facture. Le bon de commande formalise les biens ou services demandés ; le bon de livraison constate la remise des biens ; la facture précise les éléments facturés et les sommes dues. Le reçu ou la preuve bancaire permet ensuite de justifier le règlement. Les documents doivent être rapprochés : quantités commandées, quantités livrées et quantités facturées doivent être contrôlées. En cas d’anomalie, l’entreprise contacte le partenaire et conserve les pièces utiles à la correction.',
    keyPoints: ['Vérifier la concordance commande-livraison-facture', 'Conserver les preuves de règlement', 'Signaler toute anomalie avant validation'],
    exercises: [
      Exercise(id:'core_gestion_g2_doc_1',lessonId:'core_gestion_g2_tle_documents',question:'Quel document constate normalement la réception des marchandises ?',options:['Le bon de livraison','Le bulletin de paie','Le relevé des congés'],correctIndex:0,explanation:'Le bon de livraison permet de constater les biens remis et reçus.'),
      Exercise(id:'core_gestion_g2_doc_2',lessonId:'core_gestion_g2_tle_documents',question:'Avant de valider une facture fournisseur, il faut notamment comparer…',options:['La commande, la livraison et la facture','La météo et le calendrier','Les photos des employés'],correctIndex:0,explanation:'Le rapprochement vérifie que les biens et montants facturés correspondent à la commande et à la livraison.'),
      Exercise(id:'core_gestion_g2_doc_3',lessonId:'core_gestion_g2_tle_documents',question:'Une preuve de règlement sert à…',options:['Justifier le paiement effectué','Créer une commande future','Remplacer l’inventaire physique'],correctIndex:0,explanation:'Elle permet de démontrer que le paiement a été réalisé.'),
    ],
  ),
  AnnualTerminaleG2GestionUnit(
    order: 6,
    title: 'Analyse financière élémentaire',
    lessonId: 'core_gestion_g2_tle_analyse',
    lessonTitle: 'Interpréter quelques indicateurs simples',
    summary: 'Utiliser des indicateurs de liquidité, d’endettement et de rentabilité avec prudence.',
    content: 'L’analyse financière utilise les états comptables pour apprécier la situation d’une organisation. Le fonds de roulement, le besoin en fonds de roulement et la trésorerie nette aident à comprendre le financement du cycle d’exploitation. Un ratio de liquidité compare des éléments disponibles ou réalisables à court terme aux dettes à court terme, selon la formule retenue. Le taux d’endettement met en relation les dettes et une base de comparaison clairement définie. La rentabilité rapporte un résultat aux moyens ou aux ventes selon l’indicateur choisi. Un ratio ne suffit jamais à lui seul : il faut préciser sa formule, sa période, la qualité des données et comparer plusieurs exercices ou entreprises comparables.',
    keyPoints: ['Définir la formule avant de calculer un ratio', 'Comparer des données de même période', 'Interpréter plusieurs indicateurs ensemble'],
    exercises: [
      Exercise(id:'core_gestion_g2_an_1',lessonId:'core_gestion_g2_tle_analyse',question:'Avant de calculer un ratio, il faut…',options:['Définir précisément sa formule','Choisir les chiffres au hasard','Mélanger des périodes différentes'],correctIndex:0,explanation:'Un indicateur n’est interprétable que si sa formule et ses données sont claires.'),
      Exercise(id:'core_gestion_g2_an_2',lessonId:'core_gestion_g2_tle_analyse',question:'Pourquoi comparer plusieurs exercices ?',options:['Pour observer une évolution','Pour éviter de lire le bilan','Pour remplacer les justificatifs'],correctIndex:0,explanation:'La comparaison dans le temps aide à repérer les tendances.'),
      Exercise(id:'core_gestion_g2_an_3',lessonId:'core_gestion_g2_tle_analyse',question:'Un ratio isolé permet-il toujours de conclure sur la santé d’une entreprise ?',options:['Non, il faut le replacer dans son contexte','Oui, dans tous les cas','Seulement si le chiffre est entier'],correctIndex:0,explanation:'Les ratios se complètent et doivent être interprétés avec le contexte et la qualité des données.'),
    ],
  ),
];

final annualTerminaleG2GestionSubject = Subject(
  id: 'core_gestion_terminale_g2',
  name: 'Gestion — Terminale G2 (tertiaire)',
  iconName: 'briefcase',
  colorHex: '1565C0',
  level: SchoolLevel.terminale,
  track: SchoolTrack.technicalTertiary,
  series: 'G2',
  totalChapters: annualTerminaleG2GestionUnits.length,
);
final annualTerminaleG2GestionChapters = annualTerminaleG2GestionUnits.map((unit) => Chapter(
  id: unit.chapterId,
  subjectId: unit.subjectId,
  title: 'Chapitre ${unit.order} — ${unit.title}',
  order: unit.order,
  term: termForAnnualUnit(unit.order, annualTerminaleG2GestionUnits.length),
  totalLessons: 1,
)).toList();
final annualTerminaleG2GestionLessons = annualTerminaleG2GestionUnits.map((unit) => Lesson(
  id: unit.lessonId,
  chapterId: unit.chapterId,
  title: unit.lessonTitle,
  summary: unit.summary,
  content: unit.content,
  keyPoints: unit.keyPoints,
  durationMinutes: 45,
)).toList();
final annualTerminaleG2GestionExercises = annualTerminaleG2GestionUnits.expand((unit) => unit.exercises).toList();
