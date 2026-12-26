import 'progress_service.dart';

/// Conseils pédagogiques fondés uniquement sur des réponses récentes observées.
/// Ne déduit jamais la personnalité, l'intelligence ou un diagnostic de l'élève.
class LearnerCoachAdvice {
  final String title;
  final String message;
  final String? lessonId;
  final String strategyTitle;
  final List<String> strategySteps;

  const LearnerCoachAdvice({
    required this.title,
    required this.message,
    this.lessonId,
    this.strategyTitle = 'Ma méthode pour progresser',
    this.strategySteps = const [],
  });
}

class LearnerAdaptationService {
  /// Explains how much confidence to place in a subject result.
  /// Five attempts are a minimum display threshold, not proof of mastery.
  static String subjectResultLabel(int attempts, int percent) {
    return attempts < 5 ? '$percent % • provisoire' : '$percent %';
  }

  static String subjectResultAdvice(int attempts, int percent) {
    if (attempts < 5) {
      return 'Repère encore provisoire : réponds à au moins 5 questions dans cette matière pour obtenir un conseil plus fiable.';
    }
    if (percent < 50) {
      return 'Reprends une leçon courte et refais les questions corrigées.';
    }
    if (percent < 80) {
      return 'Consolide avec quelques exercices supplémentaires.';
    }
    return 'Tes réponses sont encourageantes sur cet échantillon. Continue et vérifie tes acquis avec une révision espacée.';
  }

  static const learningWindow = Duration(days: 30);
  static const maxRecentAttempts = 20;

