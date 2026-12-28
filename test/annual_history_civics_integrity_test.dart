import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/data/sample/annual_core_history_civics.dart';

void main() {
  group('Banque annuelle histoire-géographie et ECM — intégrité pédagogique', () {
    test('chaque unité possède une leçon et trois exercices corrigés', () {
      expect(annualHistoryCivicsUnits, isNotEmpty);
      for (final unit in annualHistoryCivicsUnits) {
        expect(unit.title.trim(), isNotEmpty, reason: unit.lessonId);
        expect(unit.lessonTitle.trim(), isNotEmpty, reason: unit.lessonId);
        expect(unit.summary.trim(), isNotEmpty, reason: unit.lessonId);
        expect(unit.content.trim(), isNotEmpty, reason: unit.lessonId);
        expect(unit.keyPoints, isNotEmpty, reason: unit.lessonId);
        expect(unit.exercises, hasLength(3), reason: unit.lessonId);
        for (final exercise in unit.exercises) {
          expect(exercise.lessonId, unit.lessonId, reason: exercise.id);
          expect(exercise.question.trim(), isNotEmpty, reason: exercise.id);
          expect(exercise.options.length, greaterThanOrEqualTo(3),
              reason: exercise.id);
          expect(exercise.correctIndex,
              inInclusiveRange(0, exercise.options.length - 1),
              reason: exercise.id);
          expect(exercise.explanation.trim(), isNotEmpty, reason: exercise.id);
        }
      }
    });

    test('les identifiants des unités, leçons et exercices sont uniques', () {
      final lessonIds = annualHistoryCivicsUnits.map((unit) => unit.lessonId);
      final exerciseIds = annualHistoryCivicsUnits
          .expand((unit) => unit.exercises)
          .map((exercise) => exercise.id);
      expect(lessonIds.toSet(), hasLength(lessonIds.length));
      expect(exerciseIds.toSet(), hasLength(exerciseIds.length));
    });

    test('les domaines pédagogiques sont explicitement identifiés', () {
      for (final unit in annualHistoryCivicsUnits) {
        expect(unit.domain, anyOf('hg', 'ecm'), reason: unit.lessonId);
        expect(unit.code.trim(), isNotEmpty, reason: unit.lessonId);
        expect(unit.unitOrder, greaterThan(0), reason: unit.lessonId);
      }
    });
  });
}
