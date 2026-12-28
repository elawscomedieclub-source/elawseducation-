import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/data/sample/annual_core_supplementary_subjects.dart';
import 'package:proftogo/data/models/models.dart';

void main() {
  group('Matières transversales complémentaires — CP1 à Terminale', () {
    test('chaque matière possède trois chapitres, leçons et exercices corrigés', () {
      expect(supplementarySubjects, isNotEmpty);
      for (final subject in supplementarySubjects) {
        final chapters = supplementaryChapters
            .where((item) => item.subjectId == subject.id).toList();
        expect(chapters, hasLength(subject.totalChapters), reason: subject.id);
        for (final chapter in chapters) {
          final lesson = supplementaryLessons
              .where((item) => item.chapterId == chapter.id).toList();
          expect(lesson, hasLength(1), reason: chapter.id);
          final exercises = supplementaryExercises
              .where((item) => item.lessonId == lesson.single.id).toList();
          expect(exercises, hasLength(3), reason: lesson.single.id);
          for (final exercise in exercises) {
            expect(exercise.options, hasLength(3), reason: exercise.id);
            expect(exercise.correctIndex,
                inInclusiveRange(0, exercise.options.length - 1),
                reason: exercise.id);
            expect(exercise.explanation.trim(), isNotEmpty, reason: exercise.id);
          }
        }
      }
    });

    test('les identifiants des matières, chapitres, leçons et exercices sont uniques', () {
      expect(supplementarySubjects.map((e) => e.id).toSet(),
          hasLength(supplementarySubjects.length));
      expect(supplementaryChapters.map((e) => e.id).toSet(),
          hasLength(supplementaryChapters.length));
      expect(supplementaryLessons.map((e) => e.id).toSet(),
          hasLength(supplementaryLessons.length));
      expect(supplementaryExercises.map((e) => e.id).toSet(),
          hasLength(supplementaryExercises.length));
    });

    test('les matières complémentaires couvrent les treize niveaux', () {
      final levels = supplementarySubjects.map((e) => e.level).toSet();
      expect(levels, containsAll(SchoolLevel.values));
    });
  });
}
