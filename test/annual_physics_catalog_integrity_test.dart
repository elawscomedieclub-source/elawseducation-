import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/data/sample/annual_core_physics.dart';
import 'package:proftogo/data/sample/sample_data.dart';

void main() {
  group('Catalogue annuel de physique-chimie — cohérence des effectifs', () {
    test('le nombre de chapitres affiché correspond aux chapitres annuels et aux chapitres existants', () {
      expect(annualPhysicsSubjects, isNotEmpty);
      for (final subject in annualPhysicsSubjects) {
        final actualCount = annualPhysicsChapters
                .where((chapter) => chapter.subjectId == subject.id)
                .length +
            demoChapters.where((chapter) => chapter.subjectId == subject.id).length;
        expect(subject.totalChapters, greaterThanOrEqualTo(actualCount), reason: subject.id);
      }
    });

    test('chaque unité possède une leçon et trois exercices corrigés', () {
      expect(annualPhysicsUnits, isNotEmpty);
      for (final unit in annualPhysicsUnits) {
        expect(unit.lessonTitle.trim(), isNotEmpty, reason: unit.lessonId);
        expect(unit.summary.trim(), isNotEmpty, reason: unit.lessonId);
        expect(unit.content.trim(), isNotEmpty, reason: unit.lessonId);
        expect(unit.keyPoints, isNotEmpty, reason: unit.lessonId);
        expect(unit.exercises, hasLength(3), reason: unit.lessonId);
        for (final exercise in unit.exercises) {
          expect(exercise.lessonId, unit.lessonId, reason: exercise.id);
          expect(exercise.correctIndex,
              inInclusiveRange(0, exercise.options.length - 1),
              reason: exercise.id);
          expect(exercise.explanation.trim(), isNotEmpty, reason: exercise.id);
        }
      }
    });
  });
}
