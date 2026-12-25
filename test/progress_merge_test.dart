import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/core/progress_service.dart';
import 'package:proftogo/core/adaptive_learning_service.dart';
import 'package:proftogo/core/reading_practice_service.dart';
import 'package:proftogo/core/school_level_provider.dart';

void main() {
  group('Fusion de la progression ProfTogo', () {
    test('fusionne les exercices uniques de deux appareils sans perdre les acquis', () {
      final local = ProgressSnapshot(
        answeredExerciseIds: {'ex1', 'ex2'},
        correctExerciseIds: {'ex1'},
        xp: 10,
      );
      final cloud = ProgressSnapshot(
        answeredExerciseIds: {'ex2', 'ex3'},
        correctExerciseIds: {'ex2', 'ex3'},
        xp: 20,
      );

      final merged = ProgressService.mergeSnapshots(local, cloud);

      expect(merged.answeredExerciseIds, {'ex1', 'ex2', 'ex3'});
      expect(merged.correctExerciseIds, {'ex1', 'ex2', 'ex3'});
      expect(merged.xp, 30);
    });

    test('calcule les XP à partir des exercices uniques validés', () {
      final local = ProgressSnapshot(
        answeredExerciseIds: {'ex1'},
        correctExerciseIds: {'ex1'},
        xp: 999,
      );
      const cloud = ProgressSnapshot(
        answeredExerciseIds: {},
        correctExerciseIds: {},
        xp: 0,
      );

      final merged = ProgressService.mergeSnapshots(local, cloud);

      expect(merged.xp, 10);
    });

    test('tout exercice validé figure aussi dans les exercices répondus', () {
      final local = ProgressSnapshot(
        answeredExerciseIds: {},
        correctExerciseIds: {'ex1', 'ex2'},
        xp: 20,
      );
      const cloud = ProgressSnapshot(
        answeredExerciseIds: {},
        correctExerciseIds: {},
        xp: 0,
      );

      final merged = ProgressService.mergeSnapshots(local, cloud);

      expect(merged.answeredExerciseIds, containsAll({'ex1', 'ex2'}));
    });

    test('les caches locaux sont différents pour chaque UID et pour le mode invité', () {
      final first = ProgressService.localStorageKey('progress', 'studentA');
      final second = ProgressService.localStorageKey('progress', 'studentB');
      final guest = ProgressService.localStorageKey('progress', null);

      expect(first, isNot(second));
      expect(first, isNot(guest));
      expect(second, isNot(guest));
    });

    test('les préférences de classe sont isolées entre les comptes et les invités', () {
      final first = studentPreferenceKeyForUid('school_level', 'studentA');
      final second = studentPreferenceKeyForUid('school_level', 'studentB');
      final guest = studentPreferenceKeyForUid('school_level', null);

      expect(first, 'school_level_user_studentA');
      expect(second, 'school_level_user_studentB');
      expect(guest, 'school_level_guest');
      expect(first, isNot(second));
      expect(first, isNot(guest));
    });

    test('les données du coach de lecture sont isolées par UID et pour les invités', () {
      final first = readingPracticeStorageKeyForUid('reading_stats', 'studentA');
      final second = readingPracticeStorageKeyForUid('reading_stats', 'studentB');
      final guest = readingPracticeStorageKeyForUid('reading_stats', null);

      expect(first, 'reading_stats_user_studentA');
      expect(second, 'reading_stats_user_studentB');
      expect(guest, 'reading_stats_guest');
      expect(first, isNot(second));
      expect(first, isNot(guest));
      expect(second, isNot(guest));
    });

    test('conserve les 200 tentatives les plus récentes et ignore les entrées invalides', () {
      final base = DateTime.utc(2026, 1, 1);
      final raw = List<String>.generate(205, (index) {
        return jsonEncode({
          'exerciseId': 'exercise-$index',
          'lessonId': 'lesson-$index',
          'isCorrect': index.isEven,
          'timestamp': base.add(Duration(minutes: index)).toIso8601String(),
        });
      }).reversed.toList()
        ..add('entrée-invalide');

      final normalized = ProgressService.normalizeAttemptHistoryForStorage(raw);
      final records = normalized.map((item) => ExerciseAttemptRecord.fromJson(
        jsonDecode(item) as Map<String, dynamic>,
      )).toList();

      expect(records, hasLength(200));
      expect(records.first.exerciseId, 'exercise-5');
      expect(records.last.exerciseId, 'exercise-204');
      expect(records.first.timestamp.isBefore(records.last.timestamp), isTrue);
    });

    test('une première réussite revient en révision après un jour', () {
      final now = DateTime.utc(2026, 12, 23, 12);
      final progress = ProgressSnapshot(
        answeredExerciseIds: {'ex1'},
        correctExerciseIds: {'ex1'},
        xp: 10,
      );
      final attempts = [
        ExerciseAttemptRecord(
          exerciseId: 'ex1',
          lessonId: 'lesson1',
          isCorrect: true,
          timestamp: now.subtract(const Duration(days: 1)),
        ),
      ];

      expect(
        AdaptiveLearningService.dueReviewExerciseIds(
          progress: progress,
          attempts: attempts,
          now: now,
        ),
        {'ex1'},
      );
    });

    test('deux réussites consécutives espacent la révision à trois jours', () {
      final now = DateTime.utc(2026, 12, 23, 12);
      final progress = ProgressSnapshot(
        answeredExerciseIds: {'ex1'},
        correctExerciseIds: {'ex1'},
        xp: 10,
      );
      final attempts = [
        ExerciseAttemptRecord(
          exerciseId: 'ex1',
          lessonId: 'lesson1',
          isCorrect: true,
          timestamp: now.subtract(const Duration(days: 4)),
        ),
        ExerciseAttemptRecord(
          exerciseId: 'ex1',
          lessonId: 'lesson1',
          isCorrect: true,
          timestamp: now.subtract(const Duration(days: 2)),
        ),
      ];

      expect(
        AdaptiveLearningService.dueReviewExerciseIds(
          progress: progress,
          attempts: attempts,
          now: now,
        ),
        isEmpty,
      );
    });

    test('repère les leçons avec le plus d’erreurs', () {
      final attempts = [
        ExerciseAttemptRecord(
          exerciseId: 'a1',
          lessonId: 'math-fractions',
          isCorrect: false,
          timestamp: DateTime.utc(2026, 12, 20),
        ),
        ExerciseAttemptRecord(
          exerciseId: 'a2',
          lessonId: 'math-fractions',
          isCorrect: true,
          timestamp: DateTime.utc(2026, 12, 21),
        ),
        ExerciseAttemptRecord(
          exerciseId: 'b1',
          lessonId: 'reading',
          isCorrect: false,
          timestamp: DateTime.utc(2026, 12, 22),
        ),
        ExerciseAttemptRecord(
          exerciseId: 'b2',
          lessonId: 'reading',
          isCorrect: false,
          timestamp: DateTime.utc(2026, 12, 23),
        ),
      ];

      expect(
        AdaptiveLearningService.lessonErrorCounts(attempts),
        {'math-fractions': 1, 'reading': 2},
      );
      expect(
        AdaptiveLearningService.lessonSuccessRates(attempts),
        {'math-fractions': 0.5, 'reading': 0.0},
      );
    });

    test('ignore les tentatives sans identifiant de leçon dans les statistiques', () {
      final attempts = [
        ExerciseAttemptRecord(
          exerciseId: 'orphan',
          lessonId: ' ',
          isCorrect: false,
          timestamp: DateTime.utc(2026, 12, 23),
        ),
      ];

      expect(AdaptiveLearningService.lessonErrorCounts(attempts), isEmpty);
      expect(AdaptiveLearningService.lessonSuccessRates(attempts), isEmpty);
    });

    test('une tentative incorrecte revient immédiatement dans les révisions', () {
      final now = DateTime.utc(2026, 12, 23, 12);
      const progress = ProgressSnapshot(
        answeredExerciseIds: {},
        correctExerciseIds: {},
        xp: 0,
      );
      final attempts = [
        ExerciseAttemptRecord(
          exerciseId: 'ex-wrong',
          lessonId: 'lesson1',
          isCorrect: false,
          timestamp: now.subtract(const Duration(minutes: 5)),
        ),
      ];

      expect(
        AdaptiveLearningService.dueReviewExerciseIds(
          progress: progress,
          attempts: attempts,
          now: now,
        ),
        {'ex-wrong'},
      );
    });

    test('la série d’étude s’arrête après un jour sans activité consécutif', () {
      final now = DateTime(2026, 12, 23, 12);
      final attempts = [
        ExerciseAttemptRecord(
          exerciseId: 'ex-today',
          lessonId: 'lesson1',
          isCorrect: true,
          timestamp: now,
        ),
        ExerciseAttemptRecord(
          exerciseId: 'ex-yesterday',
          lessonId: 'lesson1',
          isCorrect: true,
          timestamp: now.subtract(const Duration(days: 1)),
        ),
        ExerciseAttemptRecord(
          exerciseId: 'ex-before',
          lessonId: 'lesson1',
          isCorrect: true,
          timestamp: now.subtract(const Duration(days: 3)),
        ),
      ];

      expect(AdaptiveLearningService.currentStudyStreak(attempts, now: now), 2);
    });

    test('les préférences de niveau, parcours et série restent séparées par compte', () {
      const categories = ['student_school_level', 'student_school_track', 'student_school_series'];
      for (final category in categories) {
        final first = studentPreferenceKeyForUid(category, 'studentA');
        final second = studentPreferenceKeyForUid(category, 'studentB');
        final guest = studentPreferenceKeyForUid(category, null);

        expect(first, isNot(second), reason: 'Deux comptes partagent $category');
        expect(first, isNot(guest), reason: 'Le compte et l’invité partagent $category');
        expect(second, isNot(guest), reason: 'Le second compte et l’invité partagent $category');
      }
    });

    test('une tentative mal formée ne fait pas planter le chargement de l’historique', () {
      final record = ExerciseAttemptRecord.fromJson({
        'exerciseId': 42,
        'lessonId': null,
        'isCorrect': 'oui',
        'timestamp': 1760000000,
      });

      expect(record.exerciseId, isEmpty);
      expect(record.lessonId, isEmpty);
      expect(record.isCorrect, isFalse);
      expect(record.timestamp, DateTime.fromMillisecondsSinceEpoch(0, isUtc: true));
    });
  });
}
