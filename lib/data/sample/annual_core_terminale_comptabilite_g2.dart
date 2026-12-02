import '../models/models.dart';

class AnnualTerminaleComptabiliteG2Unit {
  final int order;
  final String title, lessonId, lessonTitle, summary, content;
  final List<String> keyPoints;
  final List<Exercise> exercises;
  const AnnualTerminaleComptabiliteG2Unit({
    required this.order, required this.title, required this.lessonId,
    required this.lessonTitle, required this.summary, required this.content,
    required this.keyPoints, required this.exercises,
  });
  String get subjectId => 'core_compta_terminale_g2';
  String get chapterId => 'core_compta_terminale_g2_unit_$order';
}

const annualTerminaleComptabiliteG2Units = <AnnualTerminaleComptabiliteG2Unit>[
  AnnualTerminaleComptabiliteG2Unit(
    order:1,title:'Organisation comptable et pièces justificatives',
    lessonId:'core_compta_g2_tle_documents',
    lessonTitle:'Identifier et contrôler les documents comptables',
    summary:'Reconnaître les pièces justificatives et suivre le circuit de traitement comptable.',
    content:'La comptabilité enregistre les opérations d’une organisation à partir de pièces justificatives : facture, reçu, ticket, relevé bancaire, bulletin de paie ou pièce de caisse. Avant toute saisie, il faut contrôler la date, les parties concernées, la nature de l’opération, les montants et les références. Le document est classé et conservé afin de permettre le contrôle et la traçabilité. Le journal enregistre les opérations dans l’ordre chronologique ; le grand-livre regroupe les mouvements par compte. Une écriture doit être équilibrée : le total des débits est égal au total des crédits. Une pièce manquante ou incohérente doit être signalée et régularisée selon la procédure de l’entreprise, jamais remplacée par une estimation inventée.',
    keyPoints:['Toute écriture doit être appuyée par une pièce justificative','Le journal suit l’ordre chronologique','Total débit = total crédit'],
    exercises:[
      Exercise(id:'core_compta_g2_doc_1',lessonId:'core_compta_g2_tle_documents',question:'Quel document justifie normalement un achat auprès d’un fournisseur ?',options:['Une facture','Un calendrier','Une carte géographique'],correctIndex:0,explanation:'La facture décrit l’opération commerciale et ses montants.'),
      Exercise(id:'core_compta_g2_doc_2',lessonId:'core_compta_g2_tle_documents',question:'Le journal comptable classe les opérations…',options:['Par ordre chronologique','Par couleur','Par ordre alphabétique des clients uniquement'],correctIndex:0,explanation:'Le journal enregistre les opérations dans leur ordre de date.'),
      Exercise(id:'core_compta_g2_doc_3',lessonId:'core_compta_g2_tle_documents',question:'Dans une écriture équilibrée…',options:['Le total débit égale le total crédit','Le débit est toujours supérieur','Le crédit est toujours nul'],correctIndex:0,explanation:'L’équilibre débit-crédit est une règle fondamentale de la partie double.')
    ]),
  AnnualTerminaleComptabiliteG2Unit(
    order:2,title:'Bilan et patrimoine de l’entreprise',
    lessonId:'core_compta_g2_tle_bilan',
    lessonTitle:'Construire et lire un bilan simplifié',
    summary:'Classer les éléments du patrimoine entre actif et passif et vérifier l’équilibre du bilan.',
    content:'Le bilan présente le patrimoine de l’entreprise à une date donnée. L’actif regroupe les emplois et les ressources économiques contrôlées : immobilisations, stocks, créances, disponibilités. Le passif présente les ressources qui financent l’actif : capitaux propres et dettes. Dans un bilan équilibré, total de l’actif = total du passif. Les immobilisations sont destinées à servir durablement l’activité ; les stocks et créances relèvent généralement de l’actif circulant ; la caisse et la banque représentent des disponibilités. Il faut distinguer une dette fournisseur, qui est une obligation envers un tiers, d’une créance client, qui est une somme à recevoir.',
    keyPoints:['Le bilan décrit une situation à une date précise','Actif : emplois ; passif : ressources','Total actif = total passif'],
    exercises:[
      Exercise(id:'core_compta_g2_bil_1',lessonId:'core_compta_g2_tle_bilan',question:'Une créance client figure normalement…',options:['À l’actif','Au passif','Dans les capitaux propres'],correctIndex:0,explanation:'La créance est une somme que l’entreprise doit recevoir.'),
      Exercise(id:'core_compta_g2_bil_2',lessonId:'core_compta_g2_tle_bilan',question:'Le bilan est établi…',options:['À une date donnée','Pour chaque phrase prononcée','Sans indiquer de période ou de date'],correctIndex:0,explanation:'Le bilan est une photographie du patrimoine à une date donnée.'),
      Exercise(id:'core_compta_g2_bil_3',lessonId:'core_compta_g2_tle_bilan',question:'Dans un bilan équilibré, on a…',options:['Actif = passif','Actif = chiffre d’affaires','Passif = caisse uniquement'],correctIndex:0,explanation:'Le total des emplois est égal au total des ressources.')
    ]),
  AnnualTerminaleComptabiliteG2Unit(
    order:3,title:'Comptes de gestion et résultat',
    lessonId:'core_compta_g2_tle_resultat',
    lessonTitle:'Déterminer le résultat de l’exercice',
    summary:'Distinguer charges et produits et calculer bénéfice ou perte.',
    content:'Le compte de résultat récapitule les charges et les produits d’une période. Les charges correspondent aux consommations et coûts supportés pour l’activité : achats consommés, salaires, loyers, transports ou charges financières. Les produits correspondent aux ressources générées : ventes, prestations et autres produits. Le résultat est égal au total des produits moins le total des charges. Si les produits dépassent les charges, l’entreprise réalise un bénéfice ; si les charges dépassent les produits, elle enregistre une perte. Le résultat ne doit pas être confondu avec la trésorerie : une vente à crédit peut créer un produit sans encaissement immédiat.',
    keyPoints:['Le compte de résultat concerne une période','Résultat = produits − charges','Bénéfice si produits > charges'],
    exercises:[
      Exercise(id:'core_compta_g2_res_1',lessonId:'core_compta_g2_tle_resultat',question:'Le résultat de l’exercice se calcule par…',options:['Produits − charges','Actif − stocks uniquement','Caisse + banque'],correctIndex:0,explanation:'Le résultat est la différence entre les produits et les charges.'),
      Exercise(id:'core_compta_g2_res_2',lessonId:'core_compta_g2_tle_resultat',question:'Une entreprise réalise un bénéfice lorsque…',options:['Les produits dépassent les charges','Les charges dépassent les produits','Elle ne vend rien'],correctIndex:0,explanation:'Un excédent des produits sur les charges constitue un bénéfice.'),
      Exercise(id:'core_compta_g2_res_3',lessonId:'core_compta_g2_tle_resultat',question:'Une vente à crédit peut augmenter le résultat sans…',options:['Encaissement immédiat','Facture','Client'],correctIndex:0,explanation:'La vente crée un produit et une créance même si le client paie plus tard.')
    ]),
  AnnualTerminaleComptabiliteG2Unit(
    order:4,title:'Facturation, réductions et TVA',
    lessonId:'core_compta_g2_tle_tva',
    lessonTitle:'Calculer le net à payer et enregistrer la TVA',
    summary:'Distinguer prix brut, réductions, base taxable, TVA et montant toutes taxes comprises.',
    content:'Une facture commerciale indique les biens ou services, les quantités, les prix et les conditions de vente. Les réductions commerciales sont appliquées selon leur ordre et les conditions convenues. Le montant hors taxes (HT) sert de base au calcul de la taxe sur la valeur ajoutée lorsque l’opération y est soumise. TVA = base HT × taux applicable ; TTC = HT + TVA. Le taux doit être celui prévu par la réglementation en vigueur pour l’opération concernée : il ne faut pas le deviner. Pour l’entreprise assujettie, la TVA collectée sur les ventes et la TVA déductible sur les achats sont suivies séparément, sous réserve des règles d’éligibilité et des justificatifs.',
    keyPoints:['TVA = base HT × taux applicable','TTC = HT + TVA','Vérifier le taux légal et les conditions de déduction'],
    exercises:[
      Exercise(id:'core_compta_g2_tva_1',lessonId:'core_compta_g2_tle_tva',question:'Si le montant HT est 50 000 F et le taux applicable 18 %, la TVA est…',options:['9 000 F','18 000 F','5 000 F'],correctIndex:0,explanation:'50 000 × 0,18 = 9 000 F. Le taux de 18 % est ici une donnée de l’exercice.'),
      Exercise(id:'core_compta_g2_tva_2',lessonId:'core_compta_g2_tle_tva',question:'Le montant TTC est égal à…',options:['HT + TVA','HT − quantité','TVA − HT'],correctIndex:0,explanation:'Le TTC comprend le montant hors taxes augmenté de la TVA.'),
      Exercise(id:'core_compta_g2_tva_3',lessonId:'core_compta_g2_tle_tva',question:'Quel taux de TVA faut-il appliquer dans un cas réel ?',options:['Le taux légal applicable à l’opération','Un taux choisi au hasard','Toujours zéro'],correctIndex:0,explanation:'Le taux dépend de la réglementation et de la nature de l’opération.')
    ]),
  AnnualTerminaleComptabiliteG2Unit(
    order:5,title:'Immobilisations et amortissements',
    lessonId:'core_compta_g2_tle_amortissement',
    lessonTitle:'Calculer un amortissement linéaire simple',
    summary:'Comprendre la répartition du coût amortissable sur la durée d’utilisation.',
    content:'Une immobilisation est un bien destiné à être utilisé durablement dans l’activité : matériel, mobilier, véhicule ou équipement. L’amortissement traduit la répartition systématique du montant amortissable sur la durée d’utilisation prévue, lorsque le bien est amortissable. En méthode linéaire, l’annuité annuelle constante est égale à la base amortissable divisée par la durée d’utilisation. Le taux linéaire correspondant est 100 % divisé par le nombre d’années. Pour une mise en service en cours d’exercice, le calcul peut être proratisé selon la convention et les règles applicables. La valeur résiduelle, la date de mise en service et les éléments exclus de l’amortissement doivent être examinés avant le calcul.',
    keyPoints:['L’amortissement répartit le montant amortissable','Annuité linéaire = base amortissable ÷ durée','Tenir compte de la date de mise en service'],
    exercises:[
      Exercise(id:'core_compta_g2_am_1',lessonId:'core_compta_g2_tle_amortissement',question:'Une base amortissable de 600 000 F sur 5 ans donne une annuité linéaire de…',options:['120 000 F','60 000 F','300 000 F'],correctIndex:0,explanation:'600 000 ÷ 5 = 120 000 F par an, hors prorata éventuel.'),
      Exercise(id:'core_compta_g2_am_2',lessonId:'core_compta_g2_tle_amortissement',question:'Le taux linéaire sur 4 ans est…',options:['25 %','4 %','40 %'],correctIndex:0,explanation:'100 % ÷ 4 = 25 % par an.'),
      Exercise(id:'core_compta_g2_am_3',lessonId:'core_compta_g2_tle_amortissement',question:'Pourquoi tenir compte de la date de mise en service ?',options:['Pour déterminer un éventuel prorata','Pour changer le nom du fournisseur','Pour supprimer la facture'],correctIndex:0,explanation:'Une mise en service en cours d’exercice peut conduire à calculer un prorata temporis.')
    ]),
  AnnualTerminaleComptabiliteG2Unit(
    order:6,title:'Rapprochement bancaire et contrôle',
    lessonId:'core_compta_g2_tle_rapprochement',
    lessonTitle:'Établir un rapprochement bancaire simplifié',
    summary:'Comparer le compte banque de l’entreprise et le relevé bancaire pour expliquer les écarts.',
    content:'Le rapprochement bancaire compare, à une même date, le compte banque tenu par l’entreprise et le relevé envoyé par la banque. Les soldes peuvent différer à cause des chèques émis non encore débités, des remises non encore créditées, des virements, frais ou intérêts enregistrés par la banque mais pas encore par l’entreprise. Il faut pointer les opérations communes, identifier les opérations en décalage et vérifier les montants. Les erreurs doivent être corrigées dans le compte concerné après justification. Le rapprochement permet d’expliquer l’écart ; il ne consiste pas à modifier arbitrairement le relevé bancaire.',
    keyPoints:['Comparer les deux documents à la même date','Pointer les opérations communes','Justifier chaque écart avant toute correction'],
    exercises:[
      Exercise(id:'core_compta_g2_rb_1',lessonId:'core_compta_g2_tle_rapprochement',question:'Un chèque émis mais non encore présenté peut expliquer…',options:['Un décalage entre les deux soldes','Une hausse automatique du capital','La disparition de la dette'],correctIndex:0,explanation:'L’entreprise a enregistré le chèque avant que la banque ne le débite.'),
      Exercise(id:'core_compta_g2_rb_2',lessonId:'core_compta_g2_tle_rapprochement',question:'Avant de corriger une différence, il faut…',options:['Identifier et justifier son origine','Modifier le relevé bancaire','Supprimer toutes les écritures'],correctIndex:0,explanation:'Chaque différence doit être expliquée par une opération ou une erreur vérifiée.'),
      Exercise(id:'core_compta_g2_rb_3',lessonId:'core_compta_g2_tle_rapprochement',question:'Le rapprochement bancaire compare…',options:['Le compte banque de l’entreprise et le relevé bancaire','Le stock et les ventes uniquement','Les salaires et les congés'],correctIndex:0,explanation:'Il met en regard les deux suivis de la trésorerie bancaire.')
    ]),
];

