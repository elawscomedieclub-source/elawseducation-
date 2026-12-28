import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/data/models/models.dart';
import 'package:proftogo/data/sample/annual_core_english.dart';
import 'package:proftogo/data/sample/annual_core_science.dart';
import 'package:proftogo/data/sample/annual_core_catalog.dart';
import 'package:proftogo/data/sample/annual_core_math.dart';
import 'package:proftogo/data/sample/annual_core_physics.dart';
import 'package:proftogo/data/sample/annual_core_history_civics.dart';
import 'package:proftogo/data/sample/annual_core_secondary_math.dart';
import 'package:proftogo/data/sample/annual_core_secondary_french.dart';
import 'package:proftogo/data/sample/annual_core_secondary_svt.dart';
import 'package:proftogo/data/sample/annual_core_lycee_history_civics.dart';
import 'package:proftogo/data/sample/annual_core_seconde_physics.dart';
import 'package:proftogo/data/sample/annual_core_secondary_english.dart';
import 'package:proftogo/data/sample/annual_core_seconde_svt.dart';
import 'package:proftogo/data/sample/annual_core_seconde_math.dart';
import 'package:proftogo/data/sample/annual_core_terminale_math.dart';
import 'package:proftogo/data/sample/annual_core_terminale_physics.dart';
import 'package:proftogo/data/sample/annual_core_premiere_physics.dart';
import 'package:proftogo/data/sample/annual_core_terminale_svt.dart';
import 'package:proftogo/data/sample/annual_core_premiere_svt.dart';
import 'package:proftogo/data/sample/annual_core_terminale_english.dart';
import 'package:proftogo/data/sample/annual_core_terminale_french.dart';
import 'package:proftogo/data/sample/annual_core_terminale_philosophy.dart';
import 'package:proftogo/data/sample/annual_core_premiere_french.dart';
import 'package:proftogo/data/sample/annual_core_seconde_french.dart';
import 'package:proftogo/data/sample/annual_core_seconde_english.dart';
import 'package:proftogo/data/sample/annual_core_terminale_comptabilite_g2.dart';
import 'package:proftogo/data/sample/annual_core_terminale_g2_gestion.dart';
import 'package:proftogo/data/sample/sample_data.dart';

