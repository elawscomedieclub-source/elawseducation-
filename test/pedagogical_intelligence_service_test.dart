import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/core/pedagogical_intelligence_service.dart';
import 'package:proftogo/core/progress_service.dart';

void main() {
  group('PedagogicalIntelligenceService', () {
    final now = DateTime.utc(2026, 12, 28);

    ExerciseAttemptRecord attempt(String lesson, bool correct, int daysAgo, int index) =>
        ExerciseAttemptRecord(
          exerciseId: 'exercise-$index',
          lessonId: lesson,
          isCorrect: correct,
          timestamp: now.subtract(Duration(days: daysAgo, minutes: index)),
        );

    test('ignores attempts outside the analysis window', () {
      final result = PedagogicalIntelligenceService.analyze(
        [attempt('old', false, 45, 1)],
        now: now,
      );
      expect(result, isEmpty);
    });

    test('marks a repeatedly difficult lesson for reinforcement', () {
      final result = PedagogicalIntelligenceService.analyze([
        attempt('fractions', false, 1, 1),
        attempt('fractions', false, 2, 2),
        attempt('fractions', true, 3, 3),
      ], now: now);
      expect(result.single.status, 'À renforcer');
      expect(result.single.errors, 2);
    });

    test('does not declare mastery before five attempts', () {
      final result = PedagogicalIntelligenceService.analyze([
        attempt('reading', true, 1, 1),
        attempt('reading', true, 2, 2),
        attempt('reading', true, 3, 3),
      ], now: now);
      expect(result.single.status, 'À observer');
    });

    test('marks five successful attempts as mastery to confirm', () {
      final result = PedagogicalIntelligenceService.analyze([
        attempt('addition', true, 1, 1),
        attempt('addition', true, 2, 2),
        attempt('addition', true, 3, 3),
        attempt('addition', true, 4, 4),
        attempt('addition', true, 5, 5),
      ], now: now);
      expect(result.single.status, 'Acquis à confirmer');
    });

    test('aggregate event contains only allowlisted pedagogical fields', () {
      final event = PedagogicalIntelligenceService.safeAggregateEvent(
        levelId: 'CP1',
        subjectId: 'maths',
        chapterId: 'numbers',
        skillId: 'counting',
        correct: true,
      );
      expect(event.keys.toSet(), {
        'levelId', 'subjectId', 'chapterId', 'skillId', 'correct',
      });
      expect(event.values, isNot(contains('student-name')));
    });
  });
}