final annualTerminaleComptabiliteG2Subject = Subject(
  id:'core_compta_terminale_g2',
  name:'Comptabilité — Terminale G2 (tertiaire)',
  iconName:'calculator',colorHex:'1565C0',level:SchoolLevel.terminale,
  track:SchoolTrack.technicalTertiary,series:'G2',
  totalChapters:annualTerminaleComptabiliteG2Units.length,
);
final annualTerminaleComptabiliteG2Chapters = annualTerminaleComptabiliteG2Units.map((unit)=>Chapter(
  id:unit.chapterId,subjectId:unit.subjectId,title:'Chapitre ${unit.order} — ${unit.title}',
  order:unit.order,term:termForAnnualUnit(unit.order,annualTerminaleComptabiliteG2Units.length),totalLessons:1,
)).toList();
final annualTerminaleComptabiliteG2Lessons = annualTerminaleComptabiliteG2Units.map((unit)=>Lesson(
  id:unit.lessonId,chapterId:unit.chapterId,title:unit.lessonTitle,
  summary:unit.summary,content:unit.content,keyPoints:unit.keyPoints,durationMinutes:45,
)).toList();
final annualTerminaleComptabiliteG2Exercises = annualTerminaleComptabiliteG2Units.expand((unit)=>unit.exercises).toList();
