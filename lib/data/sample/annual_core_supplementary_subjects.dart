import '../models/models.dart';

/// Compléments de matières transversales du programme togolais.
/// Les séquences proposées sont des supports pédagogiques à rapprocher des
/// progressions et manuels officiels avant certification par niveau.
class SupplementarySubjectSpec {
  final SchoolLevel level;
  final SchoolTrack? track;
  final String code, name, iconName, colorHex;
  final List<String> topics, summaries, contents, questions, explanations, keyPoints;
  final List<List<String>> options;
  final List<int> correctIndexes;
  const SupplementarySubjectSpec({
    required this.level, this.track, required this.code, required this.name,
    required this.iconName, required this.colorHex, required this.topics,
    required this.summaries, required this.contents, required this.questions,
    required this.options, required this.correctIndexes, required this.explanations,
    required this.keyPoints,
  });
}

const _primaryHistory = [
  ['Observer son milieu', 'Repérer les éléments naturels et humains autour de soi.', 'Observer le quartier ou le village, distinguer les éléments naturels et les constructions, puis décrire leur utilité.', 'Lequel est un élément naturel ?', 'Un cours d’eau', 'Un bâtiment', 'Une route', 0, 'Un cours d’eau est un élément naturel.', 'Observer et décrire le milieu.'],
  ['Se repérer dans le temps et l’espace', 'Utiliser des repères simples pour situer un lieu et un événement.', 'Employer des repères comme hier, aujourd’hui, demain, près, loin, gauche et droite. Lire un plan ou un dessin simple avec sa légende.', 'Quel outil aide à représenter un lieu vu de dessus ?', 'Un plan', 'Une chanson', 'Une balance', 0, 'Un plan représente un espace vu de dessus.', 'Utiliser des repères temporels et spatiaux.'],
  ['Connaître son pays et sa communauté', 'Identifier des repères du Togo et les responsabilités dans la communauté.', 'Le Togo se situe en Afrique de l’Ouest. La famille, l’école et la communauté ont des rôles complémentaires. Respecter les lieux et le patrimoine contribue à la vie collective.', 'Dans quelle région du monde se trouve le Togo ?', 'Afrique de l’Ouest', 'Afrique australe', 'Europe du Nord', 0, 'Le Togo se trouve en Afrique de l’Ouest.', 'Situer le Togo et respecter le patrimoine.'],
];
const _primarySocial = [
  ['Vivre ensemble', 'Adopter des comportements de respect et de solidarité.', 'La vie collective repose sur le respect, l’écoute, le partage et l’entraide. À l’école, chacun respecte les personnes et le matériel commun.', 'Quel comportement favorise la vie en classe ?', 'Écouter les autres', 'Se moquer', 'Prendre le matériel des autres', 0, 'L’écoute et le respect favorisent la vie collective.', 'Respect, écoute et entraide.'],
  ['Hygiène et sécurité', 'Appliquer des gestes simples pour protéger sa santé et celle des autres.', 'Se laver les mains, boire de l’eau potable, garder les aliments propres et prévenir un adulte en cas de danger. Ne pas manipuler les objets dangereux.', 'Quand faut-il se laver les mains ?', 'Avant de manger', 'Jamais', 'Seulement le dimanche', 0, 'Le lavage des mains avant le repas contribue à l’hygiène.', 'Hygiène, prévention et sécurité.'],
  ['Prévention routière', 'Se déplacer prudemment à pied et reconnaître les situations à risque.', 'Avant de traverser, s’arrêter, regarder des deux côtés et écouter. Utiliser les passages adaptés et suivre les consignes des adultes.', 'Avant de traverser une route, il faut…', 'S’arrêter et regarder des deux côtés', 'Courir sans regarder', 'Jouer sur la chaussée', 0, 'On s’arrête et on vérifie que la traversée est sûre.', 'Observer, s’arrêter et traverser prudemment.'],
];
const _arts = [
  ['Formes, lignes et couleurs', 'Observer et organiser les formes et les couleurs dans une production.', 'Une production plastique peut utiliser lignes, formes, couleurs, textures et matériaux disponibles. Préparer son espace, réaliser, puis présenter son travail.', 'Quel élément permet de tracer un contour ?', 'Une ligne', 'Un bruit', 'Une durée', 0, 'La ligne permet de tracer un contour.', 'Observer, composer et présenter une production.'],
  ['Créer avec des matériaux', 'Choisir et assembler des matériaux en respectant les règles de sécurité.', 'Papier, carton, argile et matériaux de récupération peuvent servir à créer. On choisit les matériaux selon le projet et on utilise les outils avec prudence.', 'Quel matériau peut servir à un collage ?', 'Du papier', 'De l’eau à boire', 'De la fumée', 0, 'Le papier peut être découpé et collé.', 'Choisir les matériaux et travailler proprement.'],
  ['Décrire une œuvre', 'Présenter une création et expliquer ses choix.', 'Pour parler d’une œuvre, décrire ce que l’on voit, les couleurs, les formes, les matériaux et l’idée exprimée. Respecter les productions des autres.', 'Que faut-il faire devant la création d’un camarade ?', 'L’observer et la respecter', 'La déchirer', 'La cacher', 0, 'On respecte et on échange sur les productions.', 'Décrire et respecter les créations.'],
];
const _music = [
  ['Écouter et reconnaître les sons', 'Distinguer sons, silences et rythmes simples.', 'Un son peut être grave ou aigu, long ou bref, fort ou doux. Le silence fait aussi partie de la musique. Écouter attentivement aide à reconnaître les différences.', 'Comment appelle-t-on l’absence momentanée de son ?', 'Le silence', 'La couleur', 'La vitesse', 0, 'Le silence est une absence momentanée de son.', 'Écouter et distinguer les sons.'],
  ['Chanter en rythme', 'Reproduire une pulsation et chanter collectivement.', 'La pulsation est un battement régulier. On peut la marquer en frappant doucement dans les mains ou en marchant. Chanter ensemble demande écoute et coordination.', 'Que doit-on suivre pour chanter ensemble ?', 'La pulsation et le groupe', 'Le hasard', 'Le bruit de la rue', 0, 'La pulsation aide le groupe à rester ensemble.', 'Suivre le rythme et écouter les autres.'],
  ['Découvrir les instruments', 'Reconnaître quelques familles d’instruments et leurs sons.', 'Les instruments peuvent être frappés, frottés, pincés ou soufflés. On distingue notamment les percussions, les cordes et les instruments à vent.', 'Quel instrument est une percussion ?', 'Le tambour', 'La flûte', 'La guitare', 0, 'Le tambour produit un son lorsqu’on le frappe.', 'Identifier les familles d’instruments.'],
];

