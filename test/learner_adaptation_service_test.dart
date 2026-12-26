import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/core/learner_adaptation_service.dart';
import 'package:proftogo/core/progress_service.dart';

ExerciseAttemptRecord attempt(String lesson, bool correct, int minutesAgo) =>
    ExerciseAttemptRecord(
      exerciseId: 'ex_${lesson}_${minutesAgo}_${correct}',
      lessonId: lesson,
      isCorrect: correct,
      timestamp: DateTime.now().toUtc().subtract(Duration(minutes: minutesAgo)),
    );

void main() {
  group('LearnerAdaptationService', () {
    test('keeps subject results provisional until five attempts', () {
      expect(LearnerAdaptationService.subjectResultLabel(1, 100), '100 % • provisoire');
      expect(LearnerAdaptationService.subjectResultLabel(4, 25), '25 % • provisoire');
      expect(LearnerAdaptationService.subjectResultLabel(5, 60), '60 %');
      expect(LearnerAdaptationService.subjectResultAdvice(4, 0), contains('provisoire'));
    });

    test('gives subject advice according to the observed result after five attempts', () {
      expect(LearnerAdaptationService.subjectResultAdvice(5, 49), contains('Reprends une leçon'));
      expect(LearnerAdaptationService.subjectResultAdvice(8, 50), contains('Consolide'));
      expect(LearnerAdaptationService.subjectResultAdvice(10, 80), contains('encourageantes'));
    });

    test('welcomes a learner without history without judging them', () {
      final advice = LearnerAdaptationService.buildAdvice([]);
      expect(advice.title, 'On commence doucement');
      expect(advice.lessonId, isNull);
    });

    test('suggests revisiting a lesson after repeated recent errors', () {
      final advice = LearnerAdaptationService.buildAdvice(
        [attempt('fractions', false, 1), attempt('fractions', false, 2), attempt('fractions', true, 3)],
        lessonTitles: {'fractions': 'Les fractions'},
      );
      expect(advice.lessonId, 'fractions');
      expect(advice.message, contains('Les fractions'));
      expect(advice.message, contains('Une erreur est une étape normale'));
    });

    test('prioritizes the lesson with the highest recent error rate', () {
      final advice = LearnerAdaptationService.buildAdvice([
        attempt('broad_topic', false, 1),
        attempt('broad_topic', false, 2),
        attempt('broad_topic', true, 3),
        attempt('broad_topic', true, 4),
        attempt('broad_topic', true, 5),
        attempt('focused_topic', false, 6),
        attempt('focused_topic', false, 7),
      ]);
      expect(advice.lessonId, 'focused_topic');
    });

    test('encourages a learner after a recent success streak', () {
      final advice = LearnerAdaptationService.buildAdvice([
        attempt('geometry', true, 1),
        attempt('geometry', true, 2),
        attempt('geometry', true, 3),
        attempt('geometry', true, 4),
      ]);
      expect(advice.title, 'Tu prends confiance');
    });

    test('recognizes consolidated recent mastery', () {
      final advice = LearnerAdaptationService.buildAdvice([
        attempt('reading', true, 1),
        attempt('reading', false, 2),
        attempt('reading', true, 3),
        attempt('reading', true, 4),
        attempt('reading', true, 5),
        attempt('reading', true, 6),
      ]);
      expect(advice.title, 'Tes acquis se consolident');
    });

    test('uses only recent attempts when recommending a lesson', () {
      final recentSuccesses = List<ExerciseAttemptRecord>.generate(
        20,
        (index) => attempt('new_topic', true, index + 1),
      );
      final advice = LearnerAdaptationService.buildAdvice([
        ...recentSuccesses,
        attempt('old_topic', false, 21),
        attempt('old_topic', false, 22),
      ]);
      expect(advice.lessonId, isNull);
      expect(advice.title, 'Tu prends confiance');
    });

    test('sorts attempts by timestamp before identifying a recent success streak', () {
      final advice = LearnerAdaptationService.buildAdvice([
        attempt('fractions', false, 30),
        attempt('fractions', true, 4),
        attempt('fractions', true, 3),
        attempt('fractions', true, 2),
        attempt('fractions', true, 1),
      ]);
      expect(advice.title, 'Tu prends confiance');
    });
    test('ignores repeated mistakes older than the 30-day learning window', () {
      final now = DateTime.now().toUtc();
      final old = now.subtract(const Duration(days: 45));
      final advice = LearnerAdaptationService.buildAdvice([
        ExerciseAttemptRecord(
          exerciseId: 'old_1',
          lessonId: 'old_topic',
          isCorrect: false,
          timestamp: old,
        ),
        ExerciseAttemptRecord(
          exerciseId: 'old_2',
          lessonId: 'old_topic',
          isCorrect: false,
          timestamp: old.subtract(const Duration(minutes: 1)),
        ),
        attempt('current_topic', true, 1),
        attempt('current_topic', true, 2),
        attempt('current_topic', true, 3),
      ], now: now);
      expect(advice.lessonId, isNull);
      expect(advice.title, isNot('Une notion à retravailler'));
    });

    test('offers a gentle restart when all recorded practice is stale', () {
      final now = DateTime.now().toUtc();
      final old = now.subtract(const Duration(days: 40));
      final advice = LearnerAdaptationService.buildAdvice([
        ExerciseAttemptRecord(
          exerciseId: 'old_1',
          lessonId: 'old_topic',
          isCorrect: false,
          timestamp: old,
        ),
        ExerciseAttemptRecord(
          exerciseId: 'old_2',
          lessonId: 'old_topic',
          isCorrect: false,
          timestamp: old.subtract(const Duration(minutes: 1)),
        ),
      ], now: now);
      expect(advice.title, 'Reprenons progressivement');
      expect(advice.lessonId, isNull);
    });

    test('sorts attempts by timestamp before detecting a success streak', () {
      final now = DateTime.now().toUtc();
      final advice = LearnerAdaptationService.buildAdvice([
        attempt('topic', false, 5),
        attempt('topic', true, 1),
        attempt('topic', true, 2),
        attempt('topic', true, 3),
        attempt('topic', true, 4),
      ], now: now);
      expect(advice.title, 'Tu prends confiance');
    });

    test('adapts advice to a learner-reported reading barrier', () {
      final advice = LearnerAdaptationService.buildAdvice(
        [],
        learningBarrierCounts: {'lecture': 2},
      );
      expect(advice.title, 'Un appui pour lire');
      expect(advice.message, contains('lecture vocale'));
    });

    test('adapts advice to a learner-reported comprehension barrier', () {
      final advice = LearnerAdaptationService.buildAdvice(
        [attempt('topic', false, 1)],
        learningBarrierCounts: {'comprehension': 1},
      );
      expect(advice.title, 'Comprendre avant de répondre');
      expect(advice.message, contains('reformule-la'));
    });

    test('adapts advice to a learner-reported method barrier', () {
      final advice = LearnerAdaptationService.buildAdvice(
        [attempt('topic', true, 1)],
        learningBarrierCounts: {'methode': 3},
      );
      expect(advice.message, contains('exemple résolu'));
      expect(advice.title, 'Une méthode pas à pas');
    });

    test('chooses the most frequently reported valid barrier', () {
      final advice = LearnerAdaptationService.buildAdvice(
        [],
        learningBarrierCounts: {'lecture': 2, 'methode': 4, 'unknown': 99},
      );
      expect(advice.title, 'Une méthode pas à pas');
    });

    test('does not label a lesson difficult after only one wrong answer', () {
      final advice = LearnerAdaptationService.buildAdvice([
        attempt('fractions', false, 1),
        attempt('geometry', true, 2),
        attempt('geometry', true, 3),
      ]);
      expect(advice.lessonId, isNull);
      expect(advice.title, isNot('Une notion à retravailler'));
    });

    test('repeated errors remain priority and receive barrier-aware guidance', () {
      final advice = LearnerAdaptationService.buildAdvice(
        [attempt('fractions', false, 1), attempt('fractions', false, 2)],
        lessonTitles: {'fractions': 'Les fractions'},
        learningBarrierCounts: {'comprehension': 1},
      );
      expect(advice.lessonId, 'fractions');
      expect(advice.message, contains('reformule la consigne'));
    });


    test('detects a persistent error only while the latest consecutive attempts remain wrong on separate days', () {
      final now = DateTime.utc(2026, 12, 26, 12);
      ExerciseAttemptRecord record(bool correct, int daysAgo) =>
          ExerciseAttemptRecord(
            exerciseId: 'same_question',
            lessonId: 'fractions',
            isCorrect: correct,
            timestamp: now.subtract(Duration(days: daysAgo)),
          );

      final advice = LearnerAdaptationService.buildAdvice(
        [record(false, 0), record(false, 2)],
        now: now,
        lessonTitles: {'fractions': 'Les fractions'},
      );
      expect(advice.title, 'Une difficulté qui revient');
      expect(advice.lessonId, 'fractions');
      expect(advice.strategySteps, hasLength(3));
      expect(advice.strategyTitle, contains('Changer de méthode'));
      expect(advice.strategySteps.last, contains('exercice progressif'));
    });

    test('does not call an old repeated error persistent after a recent success', () {
      final now = DateTime.utc(2026, 12, 26, 12);
      ExerciseAttemptRecord record(bool correct, int daysAgo) =>
          ExerciseAttemptRecord(
            exerciseId: 'same_question',
            lessonId: 'fractions',
            isCorrect: correct,
            timestamp: now.subtract(Duration(days: daysAgo)),
          );

      final advice = LearnerAdaptationService.buildAdvice(
        [record(true, 0), record(false, 2), record(false, 4)],
        now: now,
      );
      expect(advice.title, isNot('Une difficulté qui revient'));
    });

    test('does not call repeated same-day errors a multi-day difficulty', () {
      final now = DateTime.utc(2026, 12, 26, 12);
      ExerciseAttemptRecord record(int minutesAgo) =>
          ExerciseAttemptRecord(
            exerciseId: 'same_question',
            lessonId: 'fractions',
            isCorrect: false,
            timestamp: now.subtract(Duration(minutes: minutesAgo)),
          );

      final advice = LearnerAdaptationService.buildAdvice(
        [record(5), record(20)],
        now: now,
      );
      expect(advice.title, isNot('Une difficulté qui revient'));
    });

    test('does not join separated errors across an intervening success', () {
      final now = DateTime.utc(2026, 12, 26, 12);
      ExerciseAttemptRecord record(bool correct, int daysAgo) =>
          ExerciseAttemptRecord(
            exerciseId: 'same_question',
            lessonId: 'fractions',
            isCorrect: correct,
            timestamp: now.subtract(Duration(days: daysAgo)),
          );

      final advice = LearnerAdaptationService.buildAdvice(
        [record(false, 0), record(true, 1), record(false, 3)],
        now: now,
      );
      expect(advice.title, isNot('Une difficulté qui revient'));
    });

  });
}
