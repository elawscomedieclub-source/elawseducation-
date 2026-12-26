import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/data/models/models.dart';
import 'package:proftogo/data/sample/annual_core_catalog.dart';
import 'package:proftogo/data/sample/sample_data.dart';
import 'package:proftogo/data/sample/supplemental_curriculum.dart';

void main() {
  test('every annual core exercise has a valid question, options, answer and explanation', () {
    final ids = annualCoreExercises.map((exercise) => exercise.id).toSet();
    expect(ids, hasLength(annualCoreExercises.length));
    for (final exercise in annualCoreExercises) {
      expect(exercise.question.trim(), isNotEmpty, reason: exercise.id);
      expect(exercise.options.length, greaterThanOrEqualTo(2), reason: exercise.id);
      final normalized = exercise.options
          .map((option) => option.trim().replaceAll(RegExp(r'\s+'), ' '))
          .toList();
      expect(normalized.every((option) => option.isNotEmpty), isTrue,
          reason: 'Option vide : ${exercise.id}');
      expect(normalized.toSet(), hasLength(normalized.length),
          reason: 'Options identiques : ${exercise.id}');
      expect(exercise.correctIndex, inInclusiveRange(0, normalized.length - 1),
          reason: 'Index de réponse incorrect : ${exercise.id}');
      expect(exercise.explanation.trim(), isNotEmpty,
          reason: 'Explication manquante : ${exercise.id}');
    }
  });

  test('every annual core lesson has at least one linked exercise', () {
    final exerciseLessonIds =
        annualCoreExercises.map((exercise) => exercise.lessonId).toSet();
    for (final lesson in annualCoreLessons) {
      expect(exerciseLessonIds, contains(lesson.id), reason: lesson.id);
    }
  });

  test('les identifiants des exercices restent uniques entre les trois banques', () {
    final allExerciseIds = <String>[
      ...demoExercises.map((exercise) => exercise.id),
      ...annualCoreExercises.map((exercise) => exercise.id),
      ...supplementalLessons.expand((lesson) =>
          lesson.questions.map((question) => question.id)),
    ];
    expect(
      allExerciseIds.toSet(),
      hasLength(allExerciseIds.length),
      reason: 'Un identifiant partagé pourrait mélanger les réponses et la progression de deux exercices.',
    );
  });

  test('chaque chapitre annuel est relié à une matière existante', () {
    final subjectIds = {
      ...demoSubjects.map((subject) => subject.id),
      ...annualCoreSubjects.map((subject) => subject.id),
    };
    for (final chapter in annualCoreChapters) {
      expect(subjectIds, contains(chapter.subjectId),
          reason: 'Matière absente pour le chapitre ${chapter.id}');
    }
  });

  test('chaque leçon annuelle est reliée à un chapitre existant', () {
    final chapterIds = {
      ...demoChapters.map((chapter) => chapter.id),
      ...annualCoreChapters.map((chapter) => chapter.id),
    };
    for (final lesson in annualCoreLessons) {
      expect(chapterIds, contains(lesson.chapterId),
          reason: 'Chapitre absent pour la leçon ${lesson.id}');
    }
  });

  test('chaque exercice annuel est relié à une leçon existante', () {
    final lessonIds = {
      ...demoLessons.map((lesson) => lesson.id),
      ...annualCoreLessons.map((lesson) => lesson.id),
    };
    for (final exercise in annualCoreExercises) {
      expect(lessonIds, contains(exercise.lessonId),
          reason: 'Leçon absente pour l’exercice ${exercise.id}');
    }
  });


  test('chaque matière technique annuelle publiée possède un parcours pédagogique relié', () {
    final technicalSubjects = annualCoreSubjects.where((subject) =>
        subject.track == SchoolTrack.technicalTertiary ||
        subject.track == SchoolTrack.technicalIndustrial);
    expect(technicalSubjects, isNotEmpty);

    for (final subject in technicalSubjects) {
      final chapters = annualCoreChapters
          .where((chapter) => chapter.subjectId == subject.id)
          .toList();
      expect(chapters, isNotEmpty,
          reason: 'Aucun chapitre annuel relié à ${subject.id}.');

      final chapterIds = chapters.map((chapter) => chapter.id).toSet();
      final lessons = annualCoreLessons
          .where((lesson) => chapterIds.contains(lesson.chapterId))
          .toList();
      expect(lessons, isNotEmpty,
          reason: 'Aucune leçon reliée aux chapitres de ${subject.id}.');

      final lessonIds = lessons.map((lesson) => lesson.id).toSet();
      final exercises = annualCoreExercises
          .where((exercise) => lessonIds.contains(exercise.lessonId))
          .toList();
      expect(exercises, isNotEmpty,
          reason: 'Aucun exercice corrigé relié aux leçons de ${subject.id}.');

      for (final chapter in chapters) {
        expect(lessons.any((lesson) => lesson.chapterId == chapter.id), isTrue,
            reason: 'Chapitre technique sans leçon : ${chapter.id}.');
      }
      for (final lesson in lessons) {
        expect(exercises.any((exercise) => exercise.lessonId == lesson.id), isTrue,
            reason: 'Leçon technique sans exercice : ${lesson.id}.');
      }
    }
  });


  test('chaque chapitre et matière du catalogue annuel possède du contenu relié', () {
    for (final chapter in annualCoreChapters) {
      expect(
        annualCoreLessons.any((lesson) => lesson.chapterId == chapter.id),
        isTrue,
        reason: 'Chapitre annuel sans leçon : ${chapter.id}.',
      );
    }

    for (final subject in annualCoreSubjects) {
      expect(
        annualCoreChapters.any((chapter) => chapter.subjectId == subject.id),
        isTrue,
        reason: 'Matière annuelle sans chapitre : ${subject.id}.',
      );
    }
  });

}