const _premiereEnglish = [
  ['Tenses and narration', 'Choose present, past and future forms to describe events precisely.', 'The present perfect links a past action to the present. The past perfect describes an action completed before another past event. Use the past simple for completed events and future forms according to intention, prediction or arrangement.', 'Choose the correct form: By the time we arrived, the lesson…', 'had started', 'has start', 'will starting', 0, 'The past perfect marks an action completed before another past event.', 'Use tenses to express sequence and time.'],
  ['Passive voice and reported speech', 'Transform statements and report information accurately.', 'The passive is formed with be and the past participle. Reported speech may require changes to pronouns, time expressions and verb forms. Reported questions use statement word order.', 'Choose the correct passive sentence.', 'The bridge was built in 2010.', 'The bridge built in 2010.', 'The bridge was build in 2010.', 0, 'Was built is the correct past passive form.', 'Use passive structures and reported speech.'],
  ['Argumentation and written expression', 'Develop a clear opinion supported by reasons and examples.', 'An argumentative text presents an issue, states a position, develops reasons and examples, considers another point of view and concludes. Connectors such as however, therefore and furthermore clarify the reasoning.', 'Which connector introduces a contrast?', 'However', 'Furthermore', 'For example', 0, 'However introduces a contrast or reservation.', 'Organise and support an argument.'],
];

