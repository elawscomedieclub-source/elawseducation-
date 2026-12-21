import 'progress_service.dart';

/// Rappels espacés : les erreurs reviennent rapidement, les réussites à
/// intervalles croissants pour consolider la mémoire à long terme.
class AdaptiveLearningService {
  static const List<int> _successIntervalsInDays = [1, 3, 7, 14, 30];

  /// Nombre de jours consécutifs avec au moins une tentative, en tolérant
  /// une journée de pause si l'élève n'a pas encore étudié aujourd'hui.
  static int currentStudyStreak(List<ExerciseAttemptRecord> attempts, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final studiedDays = attempts.map((attempt) {
      final local = attempt.timestamp.toLocal();
      return DateTime(local.year, local.month, local.day);
    }).toSet();
    var cursor = DateTime(reference.year, reference.month, reference.day);
    if (!studiedDays.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (studiedDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Répartit les prochaines révisions réussies dans les échéances
  /// pédagogiques 1, 3, 7 et 30 jours.
  static Map<int, int> upcomingReviewCounts({
    required ProgressSnapshot progress,
    required List<ExerciseAttemptRecord> attempts,
    DateTime? now,
  }) {
    final reference = (now ?? DateTime.now()).toUtc();
    final byExercise = <String, List<ExerciseAttemptRecord>>{};
    for (final attempt in attempts) {
      byExercise.putIfAbsent(attempt.exerciseId, () => <ExerciseAttemptRecord>[]).add(attempt);
    }
    for (final history in byExercise.values) {
      history.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    }
    final counts = <int, int>{1: 0, 3: 0, 7: 0, 30: 0};
    for (final id in progress.correctExerciseIds) {
      final history = byExercise[id];
      if (history == null || history.isEmpty || !history.last.isCorrect) continue;
      var consecutiveSuccesses = 0;
      for (var index = history.length - 1; index >= 0; index--) {
        if (!history[index].isCorrect) break;
        consecutiveSuccesses++;
      }
      final intervalIndex = (consecutiveSuccesses - 1)
          .clamp(0, _successIntervalsInDays.length - 1).toInt();
      final nextReview = history.last.timestamp.add(
        Duration(days: _successIntervalsInDays[intervalIndex]),
      );
      final remaining = nextReview.difference(reference);
      if (remaining <= Duration.zero) continue;
      final daysUntil = (remaining.inHours + 23) ~/ 24;
      final bucket = _successIntervalsInDays.firstWhere(
        (days) => days >= daysUntil,
        orElse: () => 30,
      );
      counts[bucket] = (counts[bucket] ?? 0) + 1;
    }
    return counts;
  }

  static Set<String> dueReviewExerciseIds({
    required ProgressSnapshot progress,
    required List<ExerciseAttemptRecord> attempts,
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now().toUtc();
    final byExercise = <String, List<ExerciseAttemptRecord>>{};
    for (final attempt in attempts) {
      byExercise.putIfAbsent(attempt.exerciseId, () => <ExerciseAttemptRecord>[]).add(attempt);
    }
    for (final history in byExercise.values) {
      history.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    }
    final due = <String>{};
    for (final id in progress.correctExerciseIds) {
      final history = byExercise[id];
      if (history == null || history.isEmpty) {
        due.add(id);
        continue;
      }
      final latest = history.last;
      if (!latest.isCorrect) {
        due.add(id);
        continue;
      }
      var consecutiveSuccesses = 0;
      for (var index = history.length - 1; index >= 0; index--) {
        if (!history[index].isCorrect) break;
        consecutiveSuccesses++;
      }
      final intervalIndex = (consecutiveSuccesses - 1).clamp(0, _successIntervalsInDays.length - 1).toInt();
      final nextReview = latest.timestamp.add(Duration(days: _successIntervalsInDays[intervalIndex]));
      if (!nextReview.isAfter(reference)) due.add(id);
    }
    due.addAll(
      byExercise.entries
          .where((entry) => entry.value.isNotEmpty && !progress.correctExerciseIds.contains(entry.key) && !entry.value.last.isCorrect)
          .map((entry) => entry.key),
    );
    return due;
  }
}
