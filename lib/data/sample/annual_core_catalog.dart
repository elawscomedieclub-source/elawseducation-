import 'annual_core_english.dart' as english;
import 'annual_core_science.dart' as science;
import 'annual_core_math.dart' as math;
import 'annual_core_physics.dart' as physics;
import 'annual_core_history_civics.dart' as historyCivics;
import 'annual_core_secondary_math.dart' as secondaryMath;
import 'annual_core_secondary_french.dart' as secondaryFrench;
import 'annual_core_secondary_svt.dart' as secondarySvt;
import 'annual_core_secondary_svt_6e_extension.dart' as svt6eExtension;
import '../models/models.dart';
import 'annual_core_lycee_history_civics.dart' as lyceeHistoryCivics;
import 'annual_core_seconde_physics.dart' as secondePhysics;
import 'annual_core_seconde_svt.dart' as secondeSvt;
import 'annual_core_secondary_english.dart' as secondaryEnglish;
import 'annual_core_seconde_math.dart' as secondeMath;
import 'annual_core_premiere_math.dart' as premiereMath;
import 'annual_core_terminale_math.dart' as terminaleMath;
import 'annual_core_terminale_physics.dart' as terminalePhysics;
import 'annual_core_premiere_physics.dart' as premierePhysics;
import 'annual_core_terminale_svt.dart' as terminaleSvt;
import 'annual_core_premiere_svt.dart' as premiereSvt;
import 'annual_core_terminale_english.dart' as terminaleEnglish;
import 'annual_core_terminale_french.dart' as terminaleFrench;
import 'annual_core_terminale_philosophy.dart' as terminalePhilosophy;
import 'annual_core_premiere_french.dart' as premiereFrench;
import 'annual_core_seconde_french.dart' as secondeFrench;
import 'annual_core_seconde_english.dart' as secondeEnglish;
import 'annual_core_terminale_comptabilite_g2.dart' as terminaleComptabiliteG2;
import 'annual_core_terminale_g2_gestion.dart' as terminaleG2Gestion;
import 'annual_technical_preparation.dart' as technicalPreparation;
import 'annual_core_supplementary_subjects.dart' as supplementary;