const _cmEnglish = [
  ['Daily life and communication', 'Describe routines, people and familiar activities in simple English.', 'Use the present simple to describe habits: I go to school. She studies every day. Pay attention to the third-person -s and use time expressions to organize a routine.', 'Choose the correct sentence.', 'She goes to school.', 'She go to school.', 'She going school.', 0, 'With she, he or it, the present simple usually takes -s.', 'Describe routines with the present simple.'],
  ['Places, directions and descriptions', 'Ask for and give simple information about places.', 'Use there is and there are to describe places. Use prepositions such as next to, behind and between. Give directions with clear imperatives and polite expressions.', 'Which phrase asks politely for directions?', 'Could you show me the way?', 'I am a pencil.', 'Yesterday blue quickly.', 0, 'Could you show me the way? is a polite request.', 'Describe places and give directions.'],
  ['Reading and writing short texts', 'Understand a short text and write a connected paragraph.', 'Read the title and identify the main idea. Find supporting details, then write a short paragraph with a beginning, linked ideas and a clear ending. Check spelling and punctuation.', 'What helps organize a paragraph?', 'A clear order of ideas', 'Random unrelated sentences', 'Only capital letters', 0, 'A clear order makes a paragraph coherent.', 'Read for meaning and write connected ideas.'],
];

const _eps = [
  ['Échauffement et sécurité', 'Préparer son corps avant une activité physique.', 'L’échauffement prépare progressivement les muscles et les articulations. Il faut respecter les consignes, adapter l’effort à ses capacités et s’hydrater.', 'Pourquoi s’échauffer avant un effort ?', 'Pour préparer le corps', 'Pour se fatiguer avant de commencer', 'Pour éviter de suivre les consignes', 0, 'L’échauffement prépare progressivement le corps.', 'S’échauffer et respecter les règles de sécurité.'],
  ['Coordination et déplacements', 'Améliorer l’équilibre, la coordination et les déplacements.', 'Courir, sauter, lancer et changer de direction développent différentes habiletés. Les exercices se font dans un espace dégagé, en respectant les distances et les autres.', 'Quelle qualité est développée par des exercices d’équilibre ?', 'La coordination', 'La mémoire des dates', 'La couleur', 0, 'Les exercices d’équilibre développent la coordination motrice.', 'Se déplacer et coordonner ses mouvements.'],
  ['Jeux collectifs et fair-play', 'Coopérer, respecter les règles et accepter les résultats.', 'Un jeu collectif demande de coopérer, communiquer et respecter les règles. Le fair-play consiste à respecter partenaires, adversaires et arbitre, quel que soit le résultat.', 'Que signifie le fair-play ?', 'Respecter les règles et les personnes', 'Tricher pour gagner', 'Refuser le résultat', 0, 'Le fair-play repose sur le respect et l’honnêteté.', 'Coopérer et respecter les règles.'],
];

const supplementarySubjectSpecs = <SupplementarySubjectSpec>[
  ..._buildPrimarySpecs(),
  ..._buildCollegeSpecs(),
  ..._buildLyceeSpecs(),
];

List<SupplementarySubjectSpec> _buildPrimarySpecs() {
  const levels = [SchoolLevel.cp1, SchoolLevel.cp2, SchoolLevel.ce1, SchoolLevel.ce2, SchoolLevel.cm1, SchoolLevel.cm2];
  final result = <SupplementarySubjectSpec>[];
  for (final level in levels) {
    final code = level.name;
    result.add(_spec(level, level == SchoolLevel.cm2 ? 'cm2_sh' : '${code}_hg', 'Histoire et géographie', 'globe', '0288D1', _primaryHistory));
    result.add(_spec(level, 'arts', 'Éducation artistique', 'palette', 'D97706', _arts));
    result.add(_spec(level, 'music', 'Éducation musicale', 'music', 'C026D3', _music));
    result.add(_spec(level, 'eps', 'Éducation physique et sportive', 'activity', '0F766E', _eps));
  }
  return result;
}