void main() {
  test('primary English course covers CP1 through CM2 as core lessons', () {
    expect(annualEnglishSubjects.map((s) => s.level).toSet(), {
      SchoolLevel.cp1, SchoolLevel.cp2, SchoolLevel.ce1,
      SchoolLevel.ce2, SchoolLevel.cm1, SchoolLevel.cm2,
    });
    expect(annualEnglishUnits, hasLength(18));
    expect(annualEnglishLessons, hasLength(18));
    expect(annualEnglishChapters, hasLength(18));
    expect(annualEnglishExercises, hasLength(54));
  });

  test('core English units have unique IDs and complete questions', () {
    expect(annualEnglishLessons.map((l) => l.id).toSet(), hasLength(18));
    expect(annualEnglishExercises.map((e) => e.id).toSet(), hasLength(54));
    for (final lesson in annualEnglishLessons) {
      expect(lesson.title.trim(), isNotEmpty);
      expect(lesson.content.trim(), isNotEmpty);
      expect(lesson.summary.trim(), isNotEmpty);
      final questions = annualEnglishExercises.where((e) => e.lessonId == lesson.id);
      expect(questions, hasLength(3));
      for (final question in questions) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });
  test('Première French annual course has six complete lessons and eighteen exercises', () {
    expect(annualPremiereFrenchUnits, hasLength(6));
    expect(annualPremiereFrenchChapters, hasLength(6));
    expect(annualPremiereFrenchLessons, hasLength(6));
    expect(annualPremiereFrenchExercises, hasLength(18));
    expect(annualPremiereFrenchLessons.map((lesson) => lesson.id).toSet(), hasLength(6));
    expect(annualPremiereFrenchExercises.map((exercise) => exercise.id).toSet(), hasLength(18));
    for (final lesson in annualPremiereFrenchLessons) {
      expect(lesson.content.trim(), isNotEmpty);
      expect(annualPremiereFrenchExercises.where((exercise) => exercise.lessonId == lesson.id), hasLength(3));
    }
  });

  test('Seconde English annual course is complete and integrated', () {
    expect(annualSecondeEnglishUnits, hasLength(6));
    expect(annualSecondeEnglishChapters, hasLength(6));
    expect(annualSecondeEnglishLessons, hasLength(6));
    expect(annualSecondeEnglishExercises, hasLength(18));
    expect(annualSecondeEnglishSubject.level, SchoolLevel.seconde);
    expect(annualCoreSubjects, contains(annualSecondeEnglishSubject));
    expect(annualCoreChapters.where((chapter) => chapter.subjectId == annualSecondeEnglishSubject.id), hasLength(6));
    expect(annualCoreLessons.where((lesson) => lesson.id.startsWith('core_en_sec_')), hasLength(6));
    expect(annualCoreExercises.where((exercise) => exercise.id.startsWith('core_en_sec_')), hasLength(18));
    for (final unit in annualSecondeEnglishUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('Seconde French annual course is integrated with three exercises per lesson', () {
    expect(annualSecondeFrenchUnits, hasLength(6));
    expect(annualSecondeFrenchChapters, hasLength(6));
    expect(annualSecondeFrenchLessons, hasLength(6));
    expect(annualSecondeFrenchExercises, hasLength(18));
    expect(annualSecondeFrenchSubject.level, SchoolLevel.seconde);
    expect(annualCoreSubjects, contains(annualSecondeFrenchSubject));
    expect(annualCoreLessons.where((lesson) => lesson.id.startsWith('core_fr_sec_')), hasLength(6));
    expect(annualCoreExercises.where((exercise) => exercise.id.startsWith('core_fr_sec_')), hasLength(18));
    for (final lesson in annualSecondeFrenchLessons) {
      expect(lesson.content.trim(), isNotEmpty);
      final questions = annualSecondeFrenchExercises.where((exercise) => exercise.lessonId == lesson.id);
      expect(questions, hasLength(3));
      for (final question in questions) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });


  test('Terminale G2 accounting is restricted to the technical tertiary G2 path', () {
    expect(annualTerminaleComptabiliteG2Units, hasLength(6));
    expect(annualTerminaleComptabiliteG2Chapters, hasLength(6));
    expect(annualTerminaleComptabiliteG2Lessons, hasLength(6));
    expect(annualTerminaleComptabiliteG2Exercises, hasLength(18));
    expect(annualTerminaleComptabiliteG2Subject.level, SchoolLevel.terminale);
    expect(annualTerminaleComptabiliteG2Subject.track, SchoolTrack.technicalTertiary);
    expect(annualTerminaleComptabiliteG2Subject.series, 'G2');
    expect(annualCoreSubjects, contains(annualTerminaleComptabiliteG2Subject));
    expect(subjectMatchesPath(annualTerminaleComptabiliteG2Subject, SchoolLevel.terminale, SchoolTrack.technicalTertiary, 'G2'), isTrue);
    expect(subjectMatchesPath(annualTerminaleComptabiliteG2Subject, SchoolLevel.terminale, SchoolTrack.technicalTertiary, 'G1'), isFalse);
    expect(subjectMatchesPath(annualTerminaleComptabiliteG2Subject, SchoolLevel.terminale, SchoolTrack.scientific, ''), isFalse);
    expect(annualCoreChapters.where((chapter) => chapter.subjectId == annualTerminaleComptabiliteG2Subject.id), hasLength(6));
    expect(annualCoreLessons.where((lesson) => lesson.id.startsWith('core_compta_g2_tle_')), hasLength(6));
    expect(annualCoreExercises.where((exercise) => exercise.id.startsWith('core_compta_g2_')), hasLength(18));
    for (final unit in annualTerminaleComptabiliteG2Units) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('Terminale G2 management course is integrated in the technical tertiary path', () {
    expect(annualTerminaleG2GestionUnits, hasLength(6));
    expect(annualTerminaleG2GestionChapters, hasLength(6));
    expect(annualTerminaleG2GestionLessons, hasLength(6));
    expect(annualTerminaleG2GestionExercises, hasLength(18));
    expect(annualTerminaleG2GestionSubject.level, SchoolLevel.terminale);
    expect(annualTerminaleG2GestionSubject.track, SchoolTrack.technicalTertiary);
    expect(annualTerminaleG2GestionSubject.series, 'G2');
    expect(annualCoreSubjects, contains(annualTerminaleG2GestionSubject));
    expect(subjectMatchesPath(annualTerminaleG2GestionSubject, SchoolLevel.terminale, SchoolTrack.technicalTertiary, 'G2'), isTrue);
    expect(subjectMatchesPath(annualTerminaleG2GestionSubject, SchoolLevel.terminale, SchoolTrack.technicalTertiary, 'G1'), isFalse);
    expect(annualCoreChapters.where((chapter) => chapter.subjectId == annualTerminaleG2GestionSubject.id), hasLength(6));
    expect(annualCoreLessons.where((lesson) => lesson.id.startsWith('core_gestion_g2_tle_')), hasLength(6));
    expect(annualCoreExercises.where((exercise) => exercise.id.startsWith('core_gestion_g2_')), hasLength(18));
    for (final unit in annualTerminaleG2GestionUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });


  test('5e, 4e and 3e French, English and SVT have visible annual chapters', () {
    final secondaryUnits = [
      ...annualSecondaryFrenchUnits.where((unit) => unit.level != SchoolLevel.sixieme)
          .map((unit) => (level: unit.level, subjectId: unit.subjectId, chapterId: unit.chapterId, lessonId: unit.lessonId)),
      ...annualSecondaryEnglishUnits.where((unit) => unit.level != SchoolLevel.sixieme)
          .map((unit) => (level: unit.level, subjectId: unit.subjectId, chapterId: unit.chapterId, lessonId: unit.lessonId)),
      ...annualSecondarySvtUnits.where((unit) => unit.level != SchoolLevel.sixieme)
          .map((unit) => (level: unit.level, subjectId: unit.subjectId, chapterId: unit.chapterId, lessonId: unit.lessonId)),
    ];
    for (final unit in secondaryUnits) {
      expect(annualCoreSubjects.any((subject) => subject.id == unit.subjectId && subject.level == unit.level), isTrue,
          reason: 'La matière ${unit.subjectId} doit être proposée au bon niveau.');
      expect(annualCoreChapters.any((chapter) => chapter.id == unit.chapterId && chapter.subjectId == unit.subjectId), isTrue,
          reason: 'Le chapitre ${unit.chapterId} doit être rattaché à sa matière.');
      expect(annualCoreLessons.any((lesson) => lesson.id == unit.lessonId), isTrue);
      expect(annualCoreExercises.where((exercise) => exercise.lessonId == unit.lessonId), hasLength(3));
    }
  });

  test('primary science and technology lessons are part of the core catalog', () {
    expect(annualScienceUnits, hasLength(12));
    expect(annualScienceLessons, hasLength(12));
    expect(annualScienceExercises, hasLength(36));
    expect(annualCoreSubjects, hasLength(131));
    expect(annualCoreLessons, hasLength(549));
    expect(annualCoreExercises, hasLength(1647));
    expect(annualCoreLessons.map((l) => l.id).toSet(), hasLength(549));
    expect(annualCoreExercises.map((e) => e.id).toSet(), hasLength(1647));
  });

  test('Seconde C and D physics and chemistry are included as core lessons', () {
    expect(annualSecondeCdPhysicsUnits, hasLength(8));
    expect(annualSecondeCdPhysicsChapters, hasLength(8));
    expect(annualSecondeCdPhysicsLessons, hasLength(8));
    expect(annualSecondeCdPhysicsExercises, hasLength(24));
    expect(annualSecondeCdPhysicsLessons.map((l) => l.id).toSet(), hasLength(8));
    expect(annualSecondeCdPhysicsExercises.map((e) => e.id).toSet(), hasLength(24));
    for (final unit in annualSecondeCdPhysicsUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('primary mathematics units have complete exercises', () {
    expect(annualMathUnits, hasLength(18));
    expect(annualMathLessons, hasLength(18));
    expect(annualMathExercises, hasLength(54));
    for (final lesson in annualMathLessons) {
      expect(lesson.content.trim(), isNotEmpty);
      final questions = annualMathExercises.where((e) => e.lessonId == lesson.id);
      expect(questions, hasLength(3));
      for (final question in questions) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('Seconde mathematics adds geometry, variation, algorithms and trigonometry', () {
    expect(annualSecondeMathUnits, hasLength(11));
    expect(annualSecondeMathLessons, hasLength(11));
    expect(annualSecondeMathChapters, hasLength(11));
    expect(annualSecondeMathExercises, hasLength(33));
    expect(annualSecondeMathLessons.map((l) => l.id).toSet(), hasLength(11));
    expect(annualSecondeMathExercises.map((e) => e.id).toSet(), hasLength(33));
    for (final unit in annualSecondeMathUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('Terminale scientific mathematics annual program is integrated and complete', () {
    expect(annualTerminaleMathUnits, hasLength(8));
    expect(annualTerminaleMathChapters, hasLength(8));
    expect(annualTerminaleMathLessons, hasLength(8));
    expect(annualTerminaleMathExercises, hasLength(24));
    expect(annualTerminaleMathSubject.level, SchoolLevel.terminale);
    expect(annualTerminaleMathSubject.track, SchoolTrack.scientific);
    expect(annualCoreSubjects, contains(annualTerminaleMathSubject));
    expect(annualCoreLessons.where((lesson) => lesson.id.startsWith('core_math_tle_')), hasLength(8));
    expect(annualCoreExercises.where((exercise) => exercise.id.startsWith('core_tle_')), hasLength(24));
    for (final unit in annualTerminaleMathUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('Terminale scientific SVT annual program is integrated and complete', () {
    expect(annualTerminaleSvtUnits, hasLength(6));
    expect(annualTerminaleSvtChapters, hasLength(6));
    expect(annualTerminaleSvtLessons, hasLength(6));
    expect(annualTerminaleSvtExercises, hasLength(18));
    expect(annualTerminaleSvtSubject.level, SchoolLevel.terminale);
    expect(annualTerminaleSvtSubject.track, SchoolTrack.scientific);
    expect(annualCoreSubjects, contains(annualTerminaleSvtSubject));
    expect(annualCoreLessons.where((lesson) => lesson.id.startsWith('core_svt_tle_')), hasLength(6));
    expect(annualCoreExercises.where((exercise) => exercise.id.startsWith('core_svt_tle_')), hasLength(18));
    for (final unit in annualTerminaleSvtUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('Première scientific SVT annual program is integrated and complete', () {
    expect(annualPremiereSvtUnits, hasLength(6));
    expect(annualPremiereSvtChapters, hasLength(6));
    expect(annualPremiereSvtLessons, hasLength(6));
    expect(annualPremiereSvtExercises, hasLength(18));
    expect(annualPremiereSvtSubject.level, SchoolLevel.premiere);
    expect(annualPremiereSvtSubject.track, SchoolTrack.scientific);
    expect(annualCoreSubjects, contains(annualPremiereSvtSubject));
    expect(annualCoreLessons.where((lesson) => lesson.id.startsWith('core_svt_1ere_')), hasLength(6));
    expect(annualCoreExercises.where((exercise) => exercise.id.startsWith('core_svt_1ere_')), hasLength(18));
    for (final unit in annualPremiereSvtUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('Première scientific physics and chemistry annual program is integrated and complete', () {
    expect(annualPremierePhysicsUnits, hasLength(8));
    expect(annualPremierePhysicsChapters, hasLength(8));
    expect(annualPremierePhysicsLessons, hasLength(8));
    expect(annualPremierePhysicsExercises, hasLength(24));
    expect(annualPremierePhysicsSubject.level, SchoolLevel.premiere);
    expect(annualPremierePhysicsSubject.track, SchoolTrack.scientific);
    expect(annualCoreSubjects, contains(annualPremierePhysicsSubject));
    expect(annualCoreLessons.where((lesson) => lesson.id.startsWith('core_pc_1ere_')), hasLength(8));
    expect(annualCoreExercises.where((exercise) => exercise.id.startsWith('core_pc_1')), hasLength(24));
    for (final unit in annualPremierePhysicsUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('Terminale scientific physics and chemistry annual program is integrated and complete', () {
    expect(annualTerminalePhysicsUnits, hasLength(8));
    expect(annualTerminalePhysicsChapters, hasLength(8));
    expect(annualTerminalePhysicsLessons, hasLength(8));
    expect(annualTerminalePhysicsExercises, hasLength(24));
    expect(annualTerminalePhysicsSubject.level, SchoolLevel.terminale);
    expect(annualTerminalePhysicsSubject.track, SchoolTrack.scientific);
    expect(annualCoreSubjects, contains(annualTerminalePhysicsSubject));
    expect(annualCoreLessons.where((lesson) => lesson.id.startsWith('core_pc_tle_')), hasLength(8));
    expect(annualCoreExercises.where((exercise) => exercise.id.startsWith('core_pc_tle_')), hasLength(24));
    for (final unit in annualTerminalePhysicsUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('secondary physics and chemistry courses are regular lessons', () {
    expect(annualPhysicsUnits, hasLength(14));
    expect(annualPhysicsLessons, hasLength(14));
    expect(annualPhysicsExercises, hasLength(42));
    expect(annualPhysicsSubjects.map((s) => s.level).toSet(), {
      SchoolLevel.sixieme, SchoolLevel.cinquieme, SchoolLevel.quatrieme, SchoolLevel.troisieme,
    });
    for (final lesson in annualPhysicsLessons) {
      expect(lesson.content.trim(), isNotEmpty);
      final questions = annualPhysicsExercises.where((e) => e.lessonId == lesson.id);
      expect(questions, hasLength(3));
      for (final question in questions) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('history, geography and civics are standard middle-school courses', () {
    expect(annualHistoryCivicsUnits, hasLength(29));
    expect(annualHistoryCivicsLessons, hasLength(29));
    expect(annualHistoryCivicsExercises, hasLength(87));
    expect(annualHistoryCivicsSubjects, hasLength(6));
    expect(annualHistoryCivicsLessons.map((l) => l.id).toSet(), hasLength(29));
    expect(annualHistoryCivicsExercises.map((e) => e.id).toSet(), hasLength(87));
    for (final unit in annualHistoryCivicsUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('middle-school mathematics lessons cover fractions, geometry and functions', () {
    expect(annualSecondaryMathUnits, hasLength(36));
    expect(annualSecondaryMathLessons, hasLength(36));
    expect(annualSecondaryMathExercises, hasLength(108));
    expect(annualSecondaryMathLessons.map((l) => l.id).toSet(), hasLength(36));
    expect(annualSecondaryMathExercises.map((e) => e.id).toSet(), hasLength(108));
    for (final unit in annualSecondaryMathUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('middle-school French lessons include grammar, reading and writing', () {
    expect(annualSecondaryFrenchUnits, hasLength(30));
    expect(annualSecondaryFrenchLessons, hasLength(30));
    expect(annualSecondaryFrenchExercises, hasLength(90));
    expect(annualSecondaryFrenchLessons.map((l) => l.id).toSet(), hasLength(30));
    expect(annualSecondaryFrenchExercises.map((e) => e.id).toSet(), hasLength(90));
    for (final unit in annualSecondaryFrenchUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('middle-school SVT lessons cover environment, geology and health', () {
    expect(annualSecondarySvtUnits, hasLength(23));
    expect(annualSecondarySvtLessons, hasLength(23));
    expect(annualSecondarySvtExercises, hasLength(69));
    expect(annualSecondarySvtLessons.map((l) => l.id).toSet(), hasLength(23));
    expect(annualSecondarySvtExercises.map((e) => e.id).toSet(), hasLength(69));
    for (final unit in annualSecondarySvtUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('high-school history and civics units are complete and core', () {
    expect(annualLyceeHistoryCivicsUnits, hasLength(12));
    expect(annualLyceeHistoryCivicsLessons, hasLength(12));
    expect(annualLyceeHistoryCivicsExercises, hasLength(36));
    expect(annualLyceeHistoryCivicsSubjects, hasLength(6));
    expect(annualLyceeHistoryCivicsLessons.map((l) => l.id).toSet(), hasLength(12));
    expect(annualLyceeHistoryCivicsExercises.map((e) => e.id).toSet(), hasLength(36));
    for (final unit in annualLyceeHistoryCivicsUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('seconde physics and chemistry course covers the annual foundations', () {
    expect(annualSecondePhysicsUnits, hasLength(8));
    expect(annualSecondePhysicsLessons, hasLength(8));
    expect(annualSecondePhysicsExercises, hasLength(24));
    expect(annualSecondeCdPhysicsUnits, hasLength(8));
    expect(annualSecondeCdPhysicsLessons, hasLength(8));
    expect(annualSecondeCdPhysicsExercises, hasLength(24));
    expect(annualSecondePhysicsSubject.totalChapters, 8);
    expect(annualSecondeCdPhysicsSubject.totalChapters, 8);
    expect(annualSecondePhysicsSubject.track, SchoolTrack.generalLiterary);
    expect(annualSecondePhysicsSubject.series, 'A4');
    expect(annualSecondeCdPhysicsSubject.track, SchoolTrack.scientific);
    expect(subjectMatchesPath(annualSecondePhysicsSubject, SchoolLevel.seconde, SchoolTrack.generalLiterary, 'A4'), isTrue);
    expect(subjectMatchesPath(annualSecondePhysicsSubject, SchoolLevel.seconde, SchoolTrack.scientific, 'C'), isFalse);
    expect(subjectMatchesPath(annualSecondeCdPhysicsSubject, SchoolLevel.seconde, SchoolTrack.scientific, 'D'), isTrue);
    expect(subjectMatchesPath(annualSecondeCdPhysicsSubject, SchoolLevel.seconde, SchoolTrack.generalLiterary, 'A4'), isFalse);
    expect(annualSecondePhysicsLessons.map((l) => l.id).toSet(), hasLength(8));
    expect(annualSecondePhysicsExercises.map((e) => e.id).toSet(), hasLength(24));
    expect(annualSecondeCdPhysicsLessons.map((l) => l.id).toSet(), hasLength(8));
    expect(annualSecondeCdPhysicsExercises.map((e) => e.id).toSet(), hasLength(24));
    for (final unit in annualSecondePhysicsUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }

    for (final unit in annualSecondeCdPhysicsUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('Seconde SVT lessons are filtered by A4 versus C/D series', () {
    expect(annualSecondeSvtUnits, hasLength(16));
    expect(annualSecondeSvtLessons, hasLength(16));
    expect(annualSecondeSvtExercises, hasLength(48));
    expect(annualSecondeCdSvtSubject.totalChapters, 6);
    expect(annualSecondeCdSvtSubject.track, SchoolTrack.scientific);
    final a4Subject = demoSubjects.firstWhere((s) => s.id == 'seconde_svt');
    expect(a4Subject.track, SchoolTrack.generalLiterary);
    expect(a4Subject.series, 'A4');
    expect(subjectMatchesPath(a4Subject, SchoolLevel.seconde, SchoolTrack.generalLiterary, 'A4'), isTrue);
    expect(subjectMatchesPath(a4Subject, SchoolLevel.seconde, SchoolTrack.scientific, 'C'), isFalse);
    expect(subjectMatchesPath(annualSecondeCdSvtSubject, SchoolLevel.seconde, SchoolTrack.scientific, 'D'), isTrue);
    expect(subjectMatchesPath(annualSecondeCdSvtSubject, SchoolLevel.seconde, SchoolTrack.generalLiterary, 'A4'), isFalse);
    expect(annualSecondeSvtLessons.map((l) => l.id).toSet(), hasLength(16));
    expect(annualSecondeSvtExercises.map((e) => e.id).toSet(), hasLength(48));
    for (final unit in annualSecondeSvtUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });


  test('Terminale scientific English annual course is complete and integrated', () {
    expect(annualTerminaleEnglishUnits, hasLength(6));
    expect(annualTerminaleEnglishChapters, hasLength(6));
    expect(annualTerminaleEnglishLessons, hasLength(6));
    expect(annualTerminaleEnglishExercises, hasLength(18));
    expect(annualTerminaleEnglishSubject.level, SchoolLevel.terminale);
    expect(annualTerminaleEnglishSubject.track, SchoolTrack.scientific);
    expect(annualCoreSubjects, contains(annualTerminaleEnglishSubject));
    expect(annualCoreChapters.where((c) => c.subjectId == annualTerminaleEnglishSubject.id), hasLength(6));
    expect(annualCoreLessons.where((l) => l.id.startsWith('core_en_tle_')), hasLength(6));
    expect(annualCoreExercises.where((e) => e.id.startsWith('core_en_tle_')), hasLength(18));
    for (final unit in annualTerminaleEnglishUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('Terminale philosophy annual program is complete and integrated for all streams', () {
    expect(annualTerminalePhilosophyUnits, hasLength(6));
    expect(annualTerminalePhilosophyChapters, hasLength(6));
    expect(annualTerminalePhilosophyLessons, hasLength(6));
    expect(annualTerminalePhilosophyExercises, hasLength(18));
    expect(annualTerminalePhilosophySubject.level, SchoolLevel.terminale);
    expect(annualTerminalePhilosophySubject.track, isNull);
    expect(annualCoreSubjects, contains(annualTerminalePhilosophySubject));
    expect(annualCoreChapters.where((c) => c.subjectId == annualTerminalePhilosophySubject.id), hasLength(6));
    expect(annualCoreLessons.where((l) => l.id.startsWith('core_philo_tle_')), hasLength(6));
    expect(annualCoreExercises.where((e) => e.id.startsWith('core_philo_tle_')), hasLength(18));
    for (final unit in annualTerminalePhilosophyUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('Terminale French annual program is complete and integrated for all streams', () {
    expect(annualTerminaleFrenchUnits, hasLength(6));
    expect(annualTerminaleFrenchChapters, hasLength(6));
    expect(annualTerminaleFrenchLessons, hasLength(6));
    expect(annualTerminaleFrenchExercises, hasLength(18));
    expect(annualTerminaleFrenchSubject.level, SchoolLevel.terminale);
    expect(annualTerminaleFrenchSubject.track, isNull);
    expect(annualCoreSubjects, contains(annualTerminaleFrenchSubject));
    expect(annualCoreChapters.where((c) => c.subjectId == annualTerminaleFrenchSubject.id), hasLength(6));
    expect(annualCoreLessons.where((l) => l.id.startsWith('core_fr_tle_')), hasLength(6));
    expect(annualCoreExercises.where((e) => e.id.startsWith('core_fr_tle_')), hasLength(18));
    for (final unit in annualTerminaleFrenchUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  test('middle-school English lessons have complete grammar and communication practice', () {
    expect(annualSecondaryEnglishUnits, hasLength(30));
    expect(annualSecondaryEnglishChapters, hasLength(30));
    expect(annualSecondaryEnglishLessons, hasLength(30));
    expect(annualSecondaryEnglishExercises, hasLength(90));
    expect(annualCoreChapters.where((c) => c.id.startsWith('core_secondary_english_')).length, 12);
    expect(annualCoreLessons.where((l) => l.id.startsWith('core_en_6e_') || l.id.startsWith('core_en_5e_') || l.id.startsWith('core_en_4e_') || l.id.startsWith('core_en_3e_')).length, 30);
    expect(annualCoreExercises.where((e) => e.id.startsWith('core_en_6e_') || e.id.startsWith('core_en_5e_') || e.id.startsWith('core_en_4e_') || e.id.startsWith('core_en_3e_')).length, 90);
    expect(annualSecondaryEnglishLessons.map((l) => l.id).toSet(), hasLength(30));
    expect(annualSecondaryEnglishExercises.map((e) => e.id).toSet(), hasLength(90));
    for (final unit in annualSecondaryEnglishUnits) {
      expect(unit.content.trim(), isNotEmpty);
      expect(unit.exercises, hasLength(3));
      for (final question in unit.exercises) {
        expect(question.options.length, greaterThanOrEqualTo(3));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(question.explanation.trim(), isNotEmpty);
      }
    }
  });

  

  

  

    test('secondary annual lessons are integrated into existing subject chapters', () {
    final lessons = <Lesson>[
      ...annualSecondaryMathLessons,
      ...annualSecondaryFrenchLessons,
      ...annualSecondaryEnglishLessons,
      ...annualSecondarySvtLessons,
    ];
    expect(lessons, hasLength(119));
    final demoChapterIds = {
      ...demoChapters.map((chapter) => chapter.id),
      ...annualCoreChapters.map((chapter) => chapter.id),
    };
    for (final lesson in lessons) {
      expect(demoChapterIds, contains(lesson.chapterId), reason: lesson.id);
    }
    final subjectPaths = <SchoolLevel, List<String>>{
      SchoolLevel.cinquieme: ['cinq_math', 'cinq_fr', 'cinq_ang', 'cinq_svt'],
      SchoolLevel.quatrieme: ['quatre_math', 'quatre_fr', 'quatre_ang', 'quatre_svt'],
      SchoolLevel.troisieme: ['trois_math', 'trois_fr', 'trois_ang', 'trois_svt'],
    };
    for (final entry in subjectPaths.entries) {
      for (final id in entry.value) {
        final subject = mergeSubjectsByPath(demoSubjects, annualCoreSubjects).firstWhere(
          (s) => s.id == id && s.level == entry.key,
        );
        final chapterCount = [...demoChapters, ...annualCoreChapters].where((c) => c.subjectId == id).length;
        expect(subject.totalChapters, greaterThanOrEqualTo(7));
        expect(chapterCount, subject.totalChapters, reason: '$id: ${subject.totalChapters} déclaré(s), $chapterCount chapitre(s) trouvé(s)');
      }
    }
  });

test('6e existing subject chapters match their declared annual totals', () {
    for (final id in ['math', 'fr', 'anglais', 'svt', 'hist']) {
      final subject = demoSubjects.firstWhere(
        (s) => s.id == id && s.level == SchoolLevel.sixieme,
      );
      expect(demoChapters.where((chapter) => chapter.subjectId == id).length,
          subject.totalChapters);
    }
  });

  test('3e physics chapters complete the existing subject and are reachable', () {
    final demoCount = demoChapters.where((c) => c.subjectId == 'trois_pc').length;
    final coreChapters = annualPhysicsChapters.where((c) => c.subjectId == 'trois_pc').toList();
    expect(demoCount, 6);
    expect(coreChapters, hasLength(5));
    expect(coreChapters.map((c) => c.id).toSet(), hasLength(5));
    expect(coreChapters.map((c) => c.order).toSet(), {2, 3, 4, 5, 6});
    final annualSubject = annualPhysicsSubjects.firstWhere((s) => s.id == 'trois_pc' && s.level == SchoolLevel.troisieme);
    expect(annualSubject.totalChapters, 11);
    expect(demoCount + coreChapters.length, annualSubject.totalChapters);
    final chapterIds = coreChapters.map((chapter) => chapter.id).toSet();
    final lessons = annualPhysicsLessons.where((lesson) => chapterIds.contains(lesson.chapterId)).toList();
    expect(lessons, hasLength(5));
    final lessonIds = lessons.map((l) => l.id).toSet();
    expect(annualPhysicsExercises.where((e) => lessonIds.contains(e.lessonId)), hasLength(15));
  });

  test('demo and core subject cards are merged by school path', () {
    final merged = mergeSubjectsByPath(demoSubjects, annualCoreSubjects.whereType<Subject>());
    final a4Svt = merged.where((subject) =>
        subject.id == 'seconde_svt' &&
        subject.level == SchoolLevel.seconde &&
        subject.track == SchoolTrack.generalLiterary &&
        subject.series == 'A4').toList();
    expect(a4Svt, hasLength(1));
    expect(a4Svt.single.totalChapters, 15);
    final threePc = merged.where((subject) => subject.id == 'trois_pc' && subject.level == SchoolLevel.troisieme).toList();
    expect(threePc, hasLength(1));
    expect(threePc.single.totalChapters, 11);
    final keys = merged.map((subject) =>
        '${subject.id}|${subject.level.name}|${subject.track?.name ?? ''}|${subject.series ?? ''}').toSet();
    expect(keys, hasLength(merged.length));
  });

  test('all core annual lessons and exercises are connected to real course content', () {
    final chapterIds = <String>{
      ...demoChapters.map((chapter) => chapter.id),
      ...annualCoreChapters.map((chapter) => chapter.id),
    };
    final coreLessonIds = annualCoreLessons.map((lesson) => lesson.id).toSet();
    final coreExerciseIds = annualCoreExercises.map((exercise) => exercise.id).toSet();
    expect(coreLessonIds, hasLength(annualCoreLessons.length));
    expect(coreExerciseIds, hasLength(annualCoreExercises.length));

    final exerciseCounts = <String, int>{};
    for (final exercise in annualCoreExercises) {
      exerciseCounts.update(exercise.lessonId, (count) => count + 1, ifAbsent: () => 1);
      expect(exercise.options.length, greaterThanOrEqualTo(3), reason: exercise.id);
      expect(exercise.correctIndex, inInclusiveRange(0, exercise.options.length - 1), reason: exercise.id);
      expect(exercise.explanation.trim(), isNotEmpty, reason: exercise.id);
    }
    for (final lesson in annualCoreLessons) {
      expect(lesson.title.trim(), isNotEmpty, reason: lesson.id);
      expect(lesson.summary.trim(), isNotEmpty, reason: lesson.id);
      expect(lesson.content.trim(), isNotEmpty, reason: lesson.id);
      expect(chapterIds, contains(lesson.chapterId), reason: lesson.id);
      expect(exerciseCounts[lesson.id], 3, reason: lesson.id);
    }
    expect(exerciseCounts.keys.toSet(), coreLessonIds);
  });

  test('every annual core chapter, lesson and exercise is reachable from its parent', () {
    final subjectIds = {
      ...demoSubjects.map((subject) => subject.id),
      ...annualCoreSubjects.whereType<Subject>().map((subject) => subject.id),
    };
    final chapters = [...demoChapters, ...annualCoreChapters];
    final chapterIds = chapters.map((chapter) => chapter.id).toSet();
    final lessons = [...demoLessons, ...annualCoreLessons];
    final lessonIds = lessons.map((lesson) => lesson.id).toSet();

    final orphanChapters = annualCoreChapters
        .where((chapter) => !subjectIds.contains(chapter.subjectId))
        .map((chapter) => '${chapter.id} -> ${chapter.subjectId}')
        .toList();
    final orphanLessons = annualCoreLessons
        .where((lesson) => !chapterIds.contains(lesson.chapterId))
        .map((lesson) => '${lesson.id} -> ${lesson.chapterId}')
        .toList();
    final orphanExercises = annualCoreExercises
        .where((exercise) => !lessonIds.contains(exercise.lessonId))
        .map((exercise) => '${exercise.id} -> ${exercise.lessonId}')
        .toList();

    expect(orphanChapters, isEmpty, reason: 'Core chapters must appear under an existing subject.');
    expect(orphanLessons, isEmpty, reason: 'Core lessons must appear inside an existing chapter.');
    expect(orphanExercises, isEmpty, reason: 'Core exercises must open their corresponding lesson.');
  });


}
