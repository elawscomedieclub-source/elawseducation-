import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/data/sample/annual_core_catalog.dart';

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

    for (final lessonId in technicalLessonIds) {
      final questions = annualCoreExercises
          .where((exercise) => exercise.lessonId == lessonId)
          .toList()
        ..sort((a, b) => a.id.compareTo(b.id));

      expect(questions, hasLength(3), reason: lessonId);
      expect(questions[0].question, contains('Mise en pratique'),
          reason: lessonId);
      expect(questions[1].question, contains('Notion technique'),
          reason: lessonId);
      expect(questions[2].question, contains('Justification professionnelle'),
          reason: lessonId);

      for (final question in questions) {
        expect(question.options, hasLength(3), reason: question.id);
        expect(question.options.toSet(), hasLength(3), reason: question.id);
        expect(question.correctIndex, 0, reason: question.id);
        expect(question.explanation.trim(), isNotEmpty, reason: question.id);
      }
    }
  });
}
