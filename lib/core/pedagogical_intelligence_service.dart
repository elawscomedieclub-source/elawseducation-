import 'progress_service.dart';

/// Intelligence pédagogique locale : aucune identité ni donnée vocale n'est
/// transmise. Les conseils sont calculés à partir des tentatives du compte actif.
class PedagogicalInsight {
  final String lessonId;
  final int attempts;
  final int errors;
  final int successPercent;
  final String status;
  final String recommendation;

  const PedagogicalInsight({
    required this.lessonId,
    required this.attempts,
    required this.errors,
    required this.successPercent,
    required this.status,
    required this.recommendation,
  });
}

class PedagogicalIntelligenceService {
  static List<PedagogicalInsight> analyze(
    List<ExerciseAttemptRecord> attempts, {
    DateTime? now,
    int windowDays = 30,
  }) {
    final reference = (now ?? DateTime.now()).toUtc();
    final cutoff = reference.subtract(Duration(days: windowDays));
    final recent = attempts.where((a) {
      final at = a.timestamp.toUtc();
      return a.lessonId.trim().isNotEmpty &&
          !at.isBefore(cutoff) && !at.isAfter(reference);
    }).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    final grouped = <String, List<ExerciseAttemptRecord>>{};
    for (final attempt in recent) {
      grouped.putIfAbsent(attempt.lessonId, () => []).add(attempt);
    }

    final insights = <PedagogicalInsight>[];
    for (final entry in grouped.entries) {
      final sample = entry.value.take(20).toList();
      final errors = sample.where((a) => !a.isCorrect).length;
      final percent = ((sample.length - errors) / sample.length * 100).round();
      if (sample.length < 3) {
        insights.add(PedagogicalInsight(
          lessonId: entry.key, attempts: sample.length, errors: errors,
          successPercent: percent, status: 'À observer',
          recommendation: 'Fais encore quelques exercices pour obtenir un conseil fiable.',
        ));
      } else if (sample.length >= 5 && percent >= 80) {
        insights.add(PedagogicalInsight(
          lessonId: entry.key, attempts: sample.length, errors: errors,
          successPercent: percent, status: 'Acquis à confirmer',
          recommendation: 'Passe à une notion suivante et programme une révision espacée.',
        ));
      } else if (errors >= 2 && errors / sample.length >= .4) {
        insights.add(PedagogicalInsight(
          lessonId: entry.key, attempts: sample.length, errors: errors,
          successPercent: percent, status: 'À renforcer',
          recommendation: 'Reprends la leçon, étudie un exemple corrigé puis refais des exercices variés.',
        ));
      } else {
        insights.add(PedagogicalInsight(
          lessonId: entry.key, attempts: sample.length, errors: errors,
          successPercent: percent, status: 'En progression',
          recommendation: 'Continue avec quelques exercices supplémentaires et révise dans quelques jours.',
        ));
      }
    }
    insights.sort((a, b) {
      final rank = {'À renforcer': 0, 'À observer': 1, 'En progression': 2, 'Acquis à confirmer': 3};
      final order = (rank[a.status] ?? 4).compareTo(rank[b.status] ?? 4);
      return order != 0 ? order : a.successPercent.compareTo(b.successPercent);
    });
    return insights;
  }

  /// Ne produit qu'un événement pédagogique minimal. Jamais de nom, UID,
  /// photo, réponse libre, audio ou transcription.
  static Map<String, Object> safeAggregateEvent({
    required String levelId,
    required String subjectId,
    required String chapterId,
    required String skillId,
    required bool correct,
  }) => {
    'levelId': levelId,
    'subjectId': subjectId,
    'chapterId': chapterId,
    'skillId': skillId,
    'correct': correct,
  };
}
