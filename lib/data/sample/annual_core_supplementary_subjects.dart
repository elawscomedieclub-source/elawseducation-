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
const _collegeEcm = [
  ['Règles de vie scolaire et institutions', 'Comprendre les règles communes et le rôle des institutions de l’école.', 'Le règlement intérieur précise les droits, les devoirs et les règles de sécurité. Les délégués et les responsables de l’établissement contribuent à l’organisation de la vie scolaire. Une règle protège les personnes et facilite le travail collectif.', 'À quoi sert un règlement intérieur ?', 'À organiser la vie collective et protéger chacun', 'À autoriser les violences', 'À supprimer les responsabilités', 0, 'Le règlement fixe des règles communes pour protéger les élèves et organiser l’école.', 'Règles communes, responsabilités et institutions scolaires.'],
  ['Droits, devoirs et respect d’autrui', 'Relier les droits de l’enfant aux responsabilités et au respect des autres.', 'Chaque enfant a droit notamment à l’éducation, à la protection et au respect. Il a aussi des responsabilités adaptées à son âge : respecter autrui, suivre les règles et prendre soin du matériel collectif. Les droits s’exercent dans le respect des droits des autres.', 'Quel comportement respecte les droits des autres élèves ?', 'Écouter et respecter les différences', 'Empêcher un camarade d’apprendre', 'Détériorer le matériel commun', 0, 'Le respect et l’écoute protègent la dignité et les droits de chacun.', 'Connaître ses droits et respecter ceux des autres.'],
  ['Biens publics et protection de l’environnement', 'Adopter des comportements responsables envers les biens communs et le cadre de vie.', 'Les biens publics appartiennent à la collectivité : écoles, routes, points d’eau et espaces communs. Les protéger, éviter les dégradations, trier les déchets lorsque c’est possible et économiser l’eau sont des gestes citoyens.', 'Quel geste protège un bien public ?', 'Utiliser et préserver le matériel collectif', 'Casser les équipements', 'Jeter des déchets dans les caniveaux', 0, 'Les biens communs doivent être utilisés avec soin et protégés.', 'Protéger les biens publics et l’environnement.'],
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

const _eps = [
  ['Échauffement et sécurité', 'Préparer son corps avant une activité physique.', 'L’échauffement prépare progressivement les muscles et les articulations. Il faut respecter les consignes, adapter l’effort à ses capacités et s’hydrater.', 'Pourquoi s’échauffer avant un effort ?', 'Pour préparer le corps', 'Pour se fatiguer avant de commencer', 'Pour éviter de suivre les consignes', 0, 'L’échauffement prépare progressivement le corps.', 'S’échauffer et respecter les règles de sécurité.'],
  ['Coordination et déplacements', 'Améliorer l’équilibre, la coordination et les déplacements.', 'Courir, sauter, lancer et changer de direction développent différentes habiletés. Les exercices se font dans un espace dégagé, en respectant les distances et les autres.', 'Quelle qualité est développée par des exercices d’équilibre ?', 'La coordination', 'La mémoire des dates', 'La couleur', 0, 'Les exercices d’équilibre développent la coordination motrice.', 'Se déplacer et coordonner ses mouvements.'],
  ['Jeux collectifs et fair-play', 'Coopérer, respecter les règles et accepter les résultats.', 'Un jeu collectif demande de coopérer, communiquer et respecter les règles. Le fair-play consiste à respecter partenaires, adversaires et arbitre, quel que soit le résultat.', 'Que signifie le fair-play ?', 'Respecter les règles et les personnes', 'Tricher pour gagner', 'Refuser le résultat', 0, 'Le fair-play repose sur le respect et l’honnêteté.', 'Coopérer et respecter les règles.'],
];

final supplementarySubjectSpecs = <SupplementarySubjectSpec>[
  ..._buildPrimarySpecs(),
  ..._buildCollegeSpecs(),
  ..._buildLyceeSpecs(),
];

List<SupplementarySubjectSpec> _buildPrimarySpecs() {
  const levels = [SchoolLevel.cp1, SchoolLevel.cp2, SchoolLevel.ce1, SchoolLevel.ce2, SchoolLevel.cm1, SchoolLevel.cm2];
  final result = <SupplementarySubjectSpec>[];
  for (final level in levels) {
    final code = level.name;
    if (level != SchoolLevel.cm2) {
      result.add(_spec(level, '${code}_hg', 'Histoire et géographie', 'globe', '0288D1', _primaryHistory));
    }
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
  result.add(_spec(SchoolLevel.sixieme, 'ecm', 'Éducation civique et morale', 'groups', '8E5AA7', _collegeEcm));
  return result;
}

List<SupplementarySubjectSpec> _buildLyceeSpecs() {
  const levels = [SchoolLevel.seconde, SchoolLevel.premiere, SchoolLevel.terminale];
  final result = levels.map((level) => _spec(
    level, 'eps', 'Éducation physique et sportive', 'activity', '0F766E', _eps,
  )).toList();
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
        id: '${spec.code}_exercise_${i + 1}_1',
        lessonId: '${spec.code}_lesson_${i + 1}',
        question: spec.questions[i],
        options: spec.options[i],
        correctIndex: spec.correctIndexes[i], explanation: spec.explanations[i],
      ),
  for (final spec in supplementarySubjectSpecs)
    for (var i = 0; i < spec.topics.length; i++)
      Exercise(
        id: '${spec.code}_exercise_${i + 1}_2',
        lessonId: '${spec.code}_lesson_${i + 1}',
        question: 'Quelle proposition décrit correctement ${spec.topics[i].toLowerCase()} ?',
        options: [
          spec.options[i][spec.correctIndexes[i]],
          ...spec.options[i].where((option) => option != spec.options[i][spec.correctIndexes[i]]),
        ],
        correctIndex: 0, explanation: spec.explanations[i],
      ),
  for (final spec in supplementarySubjectSpecs)
    for (var i = 0; i < spec.topics.length; i++)
      Exercise(
        id: '${spec.code}_exercise_${i + 1}_3',
        lessonId: '${spec.code}_lesson_${i + 1}',
        question: 'Quelle réponse faut-il retenir dans une activité sur ${spec.topics[i].toLowerCase()} ?',
        options: [
          spec.options[i][(spec.correctIndexes[i] + 1) % 3],
          spec.options[i][spec.correctIndexes[i]],
          spec.options[i][(spec.correctIndexes[i] + 2) % 3],
        ],
        correctIndex: 1, explanation: spec.explanations[i],
      ),
];