  static LearnerCoachAdvice buildAdvice(
    List<ExerciseAttemptRecord> attempts, {
    Map<String, String> lessonTitles = const {},
    DateTime? now,
    Map<String, int> learningBarrierCounts = const {},
  }) {
    final barrier = _dominantBarrier(learningBarrierCounts);
    if (attempts.isEmpty) {
      final barrierAdvice = _barrierAdvice(barrier);
      if (barrierAdvice != null) return barrierAdvice;
      return const LearnerCoachAdvice(
        title: 'On commence doucement',
        message: 'Choisis une courte leçon, puis réponds à quelques questions. Tes réponses aideront ProfTogo à te proposer la prochaine étape.',
      );
    }

    // Les données peuvent arriver dans un ordre différent selon leur source.
    // Une difficulté ancienne ne doit pas déterminer le conseil d'aujourd'hui.
    final referenceTime = (now ?? DateTime.now()).toUtc();
    final cutoff = referenceTime.subtract(learningWindow);
    final recent = attempts.where((attempt) {
      final timestamp = attempt.timestamp.toUtc();
      return !timestamp.isBefore(cutoff) && !timestamp.isAfter(referenceTime);
    }).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    if (recent.isEmpty) {
      final barrierAdvice = _barrierAdvice(barrier);
      if (barrierAdvice != null) return barrierAdvice;
      return const LearnerCoachAdvice(
        title: 'Reprenons progressivement',
        message: 'Cela fait un moment que tu n’as pas fait d’exercice ici. Reprends avec une courte leçon et quelques questions faciles ; nous ajusterons la suite à tes réponses récentes.',
      );
    }

    final boundedRecent = recent.take(maxRecentAttempts).toList();

    // Une même question ratée à plusieurs jours différents révèle parfois
    // une difficulté persistante, contrairement à une erreur isolée.
    final recentByExercise = <String, List<ExerciseAttemptRecord>>{};
    for (final attempt in boundedRecent) {
      recentByExercise.putIfAbsent(attempt.exerciseId, () => []).add(attempt);
    }
    String? recurringErrorLesson;
    var recurringErrorDays = 0;
    var recurringErrorLatest = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    for (final entry in recentByExercise.entries) {
      final records = entry.value;
      if (records.length < 2 || records.first.isCorrect) continue;
      // On ne parle de difficulté persistante que si les erreurs se suivent
      // encore aujourd'hui : une réussite récente clôt la série d'erreurs.
      final consecutiveWrong = <ExerciseAttemptRecord>[];
      for (final record in records) {
        if (record.isCorrect) break;
        consecutiveWrong.add(record);
      }
      final wrongDays = consecutiveWrong.map((record) {
        final date = record.timestamp.toLocal();
        return '${date.year}-${date.month}-${date.day}';
      }).toSet();
      if (wrongDays.length < 2) continue;
      final latest = records.first.timestamp.toUtc();
      if (wrongDays.length > recurringErrorDays ||
          (wrongDays.length == recurringErrorDays && latest.isAfter(recurringErrorLatest))) {
        recurringErrorLesson = records.first.lessonId;
        recurringErrorDays = wrongDays.length;
        recurringErrorLatest = latest;
      }
    }
    if (recurringErrorLesson != null) {
      final title = lessonTitles[recurringErrorLesson];
      final lessonName = title == null || title.trim().isEmpty
          ? 'cette notion'
          : '« ${title.trim()} »';
      return LearnerCoachAdvice(
        title: 'Une difficulté qui revient',
        message: 'Tu as rencontré une erreur sur une même question à plusieurs jours différents. Pour mieux comprendre $lessonName, reprends la règle, observe un exemple corrigé, puis essaie une question différente du même type. ProfTogo t’encourage : tu peux progresser étape par étape.' + (_barrierHint(barrier) ?? ''),
        lessonId: recurringErrorLesson,
        strategyTitle: 'Changer de méthode pour débloquer cette notion',
        strategySteps: _strategySteps(barrier, persistent: true),
      );
    }

    final recentByLesson = <String, List<ExerciseAttemptRecord>>{};
    for (final attempt in boundedRecent) {
      final list = recentByLesson.putIfAbsent(attempt.lessonId, () => []);
      if (list.length < 5) list.add(attempt);
    }

    String? priorityLesson;
    var priorityWrong = 0;
    var priorityRate = 0.0;
    var priorityLatest = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    for (final entry in recentByLesson.entries) {
      final wrong = entry.value.where((attempt) => !attempt.isCorrect).length;
      final rate = wrong / entry.value.length;
      final latest = entry.value.first.timestamp.toUtc();
      final isStruggling = entry.value.length >= 2 && wrong >= 2;
      final isHigherPriority = rate > priorityRate ||
          (rate == priorityRate && wrong > priorityWrong) ||
          (rate == priorityRate && wrong == priorityWrong && latest.isAfter(priorityLatest));
      if (isStruggling && isHigherPriority) {
        priorityLesson = entry.key;
        priorityWrong = wrong;
        priorityRate = rate;
        priorityLatest = latest;
      }
    }
    if (priorityLesson != null) {
      final title = lessonTitles[priorityLesson];
      final lessonName = title == null || title.trim().isEmpty
          ? 'cette leçon'
          : '« ${title.trim()} »';
      return LearnerCoachAdvice(
        title: 'Une notion à retravailler',
        message: 'Tes dernières réponses montrent que $lessonName mérite un nouvel entraînement. Relis l’explication, fais un exemple guidé, puis essaie trois questions. Une erreur est une étape normale pour apprendre.' + (_barrierHint(barrier) ?? ''),
        lessonId: priorityLesson,
        strategyTitle: 'Un entraînement guidé en trois étapes',
        strategySteps: _strategySteps(barrier),
      );
    }

    var streak = 0;
    for (final attempt in boundedRecent) {
      if (!attempt.isCorrect) break;
      streak++;
    }
    if (streak >= 4) {
      return LearnerCoachAdvice(
        title: 'Tu prends confiance',
        message: 'Tu viens de réussir plusieurs exercices de suite. Essaie maintenant une question un peu plus difficile, tout en gardant le temps de réfléchir.' + (_barrierHint(barrier) ?? ''),
      );
    }

    final correct = boundedRecent.where((attempt) => attempt.isCorrect).length;
    final accuracy = correct / boundedRecent.length;
    if (boundedRecent.length >= 5 && accuracy >= 0.8) {
      return LearnerCoachAdvice(
        title: 'Tes acquis se consolident',
        message: 'Tes réponses récentes sont solides. Pour retenir durablement, reviens sur cette notion demain et explique la méthode avec tes propres mots.' + (_barrierHint(barrier) ?? ''),
      );
    }

    final barrierAdvice = _barrierAdvice(barrier);
    if (barrierAdvice != null) return barrierAdvice;
    return const LearnerCoachAdvice(
      title: 'Avançons à ton rythme',
      message: 'Prends le temps de lire chaque consigne. Si une réponse est incorrecte, relis l’explication et essaie un exercice similaire avant de passer à la suite.',
    );
  }

