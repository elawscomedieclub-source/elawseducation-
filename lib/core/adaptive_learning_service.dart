import 'progress_service.dart';

/// Rappels espacés : les erreurs reviennent rapidement, les réussites à
/// intervalles croissants pour consolider la mémoire à long terme.
class AdaptiveLearningService {
  static const List<int> _successIntervalsInDays = [1, 3, 7, 14, 30];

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