List<SupplementarySubjectSpec> _buildCollegeSpecs() {
  const levels = [SchoolLevel.sixieme, SchoolLevel.cinquieme, SchoolLevel.quatrieme, SchoolLevel.troisieme];
  final result = <SupplementarySubjectSpec>[];
  for (final level in levels) {
    result.add(_spec(level, 'arts', 'Éducation artistique', 'palette', 'D97706', _arts));
    result.add(_spec(level, 'eps', 'Éducation physique et sportive', 'activity', '0F766E', _eps));
  }
  result.add(_spec(SchoolLevel.sixieme, 'ecm', 'Éducation civique et morale', 'groups', '8E5AA7', _primarySocial));
  return result;
}

List<SupplementarySubjectSpec> _buildLyceeSpecs() {
  const levels = [SchoolLevel.seconde, SchoolLevel.premiere, SchoolLevel.terminale];
  final result = levels.map((level) => _spec(
    level, 'eps', 'Éducation physique et sportive', 'activity', '0F766E', _eps,
  )).toList();
  result.add(_spec(SchoolLevel.premiere, 'core_english_premiere', 'Anglais', 'translate', '00897B', _premiereEnglish));
  result.add(_spec(SchoolLevel.terminale, 'core_english_terminale_literary', 'Anglais — Terminale A4', 'translate', '00897B', _premiereEnglish, track: SchoolTrack.generalLiterary));
  return result;
}

SupplementarySubjectSpec _spec(
  SchoolLevel level, String code, String name, String icon, String color,
  List<List<Object>> source, {SchoolTrack? track}
) {
  final suffix = level.name;
  final subjectCode = (code.startsWith('core_') || code.startsWith('${suffix}_')) ? code : 'supp_${suffix}_${code}';
  return SupplementarySubjectSpec(
    level: level, track: track, code: subjectCode, name: name,
    iconName: icon, colorHex: color,
    topics: source.map((row) => row[0] as String).toList(),
    summaries: source.map((row) => row[1] as String).toList(),
    contents: source.map((row) => row[2] as String).toList(),
    questions: source.map((row) => row[3] as String).toList(),
    options: source.map((row) => [row[4] as String, row[5] as String, row[6] as String]).toList(),
    correctIndexes: source.map((row) => row[7] as int).toList(),
    explanations: source.map((row) => row[8] as String).toList(),
    keyPoints: source.map((row) => row[9] as String).toList(),
  );
}

final supplementarySubjects = supplementarySubjectSpecs.map((spec) => Subject(
  id: spec.code, name: '${spec.name} — programme annuel ${spec.level.label}',
  iconName: spec.iconName, colorHex: spec.colorHex, level: spec.level,
  totalChapters: spec.topics.length, track: spec.track,
)).toList();

final supplementaryChapters = <Chapter>[
  for (final spec in supplementarySubjectSpecs)
    for (var i = 0; i < spec.topics.length; i++)
      Chapter(
        id: '${spec.code}_chapter_${i + 1}', subjectId: spec.code,
        title: spec.topics[i], order: i + 1,
        term: termForAnnualUnit(i + 1, spec.topics.length), totalLessons: 1,
      ),
];

final supplementaryLessons = <Lesson>[
  for (final spec in supplementarySubjectSpecs)
    for (var i = 0; i < spec.topics.length; i++)
      Lesson(
        id: '${spec.code}_lesson_${i + 1}',
        chapterId: '${spec.code}_chapter_${i + 1}',
        title: spec.topics[i], summary: spec.summaries[i],
        content: spec.contents[i], keyPoints: [spec.keyPoints[i]],
        durationMinutes: 20,
      ),
];

final supplementaryExercises = <Exercise>[
  for (final spec in supplementarySubjectSpecs)
    for (var i = 0; i < spec.topics.length; i++)
      Exercise(
        id: '${spec.code}_exercise_${i + 1}',
        lessonId: '${spec.code}_lesson_${i + 1}',
        question: spec.questions[i],
        options: spec.options[i],
        correctIndex: spec.correctIndexes[i], explanation: spec.explanations[i],
      ),
];
