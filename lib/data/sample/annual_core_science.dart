import '../models/models.dart';

class AnnualScienceUnit {
  final SchoolLevel level;
  final String code, title, lessonId, lessonTitle, summary, content;
  final int unitOrder;
  final List<String> keyPoints;
  final List<Exercise> exercises;
  const AnnualScienceUnit({
    required this.level, required this.code, required this.unitOrder,
    required this.title, required this.lessonId, required this.lessonTitle,
    required this.summary, required this.content, required this.keyPoints,
    required this.exercises,
  });
  String get subjectId => switch (level) { SchoolLevel.cp1 => 'cp1_eveil', SchoolLevel.cp2 => 'cp2_eveil', SchoolLevel.ce1 => 'ce1_eveil', SchoolLevel.ce2 => 'ce2_eveil', SchoolLevel.cm1 => 'cm1_sci', SchoolLevel.cm2 => 'cm2_sci', _ => 'core_science_$code' };
  String get chapterId => 'core_science_${code}_unit_${unitOrder}';
}

const annualScienceUnits = <AnnualScienceUnit>[
  AnnualScienceUnit(level: SchoolLevel.cp1, code: 'cp1', unitOrder: 1, title: 'Les êtres vivants et les objets non vivants',
    lessonId: 'core_sc_cp1_living', lessonTitle: 'Les êtres vivants qui nous entourent',
    summary: 'Reconnaître quelques êtres vivants et objets non vivants.',
    content: 'Un être vivant a besoin de nourriture, d’eau et d’air et il peut grandir. Les personnes, les animaux et les plantes sont des êtres vivants. Une pierre, une chaise et un crayon sont des objets non vivants. Observe avec attention et ne fais jamais de mal aux êtres vivants.',
    keyPoints: ['Les personnes, les animaux et les plantes sont des êtres vivants', 'Une pierre et une chaise sont des objets non vivants', 'Les êtres vivants grandissent et ont besoin de soins'],
    exercises: [
      Exercise(id:'core_sc_cp1_l1',lessonId:'core_sc_cp1_living',question:'Lequel de ces éléments est un être vivant ?',options:['A plant','A stone','A chair'],correctIndex:0,explanation:'Une plante est un être vivant.'),
      Exercise(id:'core_sc_cp1_l2',lessonId:'core_sc_cp1_living',question:'Lequel de ces éléments n’est pas vivant ?',options:['A goat','A tree','A pencil'],correctIndex:2,explanation:'Un crayon est un objet non vivant.'),
      Exercise(id:'core_sc_cp1_l3',lessonId:'core_sc_cp1_living',question:'Que peut faire un être vivant ?',options:['Grow','Become a chair','N’ont jamais besoin d’eau'],correctIndex:0,explanation:'Les êtres vivants grandissent et ont des besoins.'),
    ]),
  AnnualScienceUnit(level: SchoolLevel.cp1, code: 'cp1', unitOrder: 2, title: 'L’hygiène personnelle',
    lessonId: 'core_sc_cp1_hygiene', lessonTitle: 'Garder mon corps propre',
    summary: 'Adopter des gestes simples d’hygiène au quotidien.',
    content: 'Lave-toi les mains avec de l’eau propre et du savon avant de manger et après être allé aux toilettes. Brosse-toi les dents chaque jour. Garde tes ongles propres et porte des vêtements propres. Si tu te sens malade, préviens un adulte de confiance.',
    keyPoints: ['Se laver les mains avec du savon', 'Brush teeth daily', 'Prévenir un adulte lorsqu’on est malade'],
    exercises: [
      Exercise(id:'core_sc_cp1_h1',lessonId:'core_sc_cp1_hygiene',question:'Avec quoi faut-il se laver les mains ?',options:['De l’eau et du savon','Dust','Oil'],correctIndex:0,explanation:'L’eau et le savon aident à nettoyer les mains.'),
      Exercise(id:'core_sc_cp1_h2',lessonId:'core_sc_cp1_hygiene',question:'À quels moments faut-il se laver les mains ?',options:['Before eating','Never','Une seule fois par mois'],correctIndex:0,explanation:'Il faut se laver les mains avant de manger.'),
      Exercise(id:'core_sc_cp1_h3',lessonId:'core_sc_cp1_hygiene',question:'Qu’est-ce qui aide à garder les dents propres ?',options:['Brushing','Eating sand','Never washing'],correctIndex:0,explanation:'Le brossage régulier aide à garder les dents propres.'),
    ]),
  AnnualScienceUnit(level: SchoolLevel.cp2, code: 'cp2', unitOrder: 1, title: 'Les besoins des plantes et des animaux',
    lessonId: 'core_sc_cp2_needs', lessonTitle: 'Les besoins des êtres vivants',
    summary: 'Comparer les besoins essentiels des plantes et des animaux.',
    content: 'Les plantes ont besoin d’eau, d’air, de lumière et d’un sol adapté pour grandir. Les animaux ont besoin d’eau, de nourriture, d’air et d’un abri. Les besoins varient selon les êtres vivants. Nous devons protéger les plantes et les animaux de notre environnement.',
    keyPoints: ['Les plantes ont besoin d’eau et de lumière', 'Les animaux ont besoin de nourriture et d’eau', 'Les êtres vivants ont besoin d’un environnement adapté'],
    exercises: [
      Exercise(id:'core_sc_cp2_n1',lessonId:'core_sc_cp2_needs',question:'De quoi une plante verte a-t-elle besoin pour grandir ?',options:['De l’eau et de la lumière','Du plastique uniquement','No air'],correctIndex:0,explanation:'L’eau et la lumière sont nécessaires à la croissance des plantes.'),
      Exercise(id:'core_sc_cp2_n2',lessonId:'core_sc_cp2_needs',question:'De quoi un animal a-t-il besoin ?',options:['De la nourriture et de l’eau','Une pierre uniquement','No air'],correctIndex:0,explanation:'Les animaux ont besoin de nourriture et d’eau.'),
      Exercise(id:'core_sc_cp2_n3',lessonId:'core_sc_cp2_needs',question:'Comment devons-nous traiter les êtres vivants ?',options:['Protect them','Destroy them','Gazeuxpiller leur eau'],correctIndex:0,explanation:'Il faut protéger les êtres vivants.'),
    ]),
  AnnualScienceUnit(level: SchoolLevel.cp2, code: 'cp2', unitOrder: 2, title: 'L’eau propre',
    lessonId: 'core_sc_cp2_water', lessonTitle: 'L’eau et la propreté',
    summary: 'Comprendre l’importance de l’eau propre et éviter de la polluer.',
    content: 'Nous utilisons l’eau pour boire, cuisiner, nous laver et arroser les plantes. L’eau destinée à la boisson doit être potable. Garde les puits et les récipients propres, couvre l’eau stockée et ne jette jamais de déchets dans les rivières ou les puits. Si l’eau n’est pas sûre, demande à un adulte comment la rendre potable.',
    keyPoints: ['L’eau est nécessaire chaque jour', 'Conserver l’eau de boisson propre et couverte', 'Do not pollute rivers or wells'],
    exercises: [
      Exercise(id:'core_sc_cp2_w1',lessonId:'core_sc_cp2_water',question:'Pourquoi avons-nous besoin d’eau ?',options:['Pour boire et se laver','To make rubbish','To pollute wells'],correctIndex:0,explanation:'L’eau sert notamment à boire et à se laver.'),
      Exercise(id:'core_sc_cp2_w2',lessonId:'core_sc_cp2_water',question:'Comment faut-il conserver l’eau destinée à la boisson ?',options:['In a clean covered container','Ouvert près des déchets','In a dirty bucket'],correctIndex:0,explanation:'Un récipient propre et couvert protège l’eau.'),
      Exercise(id:'core_sc_cp2_w3',lessonId:'core_sc_cp2_water',question:'Que ne faut-il jamais jeter dans un puits ?',options:['Rubbish','L’eau propre','A clean cover'],correctIndex:0,explanation:'Les déchets peuvent contaminer l’eau.'),
    ]),
  AnnualScienceUnit(level: SchoolLevel.ce1, code: 'ce1', unitOrder: 1, title: 'Les parties d’une plante',
    lessonId: 'core_sc_ce1_plant', lessonTitle: 'Découvrir une plante',
    summary: 'Identifier les principales parties d’une plante.',
    content: 'Une plante à fleurs possède généralement des racines, une tige et des feuilles, parfois aussi des fleurs, des fruits et des graines. Les racines fixent la plante et absorbent l’eau. La tige soutient la plante. Les feuilles utilisent la lumière du Soleil pour participer à la fabrication de la matière nutritive.',
    keyPoints: ['Les racines absorbent l’eau et fixent la plante', 'La tige soutient la plante', 'Les feuilles utilisent la lumière du Soleil pour fabriquer la matière nutritive'],
    exercises: [
      Exercise(id:'core_sc_ce1_p1',lessonId:'core_sc_ce1_plant',question:'Quelle partie absorbe l’eau du sol ?',options:['Les racines','Flower','Fruit'],correctIndex:0,explanation:'Les racines absorbent l’eau du sol.'),
      Exercise(id:'core_sc_ce1_p2',lessonId:'core_sc_ce1_plant',question:'Quelle partie soutient la plante ?',options:['La tige','Seed','Un pétale uniquement'],correctIndex:0,explanation:'La tige soutient la plante.'),
      Exercise(id:'core_sc_ce1_p3',lessonId:'core_sc_ce1_plant',question:'Quelle partie utilise la lumière du Soleil pour fabriquer la nourriture de la plante ?',options:['Les feuilles','Les racines only','Le fruit uniquement'],correctIndex:0,explanation:'Les feuilles participent à la fabrication de la nourriture de la plante.'),
    ]),
  AnnualScienceUnit(level: SchoolLevel.ce1, code: 'ce1', unitOrder: 2, title: 'Les cinq sens',
    lessonId: 'core_sc_ce1_senses', lessonTitle: 'Découvrir mes cinq sens',
    summary: 'Relier les cinq sens aux organes correspondants.',
    content: 'Nous utilisons les yeux pour voir, les oreilles pour entendre, le nez pour sentir les odeurs, la langue pour goûter et la peau pour toucher. Les sens nous renseignent sur notre environnement. Protège-les : évite les sons trop forts et ne mets jamais d’objet dangereux dans tes yeux ou tes oreilles.',
    keyPoints: ['Yeux : la vue', 'Oreilles : l’ouïe', 'Nez : l’odorat', 'Langue : le goût', 'Peau : le toucher'],
    exercises: [
      Exercise(id:'core_sc_ce1_s1',lessonId:'core_sc_ce1_senses',question:'Quel organe permet d’entendre ?',options:['Ears','Eyes','Nose'],correctIndex:0,explanation:'Les oreilles permettent d’entendre.'),
      Exercise(id:'core_sc_ce1_s2',lessonId:'core_sc_ce1_senses',question:'Quel sens fait intervenir le nez ?',options:['L’odorat','La vue','L’ouïe'],correctIndex:0,explanation:'Le nez sert à sentir les odeurs.'),
      Exercise(id:'core_sc_ce1_s3',lessonId:'core_sc_ce1_senses',question:'Quel organe permet de sentir le contact ?',options:['Skin','Tongue','Ears'],correctIndex:0,explanation:'La peau permet de sentir le toucher.'),
    ]),
  AnnualScienceUnit(level: SchoolLevel.ce2, code: 'ce2', unitOrder: 1, title: 'Les états de l’eau',
    lessonId: 'core_sc_ce2_states', lessonTitle: 'Les changements d’état de l’eau',
    summary: 'Observer l’eau liquide, la glace et la vapeur.',
    content: 'L’eau existe à l’état liquide, solide ou gazeux. La glace est de l’eau solide. L’eau liquide coule. Lorsqu’on chauffe l’eau, une partie se transforme en vapeur d’eau. En se refroidissant, la vapeur peut former de petites gouttes. Ne manipule jamais de l’eau chaude sans l’aide d’un adulte.',
    keyPoints: ['La glace est de l’eau à l’état solide', 'L’eau liquide coule', 'Le chauffage peut produire de la vapeur d’eau', 'La manipulation de l’eau chaude nécessite l’aide d’un adulte'],
    exercises: [
      Exercise(id:'core_sc_ce2_st1',lessonId:'core_sc_ce2_states',question:'À quel état appartient la glace ?',options:['Solide','Liquide','Gazeux'],correctIndex:0,explanation:'La glace est de l’eau à l’état solide.'),
      Exercise(id:'core_sc_ce2_st2',lessonId:'core_sc_ce2_states',question:'Que peut-il se passer lorsqu’on chauffe l’eau ?',options:['It can become vapour','Elle devient du bois','It disappears forever'],correctIndex:0,explanation:'Le chauffage peut transformer l’eau liquide en vapeur.'),
      Exercise(id:'core_sc_ce2_st3',lessonId:'core_sc_ce2_states',question:'Qui doit aider à manipuler l’eau chaude ?',options:['An adult','A small child alone','Nobody'],correctIndex:0,explanation:'L’eau chaude peut brûler : un adulte doit aider.'),
    ]),
  AnnualScienceUnit(level: SchoolLevel.ce2, code: 'ce2', unitOrder: 2, title: 'Les matériaux et les objets',
    lessonId: 'core_sc_ce2_materials', lessonTitle: 'De quoi les objets sont-ils faits ?',
    summary: 'Reconnaître quelques matériaux et leurs propriétés.',
    content: 'Les objets sont fabriqués avec des matériaux comme le bois, le métal, le plastique, le verre, le papier et le tissu. Les matériaux ont différentes propriétés : certains sont durs, mous, souples, transparents ou imperméables. Choisis et réutilise les matériaux avec soin et en sécurité.',
    keyPoints: ['Le bois, le métal, le plastique, le verre, le papier et le tissu sont des matériaux', 'Materials have different properties', 'Réutiliser les matériaux lorsque c’est possible'],
    exercises: [
      Exercise(id:'core_sc_ce2_m1',lessonId:'core_sc_ce2_materials',question:'Quel matériau peut être transparent ?',options:['Le verre','Du tissu en coton uniquement','Soil'],correctIndex:0,explanation:'Le verre peut être transparent.'),
      Exercise(id:'core_sc_ce2_m2',lessonId:'core_sc_ce2_materials',question:'Quel matériau est souvent souple ?',options:['Le tissu','A stone block','A thick metal bar'],correctIndex:0,explanation:'Le tissu est souvent souple.'),
      Exercise(id:'core_sc_ce2_m3',lessonId:'core_sc_ce2_materials',question:'Quelle est une bonne manière d’utiliser les matériaux ?',options:['Réutiliser lorsque cela convient','Tout jeter dans l’eau','Burn plastic anywhere'],correctIndex:0,explanation:'Réutiliser les matériaux adaptés réduit les déchets.'),
    ]),
  AnnualScienceUnit(level: SchoolLevel.cm1, code: 'cm1', unitOrder: 1, title: 'Le cycle de l’eau',
    lessonId: 'core_sc_cm1_cycle', lessonTitle: 'Le cycle de l’eau',
    summary: 'Comprendre les principales étapes du cycle de l’eau.',
    content: 'Le Soleil chauffe l’eau des rivières, des lacs et de la mer. Une partie de l’eau s’évapore et monte sous forme de vapeur. En se refroidissant, la vapeur se condense et forme des nuages. L’eau retombe sur la Terre sous forme de pluie. Elle rejoint les rivières et peut s’accumuler de nouveau dans les lacs et la mer.',
    keyPoints: ['Évaporation : l’eau liquide devient de la vapeur', 'Condensation: vapour forms tiny drops', 'Précipitation : l’eau tombe sous forme de pluie'],
    exercises: [
      Exercise(id:'core_sc_cm1_c1',lessonId:'core_sc_cm1_cycle',question:'Quelle source d’énergie provoque l’évaporation ?',options:['Le Soleil','A stone','A book'],correctIndex:0,explanation:'Le Soleil chauffe l’eau et favorise l’évaporation.'),
      Exercise(id:'core_sc_cm1_c2',lessonId:'core_sc_cm1_cycle',question:'Qu’est-ce que la condensation ?',options:['Vapour forms tiny drops','La pluie pénètre uniquement dans le sol','La glace devient du bois'],correctIndex:0,explanation:'La condensation forme de petites gouttes à partir de la vapeur refroidie.'),
      Exercise(id:'core_sc_cm1_c3',lessonId:'core_sc_cm1_cycle',question:'Qu’appelle-t-on précipitation ?',options:['La pluie ou toute autre forme de chute d’eau','De l’eau en train d’être écrite','A plant growing'],correctIndex:0,explanation:'La précipitation est la chute de l’eau depuis les nuages.'),
    ]),
  AnnualScienceUnit(level: SchoolLevel.cm1, code: 'cm1', unitOrder: 2, title: 'Les chaînes alimentaires',
    lessonId: 'core_sc_cm1_foodchain', lessonTitle: 'Qui mange qui ?',
    summary: 'Construire une chaîne alimentaire simple.',
    content: 'Une chaîne alimentaire montre comment les êtres vivants se nourrissent. Les plantes vertes fabriquent leur propre matière nutritive : ce sont des producteurs. Une sauterelle peut manger de l’herbe et un oiseau peut manger la sauterelle. Les flèches indiquent le sens du transfert de nourriture, de l’aliment vers celui qui le consomme.',
    keyPoints: ['Les plantes sont des producteurs', 'Les animaux obtiennent de l’énergie en mangeant des plantes ou d’autres animaux', 'Les flèches vont de l’aliment vers celui qui le mange'],
    exercises: [
      Exercise(id:'core_sc_cm1_fc1',lessonId:'core_sc_cm1_foodchain',question:'Quel être vivant est un producteur ?',options:['Green plant','Grasshopper','Bird'],correctIndex:0,explanation:'Les plantes vertes produisent leur propre nourriture.'),
      Exercise(id:'core_sc_cm1_fc2',lessonId:'core_sc_cm1_foodchain',question:'Dans herbe → sauterelle → oiseau, quel être vivant mange l’herbe ?',options:['Grasshopper','Bird','Grass'],correctIndex:0,explanation:'La sauterelle mange l’herbe.'),
      Exercise(id:'core_sc_cm1_fc3',lessonId:'core_sc_cm1_foodchain',question:'Que montrent les flèches dans une chaîne alimentaire ?',options:['Sens allant de l’aliment vers le consommateur','La couleur des animaux','La taille d’une plante'],correctIndex:0,explanation:'Les flèches indiquent le transfert de nourriture et d’énergie.'),
    ]),
  AnnualScienceUnit(level: SchoolLevel.cm2, code: 'cm2', unitOrder: 1, title: 'Les circuits électriques simples',
    lessonId: 'core_sc_cm2_circuit', lessonTitle: 'Réaliser un circuit électrique simple',
    summary: 'Identifier les éléments d’un circuit simple et distinguer circuit ouvert et fermé.',
    content: 'Un circuit simple peut comprendre une pile, des fils conducteurs et une lampe. La lampe s’allume lorsque le circuit est fermé et que les connexions sont correctes. Si un fil est débranché, le circuit est ouvert et la lampe ne s’allume pas. Utilise uniquement des piles adaptées aux expériences scolaires ; ne fais jamais d’expérience avec le courant du secteur.',
    keyPoints: ['Une pile fournit de l’énergie électrique', 'Un circuit fermé peut allumer la lampe', 'Un circuit ouvert interrompt le courant', 'Ne jamais toucher au courant du secteur'],
    exercises: [
      Exercise(id:'core_sc_cm2_el1',lessonId:'core_sc_cm2_circuit',question:'Dans quelle situation une lampe peut-elle s’allumer dans un circuit simple ?',options:['Lorsque le circuit est fermé','Lorsqu’un fil est débranché','Without a cell or source'],correctIndex:0,explanation:'Un circuit fermé et correctement connecté permet à la lampe de s’allumer.'),
      Exercise(id:'core_sc_cm2_el2',lessonId:'core_sc_cm2_circuit',question:'Que se passe-t-il lorsqu’un fil est débranché ?',options:['Le circuit est ouvert','Le circuit devient une plante','La lampe doit toujours s’allumer'],correctIndex:0,explanation:'Une connexion interrompue ouvre le circuit.'),
      Exercise(id:'core_sc_cm2_el3',lessonId:'core_sc_cm2_circuit',question:'Quelle source électrique les élèves ne doivent-ils jamais manipuler ?',options:['Mains electricity','A classroom drawing','A paper diagram'],correctIndex:0,explanation:'Il ne faut jamais manipuler le courant du secteur.'),
    ]),
  AnnualScienceUnit(level: SchoolLevel.cm2, code: 'cm2', unitOrder: 2, title: 'L’énergie et les sources renouvelables',
    lessonId: 'core_sc_cm2_energy', lessonTitle: 'L’énergie dans notre environnement',
    summary: 'Identifier quelques sources d’énergie et des usages responsables.',
    content: 'L’énergie nous permet de nous déplacer, de cuisiner, d’éclairer les pièces et de faire fonctionner des machines. Ses sources comprennent le Soleil, le vent, l’eau en mouvement, les combustibles et les piles. L’énergie solaire et l’énergie éolienne sont renouvelables. Économise l’énergie en éteignant les lampes inutilisées et en utilisant les appareils en toute sécurité.',
    keyPoints: ['L’énergie sert à produire de la lumière, de la chaleur et du mouvement', 'Le Soleil et le vent sont des sources renouvelables', 'Économiser l’énergie et utiliser le matériel en sécurité'],
    exercises: [
      Exercise(id:'core_sc_cm2_en1',lessonId:'core_sc_cm2_energy',question:'Quelle source d’énergie est renouvelable ?',options:['Sunlight','Une pile à usage unique lorsqu’elle est épuisée','A limited fuel deposit'],correctIndex:0,explanation:'L’énergie solaire est une source renouvelable.'),
      Exercise(id:'core_sc_cm2_en2',lessonId:'core_sc_cm2_energy',question:'Quel geste permet d’utiliser l’énergie de manière responsable ?',options:['Switch off unused lights','Laisser toutes les lampes allumées','Damage electrical devices'],correctIndex:0,explanation:'Éteindre les lumières inutilisées permet d’économiser l’énergie.'),
      Exercise(id:'core_sc_cm2_en3',lessonId:'core_sc_cm2_energy',question:'Que permet notamment de produire l’énergie ?',options:['La lumière et le mouvement','Du papier uniquement','Nothing useful'],correctIndex:0,explanation:'L’énergie permet notamment l’éclairage et le mouvement.'),
    ]),
];