/// Matières du programme principal ajoutées à la banque de cours, séparées
/// des leçons bonus et regroupées pour les écrans communs de ProfTogo.
final annualCoreSubjects = <Subject>[
  ...english.annualEnglishSubjects,
  ...science.annualScienceSubjects,
  ...math.annualMathSubjects,
  ...physics.annualPhysicsSubjects,
  ...historyCivics.annualHistoryCivicsSubjects,
  ...lyceeHistoryCivics.annualLyceeHistoryCivicsSubjects,
  secondePhysics.annualSecondePhysicsSubject,
  secondePhysics.annualSecondeCdPhysicsSubject,
  secondeSvt.annualSecondeA4SvtSubject,
  secondeSvt.annualSecondeCdSvtSubject,
  secondeMath.annualSecondeMathSubject,
  premiereMath.annualPremiereMathSubject,
  premierePhysics.annualPremierePhysicsSubject,
  terminaleMath.annualTerminaleMathSubject,
  terminalePhysics.annualTerminalePhysicsSubject,
  terminaleSvt.annualTerminaleSvtSubject,
  premiereSvt.annualPremiereSvtSubject,
  terminaleEnglish.annualTerminaleEnglishSubject,
  terminaleFrench.annualTerminaleFrenchSubject,
  terminalePhilosophy.annualTerminalePhilosophySubject,
  premiereFrench.annualPremiereFrenchSubject,
  secondeFrench.annualSecondeFrenchSubject,
  secondeEnglish.annualSecondeEnglishSubject,
  // Les chapitres de 6e complètent les matières déjà affichées dans l’application.
  Subject(id:'math',name:'Mathématiques — programme annuel de 6e',iconName:'calculator',colorHex:'1976D2',level:SchoolLevel.sixieme,totalChapters:23),
  Subject(id:'cinq_math',name:'Mathématiques — compléments annuels de 5e',iconName:'calculator',colorHex:'1976D2',level:SchoolLevel.cinquieme,totalChapters:13),
  Subject(id:'quatre_math',name:'Mathématiques — programme annuel de 4e',iconName:'calculator',colorHex:'1976D2',level:SchoolLevel.quatrieme,totalChapters:13),
  Subject(id:'fr',name:'Français — programme annuel de 6e',iconName:'book-open',colorHex:'8E24AA',level:SchoolLevel.sixieme,totalChapters:19),
  Subject(id:'anglais',name:'Anglais — programme annuel de 6e',iconName:'translate',colorHex:'00897B',level:SchoolLevel.sixieme,totalChapters:19),
  Subject(id:'svt',name:'SVT — programme annuel de 6e',iconName:'leaf',colorHex:'558B2F',level:SchoolLevel.sixieme,totalChapters:20),
  Subject(id:'cinq_fr',name:'Français — programme annuel de 5e',iconName:'book-open',colorHex:'8E24AA',level:SchoolLevel.cinquieme,totalChapters: 13),
  Subject(id:'quatre_fr',name:'Français — programme annuel de 4e',iconName:'book-open',colorHex:'8E24AA',level:SchoolLevel.quatrieme,totalChapters: 13),
  Subject(id:'trois_fr',name:'Français — programme annuel de 3e',iconName:'book-open',colorHex:'8E24AA',level:SchoolLevel.troisieme,totalChapters: 13),
  Subject(id:'cinq_ang',name:'Anglais — programme annuel de 5e',iconName:'translate',colorHex:'00897B',level:SchoolLevel.cinquieme,totalChapters: 13),
  Subject(id:'quatre_ang',name:'Anglais — programme annuel de 4e',iconName:'translate',colorHex:'00897B',level:SchoolLevel.quatrieme,totalChapters: 13),
  Subject(id:'trois_ang',name:'Anglais — programme annuel de 3e',iconName:'translate',colorHex:'00897B',level:SchoolLevel.troisieme,totalChapters: 13),
  Subject(id:'cinq_svt',name:'SVT — programme annuel de 5e',iconName:'leaf',colorHex:'558B2F',level:SchoolLevel.cinquieme,totalChapters: 13),
  Subject(id:'quatre_svt',name:'SVT — programme annuel de 4e',iconName:'leaf',colorHex:'558B2F',level:SchoolLevel.quatrieme,totalChapters: 13),
  Subject(id:'trois_svt',name:'SVT — programme annuel de 3e',iconName:'leaf',colorHex:'558B2F',level:SchoolLevel.troisieme,totalChapters: 13),
  Subject(id:'hist',name:'Histoire-Géographie — programme annuel de 6e',iconName:'globe',colorHex:'0288D1',level:SchoolLevel.sixieme,totalChapters:16),
  Subject(id:'core_compta_terminale_g2',name:'Comptabilité — Terminale G2 (tertiaire)',iconName:'calculator',colorHex:'1976D2',level:SchoolLevel.terminale,track:SchoolTrack.technicalTertiary,series:'G2',totalChapters:6),
  terminaleG2Gestion.annualTerminaleG2GestionSubject,
  ...technicalPreparation.technicalPreparationSubjects,
  ...supplementary.supplementarySubjects,
];
final annualCoreChapters = <Chapter>[
  ...english.annualEnglishChapters,
  ...science.annualScienceChapters,
  ...math.annualMathChapters,
  ...physics.annualPhysicsChapters,
  ...historyCivics.annualHistoryCivicsChapters,
  ...secondaryMath.annualSecondaryMathChapters.where((chapter) => chapter.id.startsWith('core_secondary_math_6e_unit_')),
  ...secondaryMath.annualSecondaryMathChapters.where((chapter) => chapter.id == 'ptg_year_trois_math_8').map((chapter) => Chapter(id:chapter.id,subjectId:chapter.subjectId,title:chapter.title,order:8,term:3,totalLessons:chapter.totalLessons,completedLessons:chapter.completedLessons,isCompleted:chapter.isCompleted)),
  ...secondaryMath.annualSecondaryMathChapters.where((chapter) => chapter.id.startsWith('ptg_year_quatre_math_')).map((chapter) => Chapter(id:chapter.id,subjectId:chapter.subjectId,title:chapter.title,order:chapter.order+7,term:termForAnnualUnit(chapter.order,6),totalLessons:chapter.totalLessons,completedLessons:chapter.completedLessons,isCompleted:chapter.isCompleted)),
  ...secondaryMath.annualSecondaryMathChapters.where((chapter) => const {'ptg_year_cinq_math_6','ptg_year_cinq_math_7','ptg_year_cinq_math_8','ptg_year_cinq_math_9','ptg_year_cinq_math_10','ptg_year_cinq_math_11'}.contains(chapter.id)).map((chapter) => Chapter(id:chapter.id,subjectId:chapter.subjectId,title:chapter.title,order:chapter.order,term:termForAnnualUnit(chapter.order,10),totalLessons:chapter.totalLessons,completedLessons:chapter.completedLessons,isCompleted:chapter.isCompleted)),
  ...secondaryFrench.annualSecondaryFrenchChapters.where((chapter) => chapter.id.startsWith('core_secondary_french_6e_unit_')),
  ...secondaryFrench.annualSecondaryFrenchChapters.where((chapter) => !chapter.id.startsWith('core_secondary_french_6e_unit_')),
  ...secondarySvt.annualSecondarySvtChapters
      .where((chapter) => chapter.id.startsWith('core_secondary_svt_6e_unit_'))
      .map((chapter) => Chapter(
        id: chapter.id,
        subjectId: chapter.subjectId,
        title: chapter.title,
        order: chapter.order,
        term: termForAnnualUnit(chapter.order, 13),
        totalLessons: chapter.totalLessons,
        completedLessons: chapter.completedLessons,
        isCompleted: chapter.isCompleted,
      )),
  ...secondarySvt.annualSecondarySvtChapters.where((chapter) => !chapter.id.startsWith('core_secondary_svt_6e_unit_')),
  ...svt6eExtension.annualSecondarySvt6eExtensionChapters,
  ...secondaryEnglish.annualSecondaryEnglishChapters.where((chapter) => chapter.id.startsWith('core_secondary_english_6e_unit_')),
  ...secondaryEnglish.annualSecondaryEnglishChapters.where((chapter) => !chapter.id.startsWith('core_secondary_english_6e_unit_')),
  ...lyceeHistoryCivics.annualLyceeHistoryCivicsChapters,
  ...secondePhysics.annualSecondePhysicsChapters,
  ...secondePhysics.annualSecondeCdPhysicsChapters,
  ...secondeSvt.annualSecondeSvtChapters,
  ...secondeMath.annualSecondeMathChapters,
  ...premiereMath.annualPremiereMathChapters,
  ...premierePhysics.annualPremierePhysicsChapters,
  ...terminaleMath.annualTerminaleMathChapters,
  ...terminalePhysics.annualTerminalePhysicsChapters,
  ...terminaleSvt.annualTerminaleSvtChapters,
  ...premiereSvt.annualPremiereSvtChapters,
  ...terminaleEnglish.annualTerminaleEnglishChapters,
  ...terminaleFrench.annualTerminaleFrenchChapters,
  ...terminalePhilosophy.annualTerminalePhilosophyChapters,
  ...premiereFrench.annualPremiereFrenchChapters,
  ...secondeFrench.annualSecondeFrenchChapters,
  ...secondeEnglish.annualSecondeEnglishChapters,
  ...terminaleComptabiliteG2.annualTerminaleComptabiliteG2Chapters,
  ...terminaleG2Gestion.annualTerminaleG2GestionChapters,
  ...technicalPreparation.technicalPreparationChapters,
  ...supplementary.supplementaryChapters,
];
final annualCoreLessons = <Lesson>[
  ...english.annualEnglishLessons,
  ...science.annualScienceLessons,
  ...math.annualMathLessons,
  ...physics.annualPhysicsLessons,
  ...historyCivics.annualHistoryCivicsLessons,
  ...secondaryMath.annualSecondaryMathLessons,
  ...secondaryFrench.annualSecondaryFrenchLessons,
  ...secondarySvt.annualSecondarySvtLessons,
  ...svt6eExtension.annualSecondarySvt6eExtensionLessons,
  ...secondaryEnglish.annualSecondaryEnglishLessons,
  ...lyceeHistoryCivics.annualLyceeHistoryCivicsLessons,
  ...secondePhysics.annualSecondePhysicsLessons,
  ...secondePhysics.annualSecondeCdPhysicsLessons,
  ...secondeSvt.annualSecondeSvtLessons,
  ...secondeMath.annualSecondeMathLessons,
  ...premiereMath.annualPremiereMathLessons,
  ...premierePhysics.annualPremierePhysicsLessons,
  ...terminaleMath.annualTerminaleMathLessons,
  ...terminalePhysics.annualTerminalePhysicsLessons,
  ...terminaleSvt.annualTerminaleSvtLessons,
  ...premiereSvt.annualPremiereSvtLessons,
  ...terminaleEnglish.annualTerminaleEnglishLessons,
  ...terminaleFrench.annualTerminaleFrenchLessons,
  ...terminalePhilosophy.annualTerminalePhilosophyLessons,
  ...premiereFrench.annualPremiereFrenchLessons,
  ...secondeFrench.annualSecondeFrenchLessons,
  ...secondeEnglish.annualSecondeEnglishLessons,
  ...terminaleComptabiliteG2.annualTerminaleComptabiliteG2Lessons,
  ...terminaleG2Gestion.annualTerminaleG2GestionLessons,
  ...technicalPreparation.technicalPreparationLessons,
  ...supplementary.supplementaryLessons,
];
final annualCoreExercises = <Exercise>[
  ...english.annualEnglishExercises,
  ...science.annualScienceExercises,
  ...math.annualMathExercises,
  ...physics.annualPhysicsExercises,
  ...historyCivics.annualHistoryCivicsExercises,
  ...secondaryMath.annualSecondaryMathExercises,
  ...secondaryFrench.annualSecondaryFrenchExercises,
  ...secondarySvt.annualSecondarySvtExercises,
  ...svt6eExtension.annualSecondarySvt6eExtensionExercises,
  ...secondaryEnglish.annualSecondaryEnglishExercises,
  ...lyceeHistoryCivics.annualLyceeHistoryCivicsExercises,
  ...secondePhysics.annualSecondePhysicsExercises,
  ...secondePhysics.annualSecondeCdPhysicsExercises,
  ...secondeSvt.annualSecondeSvtExercises,
  ...secondeMath.annualSecondeMathExercises,
  ...premiereMath.annualPremiereMathExercises,
  ...premierePhysics.annualPremierePhysicsExercises,
  ...terminaleMath.annualTerminaleMathExercises,
  ...terminalePhysics.annualTerminalePhysicsExercises,
  ...terminaleSvt.annualTerminaleSvtExercises,
  ...premiereSvt.annualPremiereSvtExercises,
  ...terminaleEnglish.annualTerminaleEnglishExercises,
  ...terminaleFrench.annualTerminaleFrenchExercises,
  ...terminalePhilosophy.annualTerminalePhilosophyExercises,
  ...premiereFrench.annualPremiereFrenchExercises,
  ...secondeFrench.annualSecondeFrenchExercises,
  ...secondeEnglish.annualSecondeEnglishExercises,
  ...terminaleComptabiliteG2.annualTerminaleComptabiliteG2Exercises,
  ...terminaleG2Gestion.annualTerminaleG2GestionExercises,
  ...technicalPreparation.technicalPreparationExercises,
  ...supplementary.supplementaryExercises,
];