  static List<String> _strategySteps(String? category, {bool persistent = false}) {
    if (category == 'lecture') {
      return const [
        'Écoute la consigne avec le professeur vocal, puis relis-la lentement.',
        'Repère les mots importants et reformule ce qu’on te demande.',
        'Réponds à une question courte, puis explique ton choix.',
      ];
    }
    if (category == 'comprehension') {
      return const [
        'Lis le résumé de la leçon et repère la règle utile.',
        'Observe un exemple corrigé en suivant chaque étape.',
        'Explique la règle avec tes mots, puis fais un exercice différent.',
      ];
    }
    if (category == 'methode' || persistent) {
      return const [
        'Reprends la règle essentielle et identifie les données de la question.',
        'Observe un exemple résolu et explique pourquoi chaque étape est nécessaire.',
        'Essaie un exercice progressif sans regarder la correction.',
      ];
    }
    return const [
      'Relis la notion essentielle de la leçon.',
      'Étudie un exemple guidé et compare-le à la question.',
      'Réponds à un nouvel exercice, puis vérifie ton raisonnement.',
    ];
  }

  static String? _dominantBarrier(Map<String, int> counts) {
    const allowed = {'lecture', 'comprehension', 'methode'};
    final entries = counts.entries.where((entry) => allowed.contains(entry.key) && entry.value > 0).toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });
    return entries.isEmpty ? null : entries.first.key;
  }

  static String? _barrierHint(String? category) => switch (category) {
        'lecture' => ' Tu as aussi signalé que la lecture peut demander un appui : écoute la consigne si la lecture vocale est disponible, puis avance phrase par phrase.',
        'comprehension' => ' Tu as signalé un besoin d’aide pour comprendre : reformule la consigne avec tes mots et repère ce qu’on te demande avant de répondre.',
        'methode' => ' Tu as signalé un besoin d’aide pour la méthode : suis les étapes une par une, regarde un exemple guidé, puis refais-le sans regarder.',
        _ => null,
      };

  static LearnerCoachAdvice? _barrierAdvice(String? category) {
    switch (category) {
      case 'lecture':
        return const LearnerCoachAdvice(title: 'Un appui pour lire', message: 'Tu as indiqué que la lecture peut parfois demander plus d’effort. Si la lecture vocale est disponible, écoute une phrase, puis relis-la et repère les mots importants. Ensuite, essaie une seule question.', strategyTitle: 'Lire, écouter, comprendre', strategySteps: _strategySteps('lecture'));
      case 'comprehension':
        return const LearnerCoachAdvice(title: 'Comprendre avant de répondre', message: 'Tu as indiqué que comprendre certaines consignes peut être difficile. Lis la consigne lentement, reformule-la avec tes mots et repère ce qu’on te demande. Puis fais un exemple guidé.', strategyTitle: 'Construire le sens pas à pas', strategySteps: _strategySteps('comprehension'));
      case 'methode':
        return const LearnerCoachAdvice(title: 'Une méthode pas à pas', message: 'Tu as indiqué que la méthode peut parfois te bloquer. Regarde un exemple résolu, repère chaque étape, puis refais un exercice similaire sans regarder la solution.', strategyTitle: 'Observer puis refaire seul', strategySteps: _strategySteps('methode'));
      default:
        return null;
    }
  }
}
