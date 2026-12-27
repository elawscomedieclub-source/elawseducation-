import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/data/sample/annual_core_catalog.dart';
import 'package:proftogo/data/models/models.dart';

void main() {
  test('les parcours techniques évaluent trois dimensions distinctes par leçon', () {
    final technicalSubjectIds = annualCoreSubjects
        .where((subject) => subject.id.startsWith('technical_prep_'))
        .map((subject) => subject.id)
        .toSet();
    final technicalChapterIds = annualCoreChapters
        .where((chapter) => technicalSubjectIds.contains(chapter.subjectId))
        .map((chapter) => chapter.id)
        .toSet();
    final technicalLessonIds = annualCoreLessons
        .where((lesson) => technicalChapterIds.contains(lesson.chapterId))
        .map((lesson) => lesson.id)
        .toSet();

    expect(technicalSubjectIds, hasLength(27));
    expect(technicalLessonIds, hasLength(81));

    final subjectsById = {
      for (final subject in annualCoreSubjects.where((s) => technicalSubjectIds.contains(s.id)))
        subject.id: subject,
    };
    final chaptersById = {
      for (final chapter in annualCoreChapters.where((c) => technicalChapterIds.contains(c.id)))
        chapter.id: chapter,
    };

    for (final lessonId in technicalLessonIds) {
      final lesson = annualCoreLessons.firstWhere((item) => item.id == lessonId);
      final chapter = chaptersById[lesson.chapterId]!;
      final subject = subjectsById[chapter.subjectId]!;
      expect(lesson.content, contains('Situation professionnelle :'),
          reason: lessonId);
      expect(lesson.summary, contains('Travail demandé :'), reason: lessonId);
      if (subject.level == SchoolLevel.seconde) {
        expect(lesson.summary, contains('repérer les informations'),
            reason: lessonId);
      } else if (subject.level == SchoolLevel.premiere) {
        expect(lesson.summary, contains('méthode ordonnée'),
            reason: lessonId);
      } else {
        expect(lesson.summary, contains('analyser les contraintes'),
            reason: lessonId);
      }

      final questions = annualCoreExercises
          .where((exercise) => exercise.lessonId == lessonId)
          .toList()
        ..sort((a, b) => a.id.compareTo(b.id));

      expect(questions, hasLength(3), reason: lessonId);
      expect(questions[0].question, contains('Situation :'),
          reason: lessonId);
      expect(questions[1].question, contains('Notion technique'),
          reason: lessonId);
      expect(questions[2].question, contains('Justification professionnelle'),
          reason: lessonId);

      expect(questions[0].options.first.length, greaterThan(60),
          reason: 'La réponse pratique doit décrire une action contextualisée : $lessonId');

      for (final question in questions) {
        expect(question.options, hasLength(3), reason: question.id);
        expect(question.options.toSet(), hasLength(3), reason: question.id);
        expect(question.correctIndex, 0, reason: question.id);
        expect(question.explanation.trim(), isNotEmpty, reason: question.id);
      }
    }

  test('les 81 situations techniques ont des consignes différenciées', () {
    final technicalChapterIds = annualCoreChapters
        .where((chapter) => chapter.subjectId.startsWith('technical_prep_'))
        .map((chapter) => chapter.id)
        .toSet();
    final lessons = annualCoreLessons
        .where((lesson) => technicalChapterIds.contains(lesson.chapterId))
        .toList();
    final summaries = lessons.map((lesson) => lesson.summary).toSet();

    expect(lessons, hasLength(81));
    expect(summaries, hasLength(81));
    expect(
      lessons.every((lesson) =>
          lesson.summary.contains('Travail demandé :') &&
          lesson.content.contains('Situation professionnelle :')),
      isTrue,
    );
  });
  });
}