final annualScienceSubjects = SchoolLevel.values.take(6).map((level) {
  final code = switch (level) {
    SchoolLevel.cp1 => 'cp1',
    SchoolLevel.cp2 => 'cp2',
    SchoolLevel.ce1 => 'ce1',
    SchoolLevel.ce2 => 'ce2',
    SchoolLevel.cm1 => 'cm1',
    SchoolLevel.cm2 => 'cm2',
    _ => 'primary',
  };
  return Subject(
    id: switch (level) { SchoolLevel.cp1 => 'cp1_eveil', SchoolLevel.cp2 => 'cp2_eveil', SchoolLevel.ce1 => 'ce1_eveil', SchoolLevel.ce2 => 'ce2_eveil', SchoolLevel.cm1 => 'cm1_sci', SchoolLevel.cm2 => 'cm2_sci', _ => 'core_science_$code' }, name: 'Sciences et Technologie',
    iconName: 'science', colorHex: '006A4E', level: level, totalChapters: 2,
  );
}).toList();

final annualScienceChapters = annualScienceUnits.map((unit) => Chapter(
  id: unit.chapterId, subjectId: unit.subjectId,
  title: 'Unité ${unit.unitOrder} — ${unit.title}',
  order: unit.unitOrder, term: termForAnnualUnit(unit.unitOrder, annualScienceUnits.where((item) => item.code == unit.code).length), totalLessons: 1,
)).toList();

final annualScienceLessons = annualScienceUnits.map((unit) => Lesson(
  id: unit.lessonId, chapterId: unit.chapterId, title: unit.lessonTitle,
  summary: unit.summary, content: unit.content, keyPoints: unit.keyPoints,
  durationMinutes: 18,
)).toList();

final annualScienceExercises = annualScienceUnits.expand((unit) => unit.exercises).toList();
