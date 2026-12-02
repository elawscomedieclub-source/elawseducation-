import '../models/models.dart';

class AnnualSecondeFrenchUnit {
  final int order;
  final String title, lessonId, lessonTitle, summary, content;
  final List<String> keyPoints;
  final List<Exercise> exercises;

  const AnnualSecondeFrenchUnit({
    required this.order,
    required this.title,
    required this.lessonId,
    required this.lessonTitle,
    required this.summary,
    required this.content,
    required this.keyPoints,
    required this.exercises,
  });

  String get subjectId => 'core_french_seconde';
  String get chapterId => 'core_fr_seconde_unit_$order';
}

const annualSecondeFrenchUnits = <AnnualSecondeFrenchUnit>[
  AnnualSecondeFrenchUnit(
    order: 1,
    title: 'Lecture méthodique et compréhension',
    lessonId: 'core_fr_sec_reading',
    lessonTitle: 'Comprendre et interpréter un texte',
    summary: 'Observer la situation de communication, le thème, la progression et les indices du texte.',
    content: 'Lire méthodiquement consiste à construire le sens à partir d’indices précis. Avant la lecture détaillée, on identifie le type de texte, son thème, son destinataire et, lorsque les informations sont disponibles, son contexte. On repère ensuite les paragraphes, les reprises, les connecteurs et les champs lexicaux. Une réponse de compréhension doit s’appuyer sur un passage précis et être formulée avec ses propres mots. Il faut distinguer ce que le texte affirme explicitement de ce que le lecteur peut déduire. Une interprétation reste valable lorsqu’elle est justifiée par des éléments observables.',
    keyPoints: ['Identifier le thème et la situation de communication', 'Repérer les étapes de la progression du texte', 'Distinguer information explicite et implicite', 'Justifier une réponse par un indice textuel', 'Reformuler sans déformer le sens'],
    exercises: [
      Exercise(id: 'core_fr_sec_r_1', lessonId: 'core_fr_sec_reading', question: 'Une réponse de compréhension solide doit…', options: ['S’appuyer sur un indice précis du texte', 'Exprimer seulement une impression personnelle', 'Ignorer la consigne'], correctIndex: 0, explanation: 'L’indice textuel permet de justifier la réponse et de vérifier son exactitude.'),
      Exercise(id: 'core_fr_sec_r_2', lessonId: 'core_fr_sec_reading', question: 'Une information implicite est une information…', options: ['Que l’on déduit à partir d’indices', 'Écrite toujours dans le titre', 'Sans rapport avec le texte'], correctIndex: 0, explanation: 'L’implicite n’est pas formulé directement : il se déduit de plusieurs indices.'),
      Exercise(id: 'core_fr_sec_r_3', lessonId: 'core_fr_sec_reading', question: 'Les connecteurs servent notamment à…', options: ['Montrer les relations entre les idées', 'Remplacer les paragraphes', 'Supprimer les verbes'], correctIndex: 0, explanation: 'Ils indiquent des relations comme la cause, la conséquence, l’opposition ou l’addition.'),
    ],
  ),
  AnnualSecondeFrenchUnit(
    order: 2,
    title: 'Récit et roman',
    lessonId: 'core_fr_sec_narrative',
    lessonTitle: 'Les outils de l’analyse narrative',
    summary: 'Étudier le narrateur, le point de vue, les personnages, le temps et l’espace du récit.',
    content: 'Un récit présente des événements organisés dans le temps et l’espace. Le narrateur est la voix qui raconte ; il ne doit pas être confondu avec l’auteur réel. Le point de vue détermine les informations accessibles au lecteur : le narrateur peut en savoir plus qu’un personnage, se limiter à ce qu’il observe ou donner accès à la conscience d’un personnage. Les personnages sont caractérisés par leurs paroles, leurs actions et les descriptions. L’ordre du récit peut suivre la chronologie ou utiliser des retours en arrière et des anticipations. L’analyse relie toujours un procédé à son effet sur le lecteur.',
    keyPoints: ['Distinguer auteur et narrateur', 'Reconnaître les principaux points de vue', 'Caractériser un personnage par des indices', 'Repérer retour en arrière et anticipation', 'Expliquer l’effet des choix narratifs'],
    exercises: [
      Exercise(id: 'core_fr_sec_n_1', lessonId: 'core_fr_sec_narrative', question: 'Le narrateur est…', options: ['La voix qui raconte les événements', 'Toujours le personnage principal', 'Nécessairement l’auteur réel'], correctIndex: 0, explanation: 'Le narrateur est une instance du récit et peut être distinct de l’auteur.'),
      Exercise(id: 'core_fr_sec_n_2', lessonId: 'core_fr_sec_narrative', question: 'Une analepse correspond à…', options: ['Un retour en arrière', 'Une anticipation', 'Une description du décor uniquement'], correctIndex: 0, explanation: 'L’analepse évoque un événement antérieur au moment principal du récit.'),
      Exercise(id: 'core_fr_sec_n_3', lessonId: 'core_fr_sec_narrative', question: 'Pour caractériser un personnage, on étudie…', options: ['Ses paroles, ses actes et les descriptions', 'Uniquement le nombre de chapitres', 'Seulement la ponctuation'], correctIndex: 0, explanation: 'Ces indices permettent de dégager les traits physiques, moraux et sociaux du personnage.'),
    ],
  ),
  AnnualSecondeFrenchUnit(
    order: 3,
    title: 'Poésie et images',
    lessonId: 'core_fr_sec_poetry',
    lessonTitle: 'Rythme, sonorités et figures de style',
    summary: 'Analyser les images poétiques, les sonorités, le rythme et la forme du poème.',
    content: 'La poésie travaille la langue pour créer des effets de sens et d’émotion. Le vers peut être organisé selon une mesure, mais la poésie moderne peut aussi libérer le rythme. Les rimes, les répétitions de sons, les pauses et les enjambements contribuent à la musicalité. Une comparaison rapproche deux éléments à l’aide d’un outil de comparaison ; une métaphore établit ce rapprochement sans cet outil. La personnification attribue des caractéristiques humaines à une réalité non humaine. Il ne suffit pas de nommer une figure : il faut expliquer l’image qu’elle construit et son effet dans le poème.',
    keyPoints: ['Repérer vers, strophes et organisation du poème', 'Observer rimes, répétitions et rythme', 'Distinguer comparaison et métaphore', 'Reconnaître la personnification', 'Interpréter les effets des images'],
    exercises: [
      Exercise(id: 'core_fr_sec_p_1', lessonId: 'core_fr_sec_poetry', question: 'Une métaphore est…', options: ['Une comparaison sans outil comparatif explicite', 'Une répétition de paragraphe', 'Une indication scénique'], correctIndex: 0, explanation: 'La métaphore rapproche deux réalités directement, sans « comme » ou autre outil comparatif.'),
      Exercise(id: 'core_fr_sec_p_2', lessonId: 'core_fr_sec_poetry', question: 'La personnification consiste à…', options: ['Attribuer des traits humains à une chose ou une idée', 'Répéter uniquement une rime', 'Raconter à la première personne'], correctIndex: 0, explanation: 'Elle donne une apparence ou un comportement humain à un élément non humain.'),
      Exercise(id: 'core_fr_sec_p_3', lessonId: 'core_fr_sec_poetry', question: 'Dans l’analyse d’une figure de style, il faut…', options: ['Expliquer son effet dans le contexte', 'La nommer sans commentaire', 'Ignorer le sens du passage'], correctIndex: 0, explanation: 'L’interprétation explique ce que la figure apporte au texte.'),
    ],
  ),
  AnnualSecondeFrenchUnit(
    order: 4,
    title: 'Théâtre et dialogue',
    lessonId: 'core_fr_sec_theatre',
    lessonTitle: 'Lire un texte destiné à la scène',
    summary: 'Distinguer répliques, didascalies, scènes, conflits et procédés comiques ou dramatiques.',
    content: 'Le texte théâtral est conçu pour être représenté devant un public. Il est organisé en actes et en scènes, et l’action progresse principalement grâce aux paroles et aux gestes des personnages. Les répliques construisent les relations et les conflits. Les didascalies donnent des indications sur les gestes, les déplacements, le décor ou le ton. Le dialogue peut informer, persuader, provoquer ou dissimuler. Le comique peut venir des mots, des gestes, des situations ou des caractères. Pour interpréter une scène, il faut imaginer sa mise en scène tout en s’appuyant sur les indications du texte.',
    keyPoints: ['Identifier actes, scènes et répliques', 'Repérer la fonction des didascalies', 'Analyser les rapports de force dans le dialogue', 'Reconnaître les formes de comique', 'Relier le texte aux possibilités de mise en scène'],
    exercises: [
      Exercise(id: 'core_fr_sec_t_1', lessonId: 'core_fr_sec_theatre', question: 'Une didascalie donne généralement…', options: ['Une indication de jeu ou de mise en scène', 'La définition d’un mot du dictionnaire', 'Le résumé d’un chapitre de roman'], correctIndex: 0, explanation: 'Elle précise notamment les gestes, le ton, le décor ou les déplacements.'),
      Exercise(id: 'core_fr_sec_t_2', lessonId: 'core_fr_sec_theatre', question: 'Une réplique est…', options: ['Une prise de parole d’un personnage', 'Une liste de personnages', 'Une description du narrateur'], correctIndex: 0, explanation: 'Les répliques constituent les paroles échangées entre les personnages.'),
      Exercise(id: 'core_fr_sec_t_3', lessonId: 'core_fr_sec_theatre', question: 'Le comique de situation repose sur…', options: ['Une situation inattendue ou un quiproquo', 'La seule longueur des phrases', 'Le nombre de rimes'], correctIndex: 0, explanation: 'Le comique naît ici de la situation dans laquelle les personnages se trouvent.'),
    ],
  ),
  AnnualSecondeFrenchUnit(
    order: 5,
    title: 'Argumentation et textes d’idées',
    lessonId: 'core_fr_sec_argument',
    lessonTitle: 'Défendre une thèse et organiser ses arguments',
    summary: 'Identifier thèse, arguments, exemples, connecteurs et procédés de persuasion.',
    content: 'Un texte argumentatif cherche à faire partager une opinion ou à faire réfléchir sur une question. La thèse est la position défendue ou discutée. Les arguments sont les raisons qui soutiennent cette position ; les exemples les rendent concrets. Les connecteurs organisent la progression et signalent les relations logiques. L’auteur peut utiliser la concession pour reconnaître une objection, puis la réfuter. Convaincre mobilise surtout le raisonnement et les preuves ; persuader fait également appel aux émotions et aux valeurs du destinataire. Une argumentation efficace reste cohérente et répond précisément au sujet.',
    keyPoints: ['Formuler la thèse du texte', 'Distinguer argument et exemple', 'Repérer les connecteurs logiques', 'Comprendre concession et réfutation', 'Adapter les arguments au destinataire'],
    exercises: [
      Exercise(id: 'core_fr_sec_a_1', lessonId: 'core_fr_sec_argument', question: 'La thèse est…', options: ['La position défendue par l’auteur', 'Un exemple isolé', 'La liste des personnages'], correctIndex: 0, explanation: 'La thèse exprime l’idée principale que l’auteur soutient ou examine.'),
      Exercise(id: 'core_fr_sec_a_2', lessonId: 'core_fr_sec_argument', question: 'Un exemple sert à…', options: ['Illustrer concrètement un argument', 'Remplacer toute la thèse', 'Changer de sujet'], correctIndex: 0, explanation: 'L’exemple rend l’argument plus concret et plus facile à comprendre.'),
      Exercise(id: 'core_fr_sec_a_3', lessonId: 'core_fr_sec_argument', question: 'La réfutation consiste à…', options: ['Montrer les limites d’un argument opposé', 'Répéter une idée sans preuve', 'Supprimer la conclusion'], correctIndex: 0, explanation: 'Réfuter revient à répondre à une objection en montrant pourquoi elle ne tient pas.'),
    ],
  ),
  AnnualSecondeFrenchUnit(
    order: 6,
    title: 'Expression écrite et méthodes d’évaluation',
    lessonId: 'core_fr_sec_writing',
    lessonTitle: 'Construire un paragraphe et rédiger avec méthode',
    summary: 'Organiser une production écrite, maîtriser la phrase et relire efficacement.',
    content: 'Une production écrite réussie répond à la consigne et suit une organisation claire. Avant de rédiger, il faut analyser le sujet, relever les mots-clés et préparer les idées. Un paragraphe développe une idée principale, l’explique et peut l’appuyer par un exemple. Les phrases doivent être correctement construites et reliées par des connecteurs adaptés. La ponctuation facilite la lecture et évite les ambiguïtés. La relecture porte sur le respect du sujet, la cohérence, les accords, la conjugaison, l’orthographe et la ponctuation. Une copie lisible et structurée permet au correcteur de suivre le raisonnement.',
    keyPoints: ['Analyser précisément la consigne', 'Préparer un plan avant la rédaction', 'Construire un paragraphe cohérent', 'Employer des connecteurs adaptés', 'Relire le fond et la langue'],
    exercises: [
      Exercise(id: 'core_fr_sec_w_1', lessonId: 'core_fr_sec_writing', question: 'Avant de rédiger, il est utile de…', options: ['Analyser la consigne et organiser ses idées', 'Commencer sans lire le sujet', 'Écrire une conclusion au hasard'], correctIndex: 0, explanation: 'L’analyse du sujet et la préparation du plan évitent le hors-sujet.'),
      Exercise(id: 'core_fr_sec_w_2', lessonId: 'core_fr_sec_writing', question: 'Un paragraphe cohérent développe généralement…', options: ['Une idée principale expliquée', 'Plusieurs sujets sans lien', 'Une suite de mots sans phrase'], correctIndex: 0, explanation: 'L’unité du paragraphe aide le lecteur à suivre une idée à la fois.'),
      Exercise(id: 'core_fr_sec_w_3', lessonId: 'core_fr_sec_writing', question: 'La relecture doit vérifier…', options: ['Le sens, les accords et la ponctuation', 'Uniquement la longueur du titre', 'Seulement la première phrase'], correctIndex: 0, explanation: 'Une relecture complète contrôle à la fois le contenu et la correction de la langue.'),
    ],
  ),
];

final annualSecondeFrenchSubject = Subject(
  id: 'core_french_seconde',
  name: 'Français — Seconde : programme annuel',
  iconName: 'book-open',
  colorHex: '8E24AA',
  level: SchoolLevel.seconde,
  totalChapters: annualSecondeFrenchUnits.length,
);

final annualSecondeFrenchChapters = annualSecondeFrenchUnits.map((unit) => Chapter(
  id: unit.chapterId,
  subjectId: unit.subjectId,
  title: 'Chapitre ${unit.order} — ${unit.title}',
  order: unit.order,
  term: termForAnnualUnit(unit.order, annualSecondeFrenchUnits.length),
  totalLessons: 1,
)).toList();

final annualSecondeFrenchLessons = annualSecondeFrenchUnits.map((unit) => Lesson(
  id: unit.lessonId,
  chapterId: unit.chapterId,
  title: unit.lessonTitle,
  summary: unit.summary,
  content: unit.content,
  keyPoints: unit.keyPoints,
  durationMinutes: 50,
)).toList();

final annualSecondeFrenchExercises = annualSecondeFrenchUnits.expand((unit) => unit.exercises).toList();
