import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../core/school_level_provider.dart';
import '../../core/progress_service.dart';
import '../../core/adaptive_learning_service.dart';
import '../../data/models/models.dart';
import '../../data/sample/sample_data.dart';
import '../../data/sample/annual_core_catalog.dart';

class ExerciseScreen extends ConsumerStatefulWidget {
  final Lesson lesson;
  /// When set, opens only this exercise from the review list.
  final String? reviewExerciseId;
  /// When set, opens a focused remediation session with only these questions.
  final List<String>? focusExerciseIds;
  /// Marks the one follow-up practice session, preventing an endless loop.
  final bool isRemediation;
  const ExerciseScreen({
    super.key,
    required this.lesson,
    this.reviewExerciseId,
    this.focusExerciseIds,
    this.isRemediation = false,
  });

  @override
  ConsumerState<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends ConsumerState<ExerciseScreen> {
  final FlutterTts _tts = FlutterTts();
  bool _speaking = false;
  final Map<String, int> _selectedAnswers = {};
  final Set<String> _answeredIds = {};
  final Set<String> _correctIds = {};
  // Résultats de cette séance uniquement, distincts des acquis historiques.
  final Set<String> _sessionAnsweredIds = {};
  final Set<String> _sessionCorrectIds = {};
  final Set<String> _checkingIds = {};
  final Map<String, String> _feedback = {};
  final Set<String> _guidedExplanationVisibleIds = {};
  final Set<String> _hintVisibleIds = {};
  final Set<String> _barrierReportedIds = {};
  final Map<String, String> _selectedBarriers = {};
  final Map<String, int> _wrongAttemptCounts = {};
  int _remediationBaselineAnswered = 0;
  int _remediationBaselineCorrect = 0;
  bool _loading = true;
  bool _progressUnavailable = false;
  int _currentIndex = 0;
  List<String> _adaptiveExerciseOrder = const [];
  late final StreamSubscription<User?> _authSubscription;
  int _progressLoadVersion = 0;

  @override
  void initState() {
    super.initState();
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _speaking = false);
    });
    _loadProgress();
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((_) {
      if (!mounted) return;
      // Stop any narration from the previous learner before switching context.
      unawaited(_tts.stop());
      setState(() {
        _speaking = false;
        _selectedAnswers.clear();
        _answeredIds.clear();
        _correctIds.clear();
        _sessionAnsweredIds.clear();
        _sessionCorrectIds.clear();
        _checkingIds.clear();
        _feedback.clear();
        _guidedExplanationVisibleIds.clear();
        _hintVisibleIds.clear();
        _barrierReportedIds.clear();
        _selectedBarriers.clear();
        _wrongAttemptCounts.clear();
        _remediationBaselineAnswered = 0;
        _remediationBaselineCorrect = 0;
        _currentIndex = 0;
        _adaptiveExerciseOrder = const [];
        _progressUnavailable = false;
        _loading = true;
      });
      _loadProgress();
    });
  }

  Future<void> _applySavedTeacherVoice(SharedPreferences prefs) async {
    final language = prefs.getString('proftogo_voice_language') ?? 'fr-FR';
    try {
      await _tts.setLanguage(language);
    } catch (_) {
      // Keep the device's current voice if the saved locale is unavailable.
    }
    final savedVoiceKey = prefs.getString('proftogo_voice_key');
    if (savedVoiceKey == null) return;
    final separator = savedVoiceKey.lastIndexOf('|');
    if (separator <= 0 || separator >= savedVoiceKey.length - 1) return;
    try {
      await _tts.setVoice({
        'name': savedVoiceKey.substring(0, separator),
        'locale': savedVoiceKey.substring(separator + 1),
      });
    } catch (_) {
      // A saved voice may no longer exist after a system TTS update.
    }
  }

  Future<void> _speakExercise(Exercise exercise) async {
    if (_speaking) {
      await _tts.stop();
      if (mounted) setState(() => _speaking = false);
      return;
    }
    final letters = ['A', 'B', 'C', 'D', 'E', 'F'];
    final choices = exercise.options.asMap().entries.map((entry) =>
      'Choix ${entry.key < letters.length ? letters[entry.key] : entry.key + 1}. ${entry.value}'
    ).join('. ');
    final explanation = _answeredIds.contains(exercise.id)
        ? ' Explication. ${exercise.explanation}'
        : '';
    try {
      await _tts.stop();
      final prefs = await SharedPreferences.getInstance();
      await _applySavedTeacherVoice(prefs);
      final savedRate = prefs.getDouble('proftogo_voice_rate');
      final savedPitch = prefs.getDouble('proftogo_voice_pitch');
      await _tts.setSpeechRate((savedRate ?? 0.70).clamp(0.50, 1.0).toDouble());
      await _tts.setPitch((savedPitch ?? 1.0).clamp(0.75, 1.30).toDouble());
      await _tts.setVolume(1.0);
      if (mounted) setState(() => _speaking = true);
      await _tts.speak('Question ${_currentIndex + 1}. ${exercise.question}. $choices.$explanation');
    } catch (_) {
      if (mounted) {
        setState(() => _speaking = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('La lecture audio n’est pas disponible sur cet appareil.')),
        );
      }
    }
  }

  Future<void> _loadProgress() async {
    final version = ++_progressLoadVersion;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    try {
      final progress = await ProgressService.load();
      final wrongCounts = await ProgressService.loadWrongAttemptCounts();
      final attempts = await ProgressService.loadAttemptHistory();
      final dueReviewIds = AdaptiveLearningService.dueReviewExerciseIds(
        progress: progress,
        attempts: attempts,
      );
      if (!mounted ||
          version != _progressLoadVersion ||
          FirebaseAuth.instance.currentUser?.uid != uid) return;
      final answeredIds = <String>{...progress.answeredExerciseIds};
      final correctIds = <String>{...progress.correctExerciseIds};
      if (widget.reviewExerciseId != null) {
        answeredIds.remove(widget.reviewExerciseId);
        correctIds.remove(widget.reviewExerciseId);
      }
      final exerciseById = <String, Exercise>{
        for (final exercise in demoExercises) exercise.id: exercise,
        for (final exercise in annualCoreExercises) exercise.id: exercise,
      };
      final focusIds = widget.focusExerciseIds?.toSet();
      // Une séance ciblée de remédiation doit autoriser à nouveau les
      // questions qu'elle contient, même si elles figurent déjà dans
      // l'historique. Les acquis historiques restent conservés dans ProgressService.
      if (widget.isRemediation && focusIds != null) {
        answeredIds.removeAll(focusIds);
        correctIds.removeAll(focusIds);
      }
      final lessonExercises = exerciseById.values.where((exercise) =>
        exercise.lessonId == widget.lesson.id &&
        (widget.reviewExerciseId == null || exercise.id == widget.reviewExerciseId) &&
        (focusIds == null || focusIds.contains(exercise.id))
      ).toList();
      final originalPosition = <String, int>{
        for (var index = 0; index < lessonExercises.length; index++)
          lessonExercises[index].id: index,
      };
      lessonExercises.sort((a, b) {
        int priority(Exercise exercise) {
          if ((wrongCounts[exercise.id] ?? 0) > 0) return 0;
          if (dueReviewIds.contains(exercise.id)) return 1;
          if (!answeredIds.contains(exercise.id) && !correctIds.contains(exercise.id)) return 2;
          return 3;
        }
        // En remédiation, l'ordre pédagogique prime sur l'historique :
        // commencer par une question facile, puis monter vers moyen et difficile.
        // Dans une séance ordinaire, conserver d'abord les priorités de révision.
        final byDifficulty = a.difficulty.index.compareTo(b.difficulty.index);
        if (widget.isRemediation && byDifficulty != 0) return byDifficulty;
        final byPriority = priority(a).compareTo(priority(b));
        if (byPriority != 0) return byPriority;
        final byErrors = (wrongCounts[b.id] ?? 0).compareTo(wrongCounts[a.id] ?? 0);
        if (byErrors != 0) return byErrors;
        if (byDifficulty != 0) return byDifficulty;
        return originalPosition[a.id]!.compareTo(originalPosition[b.id]!);
      });
      final latestAttemptByExercise = <String, ExerciseAttemptRecord>{};
      if (widget.isRemediation && focusIds != null) {
        for (final attempt in attempts) {
          if (focusIds.contains(attempt.exerciseId)) {
            latestAttemptByExercise.putIfAbsent(attempt.exerciseId, () => attempt);
          }
        }
      }
      final baselineAnswered = latestAttemptByExercise.length;
      final baselineCorrect = latestAttemptByExercise.values
          .where((attempt) => attempt.isCorrect)
          .length;
      if (!mounted ||
          version != _progressLoadVersion ||
          FirebaseAuth.instance.currentUser?.uid != uid) return;
      setState(() {
        _remediationBaselineAnswered = baselineAnswered;
        _remediationBaselineCorrect = baselineCorrect;
        _answeredIds
          ..clear()
          ..addAll(answeredIds);
        _correctIds
          ..clear()
          ..addAll(correctIds);
        _wrongAttemptCounts
          ..clear()
          ..addAll(wrongCounts);
        _adaptiveExerciseOrder = lessonExercises.map((exercise) => exercise.id).toList();
        _loading = false;
      });
    } catch (_) {
      if (!mounted ||
          version != _progressLoadVersion ||
          FirebaseAuth.instance.currentUser?.uid != uid) return;
      setState(() {
        _progressUnavailable = true;
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    unawaited(_tts.stop());
    super.dispose();
  }


  Future<void> _reportBarrier(String exerciseId, String category) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    try {
      await ProgressService.recordLearningBarrier(category);
      if (!mounted || FirebaseAuth.instance.currentUser?.uid != uid) return;
      setState(() {
        _barrierReportedIds.add(exerciseId);
        _selectedBarriers[exerciseId] = category;
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Merci. Ton indication aidera à choisir les prochaines révisions.')));
    } catch (_) {
      if (!mounted || FirebaseAuth.instance.currentUser?.uid != uid) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Indication non enregistrée. Réessaie plus tard.')));
    }
  }

  Future<void> _checkAnswer(Exercise exercise) async {
    final answer = _selectedAnswers[exercise.id];
    if (answer == null ||
        _answeredIds.contains(exercise.id) ||
        _checkingIds.contains(exercise.id)) {
      return;
    }

    final uid = FirebaseAuth.instance.currentUser?.uid;
    final isCorrect = answer == exercise.correctIndex;
    setState(() => _checkingIds.add(exercise.id));
    try {
      await ProgressService.recordAttempt(
        exerciseId: exercise.id,
        lessonId: widget.lesson.id,
        isCorrect: isCorrect,
      );
      if (!mounted || FirebaseAuth.instance.currentUser?.uid != uid) return;
      final earnedXp = await ProgressService.recordAnswer(
        exerciseId: exercise.id,
        isCorrect: isCorrect,
      );
      if (!mounted || FirebaseAuth.instance.currentUser?.uid != uid) return;
      if (isCorrect) {
        await ProgressService.clearReviewExercise(exercise.id);
      } else {
        await ProgressService.recordWrongAnswer(
          exercise.id,
          skillId: widget.lesson.id,
        );
      }
      final updatedWrongCounts = isCorrect
          ? <String, int>{}
          : await ProgressService.loadWrongAttemptCounts();
      if (!mounted || FirebaseAuth.instance.currentUser?.uid != uid) return;
      setState(() {
        _checkingIds.remove(exercise.id);
        _sessionAnsweredIds.add(exercise.id);
        if (isCorrect) {
          _sessionCorrectIds.add(exercise.id);
          _answeredIds.add(exercise.id);
          _correctIds.add(exercise.id);
        } else {
          _wrongAttemptCounts
            ..clear()
            ..addAll(updatedWrongCounts);
        }
        _feedback[exercise.id] = isCorrect
            ? (earnedXp ? 'Bonne réponse ! +10 XP' : 'Bonne réponse !')
            : 'Pas tout à fait. Relis l’explication et essaie encore.';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_feedback[exercise.id]!)),
      );
    } catch (_) {
      if (!mounted || FirebaseAuth.instance.currentUser?.uid != uid) return;
      setState(() => _checkingIds.remove(exercise.id));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enregistrement impossible. Vérifie puis réessaie.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final childMode = ref.watch(schoolLevelProvider).index <= SchoolLevel.cm2.index;
    // Fusionner les catalogues par identifiant : une même question ne doit
    // apparaître qu'une fois dans la séance, même si elle existe en démo et en annuel.
    final exercisesById = <String, Exercise>{
      for (final exercise in demoExercises) exercise.id: exercise,
      for (final exercise in annualCoreExercises) exercise.id: exercise,
    };
    final focusIds = widget.focusExerciseIds?.toSet();
    final matchingExercises = exercisesById.values
        .where((exercise) =>
            exercise.lessonId == widget.lesson.id &&
            (widget.reviewExerciseId == null ||
                exercise.id == widget.reviewExerciseId) &&
            (focusIds == null || focusIds.contains(exercise.id)))
        .toList();
    final items = _adaptiveExerciseOrder.isEmpty
        ? matchingExercises
        : [
            for (final id in _adaptiveExerciseOrder)
              if (exercisesById[id] != null) exercisesById[id]!,
          ];
    final completedCount = _sessionCorrectIds.length;
    final evaluatedCount = _sessionAnsweredIds.length;
    final completion = evaluatedCount == 0 ? 0.0 : completedCount / evaluatedCount;
    final missedExercises = items.where((e) => _sessionAnsweredIds.contains(e.id) && !_sessionCorrectIds.contains(e.id)).toList();
    // Prefer fresh questions from the same lesson for remediation. If the
    // lesson has no unused alternatives, fall back to the missed questions.
    final alternativeRemediationExercises = exercisesById.values.where((exercise) =>
      exercise.lessonId == widget.lesson.id &&
      // Ne pas proposer comme « nouvelle question » un exercice déjà validé
      // auparavant : il serait verrouillé par _answeredIds dans la séance.
      !_answeredIds.contains(exercise.id) &&
      !_sessionAnsweredIds.contains(exercise.id) &&
      !missedExercises.any((missed) => missed.id == exercise.id)
    ).toList()
      ..sort((a, b) => a.difficulty.index.compareTo(b.difficulty.index));
    final remediationExercises = alternativeRemediationExercises.isNotEmpty
        ? alternativeRemediationExercises
        : missedExercises;
    final masteryLabel = evaluatedCount == 0
        ? 'Non évalué'
        : completion < 0.5
            ? 'Non acquis'
            : completion < 0.7
                ? 'En cours d’acquisition'
                : completion < 0.9
                    ? 'Acquis'
                    : 'Très bien maîtrisé';
    final masteryAdvice = evaluatedCount == 0
        ? 'Réponds aux questions pour mesurer tes acquis.'
        : evaluatedCount < items.length
            ? 'Évaluation partielle : réponds aux questions restantes pour confirmer ton niveau.'
            : completion < 0.5
                ? 'Reprends la leçon avec le professeur, puis refais les exercices de découverte.'
                : completion < 0.7
                    ? 'Relis les points clés et entraîne-toi encore sur les notions difficiles.'
                    : completion < 0.9
                        ? 'Tu peux poursuivre, puis refaire les questions manquées pour consolider.'
                        : 'Bravo ! Tu maîtrises très bien cette leçon. Entretiens tes acquis avec une révision espacée.';

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Exercices')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Exercices')),
        body: const Center(child: Text('Les exercices arrivent bientôt.')),
      );
    }

    if (_currentIndex >= items.length) {
      return Scaffold(
        appBar: AppBar(title: const Text('Bilan des exercices')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 18),
            Icon(Icons.emoji_events_rounded,
                size: 76, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 14),
            const Text('Séance terminée !',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('$completedCount bonne(s) réponse(s) sur $evaluatedCount question(s) évaluée(s)',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              '${(completion * 100).round()} % de réussite',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 14),
            LinearProgressIndicator(value: completion, minHeight: 10),
            if (widget.isRemediation && _remediationBaselineAnswered > 0) ...[
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Mon évolution après la reprise',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      const SizedBox(height: 8),
                      Text('Avant : $_remediationBaselineCorrect/$_remediationBaselineAnswered bonne(s) réponse(s) • '
                          'Maintenant : $completedCount/$evaluatedCount'),
                      if (evaluatedCount > 0) ...[
                        const SizedBox(height: 8),
                        Text(
                          completion * 100 >
                                  (_remediationBaselineCorrect / _remediationBaselineAnswered) * 100
                              ? 'Progression constatée : tu réussis mieux cette reprise. Continue les rappels pour consolider.'
                              : completion * 100 ==
                                      (_remediationBaselineCorrect / _remediationBaselineAnswered) * 100
                                  ? 'Résultat stable : reprends les explications et réessaie plus tard pour confirmer.'
                                  : 'La notion demande encore du travail. Revois le cours avec le professeur avant une nouvelle tentative.',
                          style: const TextStyle(height: 1.4),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text('Une seule reprise ne suffit pas à déclarer une notion maîtrisée : PROFTOGO vérifie aussi les réussites lors des prochaines révisions.',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Niveau de maîtrise',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 7),
                    Text(masteryLabel,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Theme.of(context).colorScheme.primary,
                        )),
                    const SizedBox(height: 6),
                    Text(masteryAdvice, style: const TextStyle(height: 1.4)),
                    if (evaluatedCount < items.length && evaluatedCount > 0) ...[
                      const SizedBox(height: 6),
                      Text('$evaluatedCount question(s) évaluée(s) sur ${items.length}.',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Mon bilan d’apprentissage',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.check_circle_rounded, color: Colors.green),
                        const SizedBox(width: 8),
                        Expanded(child: Text('$completedCount exercice(s) validé(s)')),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        const Icon(Icons.refresh_rounded),
                        const SizedBox(width: 8),
                        Expanded(child: Text('${missedExercises.length} notion(s) à consolider')),
                      ],
                    ),
                    const Divider(height: 22),
                    Text(
                      evaluatedCount == 0
                          ? 'Tu as terminé le parcours sans réponse enregistrée. Reviens aux questions pour obtenir une évaluation de tes acquis.'
                          : completion == 1
                              ? 'Excellent travail ! Toutes tes réponses évaluées sont justes. Tu peux passer à la suite et refaire cette séance plus tard pour entretenir tes acquis.'
                              : completion >= 0.7
                                  ? 'Bon travail : les bases sont là. Revois les explications des questions manquées, puis refais un petit entraînement.'
                                  : 'Ne te décourage pas. Relis le cours et ses points clés, puis reprends les notions une par une. Chaque erreur indique ce qu’il faut travailler.',
                      style: const TextStyle(height: 1.45),
                    ),
                  ],
                ),
              ),
            ),
            if (missedExercises.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Plan de révision conseillé',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      const SizedBox(height: 8),
                      const Text('Le professeur te conseille de reprendre ces questions :'),
                      const SizedBox(height: 8),
                      for (final missed in missedExercises.take(5))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.lightbulb_outline_rounded, size: 19),
                              const SizedBox(width: 8),
                              Expanded(child: Text(missed.question)),
                            ],
                          ),
                        ),
                      if (missedExercises.length > 5)
                        Text('Et ${missedExercises.length - 5} autre(s) question(s) à revoir.'),
                      if (widget.lesson.keyPoints.isNotEmpty) ...[
                        const Divider(height: 20),
                        const Text('À relire dans le cours :',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        ...widget.lesson.keyPoints.take(3).map((point) =>
                          Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text('• $point'),
                          )),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 22),
            if (missedExercises.isNotEmpty && !widget.isRemediation) ...[
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).pushReplacement<void, void>(
                    MaterialPageRoute(
                      builder: (_) => ExerciseScreen(
                        lesson: widget.lesson,
                        focusExerciseIds: remediationExercises.map((exercise) => exercise.id).toList(),
                        isRemediation: true,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.track_changes_rounded),
                label: Text(alternativeRemediationExercises.isNotEmpty
                    ? 'M’entraîner avec d’autres questions (${remediationExercises.length})'
                    : 'Reprendre les questions manquées (${remediationExercises.length})'),
              ),
              const SizedBox(height: 6),
            ],
            if (missedExercises.isNotEmpty && widget.isRemediation) ...[
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: Text(
                  'Tu as terminé cette reprise. Relis les points clés avec le professeur avant de refaire toute la leçon.',
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            FilledButton.icon(
              onPressed: () => setState(() => _currentIndex = 0),
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Revoir les exercices'),
            ),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.menu_book_outlined),
              label: const Text('Retour à la leçon'),
            ),
          ],
        ),
      );
    }

    final exercise = items[_currentIndex];
    final answered = _answeredIds.contains(exercise.id);
    final selected = _selectedAnswers[exercise.id];
    final isCorrect = _correctIds.contains(exercise.id);
    final isLast = _currentIndex == items.length - 1;
    // Les questions sont réparties en trois étapes de séance. Cela structure
    // l'entraînement sans prétendre connaître une difficulté absente du catalogue.
    final stageIndex = ((_currentIndex * 3) ~/ items.length).clamp(0, 2);
    const stageTitles = ['Découverte', 'Consolidation', 'Défi'];
    const stageDescriptions = [
      'Je découvre la notion et je prends confiance.',
      'Je réutilise la méthode pour mieux maîtriser.',
      'Je mobilise mes acquis et je vérifie ce que je sais faire.',
    ];
    final stageStart = (items.length * stageIndex / 3).floor();
    final stageEnd = stageIndex == 2
        ? items.length
        : (items.length * (stageIndex + 1) / 3).floor();
    final stageTotal = (stageEnd - stageStart).clamp(1, items.length);
    final stageProgress = ((_currentIndex - stageStart + 1) / stageTotal)
        .clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(title: Text(widget.reviewExerciseId != null
          ? 'Je corrige mon erreur'
          : childMode ? 'Je m’entraîne' : 'Exercices • question par question')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          if (_progressUnavailable)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text('La progression enregistrée ne peut pas être chargée pour le moment. Tu peux continuer les exercices, mais vérifie le stockage de ton appareil avant de quitter.'),
              ),
            ),
          Text(
            widget.reviewExerciseId != null
                ? 'Reprends cette question calmement. Relis l’explication, cherche pourquoi la bonne réponse est correcte, puis réessaie sans te presser.'
                : childMode
                ? 'Écoute la question, puis touche la réponse qui te semble juste. Tu peux réécouter autant que tu veux.'
                : 'Réponds à une question, vérifie ta réponse, puis passe à la suivante. Chaque bonne réponse rapporte 10 XP.',
            style: const TextStyle(fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _speakExercise(exercise),
              icon: Icon(_speaking ? Icons.stop_circle_rounded : Icons.volume_up_rounded),
              label: Text(_speaking ? 'Arrêter la lecture' : 'Écouter la question et les réponses'),
              style: FilledButton.styleFrom(
                minimumSize: Size.fromHeight(childMode ? 58 : 48),
                textStyle: TextStyle(fontSize: childMode ? 17 : 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Progression de la leçon',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('${_currentIndex + 1}/${items.length}'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: (_currentIndex + 1) / items.length,
                    minHeight: 8,
                  ),
                  const SizedBox(height: 7),
                  Text('$completedCount exercice(s) validé(s) sur ${items.length}.'),
                ],
              ),
            ),
          ),
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.stairs_rounded,
                          color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'ÉTAPE ${stageIndex + 1}/3 • ${stageTitles[stageIndex]}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      Text('${(stageProgress * 100).round()} %'),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Text(stageDescriptions[stageIndex]),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Chip(
                      avatar: const Icon(Icons.signal_cellular_alt_rounded, size: 17),
                      label: Text('Difficulté : ${exercise.difficulty.label}'),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                  const SizedBox(height: 5),
                  LinearProgressIndicator(value: stageProgress, minHeight: 6),
                  const SizedBox(height: 5),
                  Text(
                    'Parcours progressif : découverte, consolidation, puis défi.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'QUESTION ${_currentIndex + 1}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .6,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    exercise.question,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, height: 1.35),
                  ),
                  const SizedBox(height: 12),
                  if (!_hintVisibleIds.contains(exercise.id) && !answered) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () => setState(() => _hintVisibleIds.add(exercise.id)),
                        icon: const Icon(Icons.lightbulb_outline_rounded),
                        label: const Text('Obtenir un indice du professeur'),
                      ),
                    ),
                  ],
                  if (_hintVisibleIds.contains(exercise.id) && !answered) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.tertiaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Indice pour réfléchir',
                              style: TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 5),
                          Text(
                            widget.lesson.keyPoints.isNotEmpty
                                ? widget.lesson.keyPoints.first
                                : widget.lesson.summary,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Cet indice aide à retrouver la notion. Il ne donne pas directement la bonne réponse.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                  ...List.generate(exercise.options.length, (index) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: RadioListTile<int>(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                      value: index,
                      groupValue: isCorrect ? exercise.correctIndex : selected,
                      onChanged: answered || _checkingIds.contains(exercise.id)
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedAnswers[exercise.id] = value;
                                  _feedback.remove(exercise.id);
                                  _guidedExplanationVisibleIds.remove(exercise.id);
                                });
                              }
                            },
                      minVerticalPadding: childMode ? 16 : 10,
                      visualDensity: VisualDensity.standard,
                      title: Text(
                        childMode ? '${String.fromCharCode(65 + index)}. ${exercise.options[index]}' : exercise.options[index],
                        style: TextStyle(fontSize: childMode ? 19 : 16, height: 1.3, fontWeight: childMode ? FontWeight.w600 : FontWeight.normal),
                      ),
                    ));
                  }),
                  if (_feedback.containsKey(exercise.id) && !answered) ...[
                    const SizedBox(height: 8),
                    Text(
                      _feedback[exercise.id]!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Correction du professeur',
                              style: TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          Text(
                            '1. Je repère la notion : ${widget.lesson.title}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 5),
                          Text('2. Je retrouve la bonne réponse : ${exercise.options[exercise.correctIndex]}'),
                          const SizedBox(height: 5),
                          Text('3. Je comprends pourquoi : ${exercise.explanation}'),
                          const SizedBox(height: 8),
                          Text(
                            'Conseil : relis cette correction, puis essaie d’expliquer avec tes propres mots pourquoi cette réponse est juste.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (_feedback.containsKey(exercise.id) && !answered) ...[
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => setState(() {
                        if (_guidedExplanationVisibleIds.contains(exercise.id)) {
                          _guidedExplanationVisibleIds.remove(exercise.id);
                        } else {
                          _guidedExplanationVisibleIds.add(exercise.id);
                        }
                      }),
                      icon: Icon(_guidedExplanationVisibleIds.contains(exercise.id)
                          ? Icons.expand_less_rounded
                          : Icons.lightbulb_outline_rounded),
                      label: Text(_guidedExplanationVisibleIds.contains(exercise.id)
                          ? 'Masquer la reprise guidée'
                          : 'Explique-moi autrement, étape par étape'),
                    ),
                    if (_guidedExplanationVisibleIds.contains(exercise.id))
                      Card(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                childMode ? 'On apprend tranquillement' : 'Reprise guidée du professeur',
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                              ),
                              const SizedBox(height: 10),
                              const Text('ÉTAPE 1 — Je retrouve la leçon',
                                  style: TextStyle(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Text(widget.lesson.summary),
                              if (widget.lesson.keyPoints.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                const Text('ÉTAPE 2 — Je retiens ces idées',
                                    style: TextStyle(fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                ...widget.lesson.keyPoints.map((point) => Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text('• $point'),
                                )),
                              ],
                              const SizedBox(height: 10),
                              const Text('ÉTAPE 3 — Je comprends la correction',
                                  style: TextStyle(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Text(exercise.explanation),
                              const SizedBox(height: 10),
                              Text(
                                childMode
                                    ? 'Prends ton temps. Relis chaque étape, puis choisis à nouveau ta réponse.'
                                    : 'Compare la notion du cours avec la correction. Repère l’étape qui t’a manqué, puis modifie ta réponse.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                  if ((_wrongAttemptCounts[exercise.id] ?? 0) >= 2 && !answered) ...[
                    const SizedBox(height: 12),
                    Card(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(childMode ? 'On reprend doucement' : 'Reprise guidée de la notion',
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            const SizedBox(height: 8),
                            Text(childMode
                                ? 'Tu as le droit de prendre ton temps. Fais ces trois petites étapes avant de choisir encore.'
                                : 'Après ${_wrongAttemptCounts[exercise.id]} tentatives incorrectes, prends un temps de reprise avant de répondre à nouveau.'),
                            const SizedBox(height: 8),
                            Text(childMode
                                ? '1. Écoute et relis la question.\n2. Repère les mots ou les informations importantes.\n3. Regarde l’explication et cherche pourquoi elle aide à trouver la réponse.'
                                : '1. Reformule la consigne.\n2. Repère les données et la notion du cours qui peuvent servir.\n3. Compare ta démarche avec l’explication, puis vérifie à nouveau.'),
                            const SizedBox(height: 8),
                            ExpansionTile(
                              tilePadding: EdgeInsets.zero,
                              childrenPadding: const EdgeInsets.only(bottom: 8),
                              title: const Text('Revoir le cours et l’explication'),
                              children: [
                                Align(alignment: Alignment.centerLeft, child: Text(widget.lesson.summary)),
                                if (widget.lesson.keyPoints.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Align(alignment: Alignment.centerLeft, child: Text(widget.lesson.keyPoints.map((e) => '• $e').join('\\n'))),
                                ],
                                const SizedBox(height: 8),
                                Align(alignment: Alignment.centerLeft, child: Text('Explication : ${exercise.explanation}')),
                              ],
                            ),
                            Text('Tu peux modifier ta réponse et réessayer. Cette aide ne retire aucun point.',
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (_feedback.containsKey(exercise.id) && !answered && !_barrierReportedIds.contains(exercise.id)) ...[
                    const SizedBox(height: 12),
                    const Text('Qu’est-ce qui t’a surtout gêné ? (facultatif)', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 6, children: [
                      ActionChip(label: const Text('Lire la consigne'), onPressed: () => _reportBarrier(exercise.id, 'lecture')),
                      ActionChip(label: const Text('Comprendre la leçon'), onPressed: () => _reportBarrier(exercise.id, 'comprehension')),
                      ActionChip(label: const Text('Trouver la méthode'), onPressed: () => _reportBarrier(exercise.id, 'methode')),
                    ]),
                    Text('Tu peux ignorer cette question. Ce choix est une indication personnelle, pas une évaluation automatique.', style: Theme.of(context).textTheme.bodySmall),
                  ],
                  if (_selectedBarriers.containsKey(exercise.id)) ...[
                    const SizedBox(height: 12),
                    Card(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Mon aide personnalisée', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            const SizedBox(height: 8),
                            Text(
                              _selectedBarriers[exercise.id] == 'lecture'
                                  ? (childMode
                                      ? 'Écoute la question avec le bouton audio. Puis répète-la doucement avec tes propres mots. Repère ce qu’on te demande avant de choisir.'
                                      : 'Écoute la consigne, relis-la lentement et reformule-la avec tes mots. Identifie précisément ce que la question demande avant de répondre.')
                                  : _selectedBarriers[exercise.id] == 'comprehension'
                                      ? (childMode
                                          ? 'Reviens à la leçon. Lis ou écoute le petit résumé, regarde l’exemple, puis essaie de raconter ce que tu as compris.'
                                          : 'Reprends le résumé et l’exemple de la leçon. Explique l’idée principale avec tes mots, puis reviens à la question.')
                                      : (childMode
                                          ? 'Cherche les indices dans la question. Fais un petit dessin ou avance étape par étape. Compare ensuite avec l’explication.'
                                          : 'Repère les informations utiles, écris les étapes de ta démarche et compare-les à l’explication. Ne cherche pas seulement la réponse : identifie la méthode.'),
                            ),
                            if (_selectedBarriers[exercise.id] == 'comprehension') ...[
                              const SizedBox(height: 10),
                              ExpansionTile(
                                tilePadding: EdgeInsets.zero,
                                childrenPadding: const EdgeInsets.only(bottom: 8),
                                title: const Text('Revoir le résumé de la leçon'),
                                children: [
                                  Align(alignment: Alignment.centerLeft, child: Text(widget.lesson.summary)),
                                  const SizedBox(height: 6),
                                  Align(alignment: Alignment.centerLeft, child: Text(widget.lesson.keyPoints.join(' • '))),
                                ],
                              ),
                            ],
                            const SizedBox(height: 6),
                            Text('Tu peux prendre ton temps. Une erreur est une occasion d’apprendre.',
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (answered) ...[
                    const Divider(height: 24),
                    Text(
                      isCorrect ? 'Bonne réponse validée !' : 'Réponse déjà enregistrée',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: isCorrect
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text('Bonne réponse : ${exercise.options[exercise.correctIndex]}'),
                    const SizedBox(height: 7),
                    Text('Explication : ${exercise.explanation}',
                        style: const TextStyle(height: 1.45)),
                  ],
                  if (!answered) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: selected == null || _checkingIds.contains(exercise.id)
                            ? null
                            : () => _checkAnswer(exercise),
                        icon: const Icon(Icons.check_circle_outline),
                        label: Text(_checkingIds.contains(exercise.id)
                            ? 'Vérification…'
                            : 'Vérifier ma réponse'),
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => setState(() => _currentIndex++),
                        icon: Icon(isLast ? Icons.flag_rounded : Icons.arrow_forward_rounded),
                        label: Text(isLast ? 'Terminer les exercices' : 'Question suivante'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _currentIndex == 0
                ? null
                : () => setState(() => _currentIndex--),
            icon: const Icon(Icons.arrow_back_rounded),
            label: const Text('Question précédente'),
          ),
        ],
      ),
    );
  }
}
