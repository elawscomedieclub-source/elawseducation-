import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/progress_service.dart';
import '../../core/learner_adaptation_service.dart';
import '../../core/adaptive_learning_service.dart';
import '../../core/evaluation_service.dart';
import '../../core/school_level_provider.dart';
import '../../data/sample/sample_data.dart';
import '../../data/sample/supplemental_curriculum.dart';
import '../../data/sample/annual_core_catalog.dart';
import '../../data/models/models.dart';
import '../lesson/exercise_screen.dart';
import '../lesson/lesson_screen.dart';
import '../lesson/supplemental_curriculum_screen.dart';
import '../../shared/widgets/menu_button.dart';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  late Future<List<dynamic>> _dataFuture;
  late final StreamSubscription<User?> _authSubscription;

  Future<List<dynamic>> _loadData() => Future.wait<dynamic>([
        ProgressService.load(),
        EvaluationService.loadHistory(),
        ProgressService.loadReviewExerciseIds(),
        ProgressService.loadAttemptHistory(),
        ProgressService.loadLearningBarrierCounts(),
        ProgressService.loadVocalPartProgress(),
      ]);

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadData();
    // La page reste montée dans l'IndexedStack : ne pas afficher
    // les résultats du compte précédent après une déconnexion.
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((_) {
      if (!mounted) return;
      setState(() => _dataFuture = _loadData());
    });
  }

  void _refresh() {
    setState(() => _dataFuture = _loadData());
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedLevel = ref.watch(schoolLevelProvider);
    final selectedTrack = ref.watch(schoolTrackProvider);
    final selectedSeries = ref.watch(schoolSeriesProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const ProfTogoMenuButton(),
        title: const Text('Ma progression'),
        actions: [
          IconButton(
            tooltip: 'Actualiser ma progression',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('Impossible de charger la progression pour le moment.'));
          }
          final progress = snapshot.data![0] as ProgressSnapshot;
          final allHistory = snapshot.data![1] as List<EvaluationRecord>;
          final reviewIds = snapshot.data![2] as Set<String>;
          final attempts = snapshot.data![3] as List<ExerciseAttemptRecord>;
          // La dernière réponse connue prévaut sur une ancienne réussite :
          // une question ratée à nouveau ne reste pas affichée comme acquise.
          final latestAttemptByExercise = <String, ExerciseAttemptRecord>{};
          for (final attempt in attempts) {
            final previous = latestAttemptByExercise[attempt.exerciseId];
            if (previous == null || attempt.timestamp.isAfter(previous.timestamp)) {
              latestAttemptByExercise[attempt.exerciseId] = attempt;
            }
          }
          final dueReviewIds = AdaptiveLearningService.dueReviewExerciseIds(progress: progress, attempts: attempts);
          final upcomingReviewCounts = AdaptiveLearningService.upcomingReviewCounts(progress: progress, attempts: attempts);
          final studyStreak = AdaptiveLearningService.currentStudyStreak(attempts);
          final learningBarrierCounts = snapshot.data![4] as Map<String, int>;
          final vocalProgress = snapshot.data![5] as Map<String, Map<String, dynamic>>;
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          final activityDays = List<DateTime>.generate(
            7,
            (index) => today.subtract(Duration(days: 6 - index)),
          );
          final activityCounts = activityDays.map((day) {
            return attempts.where((attempt) {
              final localDate = attempt.timestamp.toLocal();
              return localDate.year == day.year &&
                  localDate.month == day.month &&
                  localDate.day == day.day;
            }).length;
          }).toList();
          final maxActivity = activityCounts.fold<int>(
            1,
            (maximum, count) => count > maximum ? count : maximum,
          );
          final weekAttempts = attempts.where((attempt) {
            final localDate = attempt.timestamp.toLocal();
            return !localDate.isBefore(activityDays.first) &&
                localDate.isBefore(today.add(const Duration(days: 1)));
          }).toList();
          final weekCorrect = weekAttempts.where((attempt) => attempt.isCorrect).length;
          final weekWrong = weekAttempts.length - weekCorrect;
          final weekAccuracy = weekAttempts.isEmpty
              ? 0
              : (weekCorrect / weekAttempts.length * 100).round();
          final bonusReviewQuestions = supplementalLessons
              .where((lesson) => lesson.level == selectedLevel)
              .expand((lesson) => lesson.questions.map((question) => MapEntry(lesson, question)))
              .where((entry) => reviewIds.contains(entry.value.id))
              .toList();
          final subjects = [
            ...demoSubjects.where((s) => subjectMatchesPath(s, selectedLevel, selectedTrack, selectedSeries)),
            ...annualCoreSubjects.where((s) => subjectMatchesPath(s, selectedLevel, selectedTrack, selectedSeries)),
          ];
          final subjectIds = subjects.map((s) => s.id).toSet();
          final selectedChapters = [...demoChapters, ...annualCoreChapters]
              .where((chapter) => subjectIds.contains(chapter.subjectId))
              .toList()
            ..sort((a, b) {
              final subjectOrder = subjects.indexWhere((subject) => subject.id == a.subjectId)
                  .compareTo(subjects.indexWhere((subject) => subject.id == b.subjectId));
              if (subjectOrder != 0) return subjectOrder;
              if (a.term != b.term) return a.term.compareTo(b.term);
              return a.order.compareTo(b.order);
            });
          final selectedChapterIds = selectedChapters.map((chapter) => chapter.id).toSet();
          final selectedLessons = [...demoLessons, ...annualCoreLessons]
              .where((lesson) => selectedChapterIds.contains(lesson.chapterId))
              .toList();
          final selectedLessonIds = selectedLessons.map((lesson) => lesson.id).toSet();
          final selectedAttempts = attempts
              .where((attempt) => selectedLessonIds.contains(attempt.lessonId))
              .toList();
          final learnerAdvice = LearnerAdaptationService.buildAdvice(
            selectedAttempts,
            lessonTitles: {for (final lesson in selectedLessons) lesson.id: lesson.title},
            learningBarrierCounts: learningBarrierCounts,
          );
          final attemptsByLesson = <String, List<ExerciseAttemptRecord>>{};
          for (final attempt in selectedAttempts) {
            attemptsByLesson.putIfAbsent(attempt.lessonId, () => []).add(attempt);
          }
          // Une réussite durable doit être confirmée sur plusieurs jours,
          // et non déduite d'une seule séance intensive.
          bool hasStableMastery(List<ExerciseAttemptRecord> records) {
            final recent = records.take(5).toList();
            if (recent.length < 5) return false;
            final correct = recent.where((record) => record.isCorrect).length;
            final studyDays = recent.map((record) {
              final date = record.timestamp.toLocal();
              return '${date.year}-${date.month}-${date.day}';
            }).toSet();
            return correct / recent.length >= 0.8 && studyDays.length >= 2;
          }
          final lessonsNeedingPractice = selectedLessons.where((lesson) {
            final records = attemptsByLesson[lesson.id] ?? const <ExerciseAttemptRecord>[];
            // Trois réponses récentes au minimum évitent de classer une leçon
            // sur une seule erreur isolée. Les cinq dernières tentatives sont
            // utilisées dès qu'elles sont disponibles.
            if (records.length < 3) return false;
            final recent = records.take(5).toList();
            final errors = recent.where((record) => !record.isCorrect).length;
            return errors >= 2 && errors / recent.length >= 0.4;
          }).toList()
            ..sort((a, b) {
              final aRecords = (attemptsByLesson[a.id] ?? []).take(5).toList();
              final bRecords = (attemptsByLesson[b.id] ?? []).take(5).toList();
              final aRate = aRecords.isEmpty ? 0.0 : aRecords.where((r) => !r.isCorrect).length / aRecords.length;
              final bRate = bRecords.isEmpty ? 0.0 : bRecords.where((r) => !r.isCorrect).length / bRecords.length;
              return bRate.compareTo(aRate);
            });
          final nextUnseenLesson = selectedLessons.cast<Lesson?>().firstWhere(
            (lesson) => (attemptsByLesson[lesson!.id] ?? const <ExerciseAttemptRecord>[]).isEmpty,
            orElse: () => null,
          );
          final strongLessons = selectedLessons.where((lesson) {
            final records = attemptsByLesson[lesson.id] ?? const <ExerciseAttemptRecord>[];
            return hasStableMastery(records);
          }).toList();
          // Le conseil pédagogique peut repérer une erreur persistante
          // avant que le seuil général de trois tentatives soit atteint.
          // Sa leçon devient prioritaire si elle appartient au parcours choisi.
          final advisedLesson = learnerAdvice.lessonId == null
              ? null
              : selectedLessons.cast<Lesson?>().firstWhere(
                  (lesson) => lesson!.id == learnerAdvice.lessonId,
                  orElse: () => null,
                );
          final adaptiveLesson = advisedLesson ??
              (lessonsNeedingPractice.isNotEmpty
                  ? lessonsNeedingPractice.first
                  : nextUnseenLesson ?? (strongLessons.isNotEmpty ? strongLessons.first : null));
          final adaptiveLessonAttempts = adaptiveLesson == null
              ? const <ExerciseAttemptRecord>[]
              : (attemptsByLesson[adaptiveLesson.id] ?? const <ExerciseAttemptRecord>[]);
          final adaptiveRecentAttempts = adaptiveLessonAttempts.take(5).toList();
          final adaptiveRecentErrors =
              adaptiveRecentAttempts.where((record) => !record.isCorrect).length;
          // Le statut décrit la leçon réellement recommandée, pas une autre
          // leçon faible présente ailleurs dans le parcours.
          final adaptiveLessonIsWeak = adaptiveRecentAttempts.length >= 3 &&
              adaptiveRecentErrors >= 2 &&
              adaptiveRecentErrors / adaptiveRecentAttempts.length >= 0.4;
          final adaptiveLessonIsNew = !adaptiveLessonIsWeak &&
              adaptiveLesson != null &&
              (attemptsByLesson[adaptiveLesson.id] ?? const <ExerciseAttemptRecord>[]).isEmpty;
          final adaptiveLessonIsStrong = !adaptiveLessonIsWeak &&
              !adaptiveLessonIsNew &&
              adaptiveLesson != null &&
              (attemptsByLesson[adaptiveLesson.id] ?? const <ExerciseAttemptRecord>[]).length >= 5 &&
              hasStableMastery(attemptsByLesson[adaptiveLesson.id] ?? const <ExerciseAttemptRecord>[]);
          // Sélectionner les questions dont la dernière réponse est incorrecte
          // pour proposer une séance courte de remédiation, sans rejouer toute la leçon.
          final adaptiveRemediationExerciseIds = adaptiveLesson == null
              ? <String>[]
              : latestAttemptByExercise.entries
                  .where((entry) =>
                      entry.value.lessonId == adaptiveLesson.id &&
                      !entry.value.isCorrect)
                  .map((entry) => entry.key)
                  .where((id) => [...demoExercises, ...annualCoreExercises]
                      .any((exercise) => exercise.id == id))
                  .take(3)
                  .toList();
          final chapterMastery = selectedChapters.map((chapter) {
            final chapterLessons = selectedLessons
                .where((lesson) => lesson.chapterId == chapter.id)
                .toList();
            final lessonStates = chapterLessons.map((lesson) {
              final records = attemptsByLesson[lesson.id] ?? const <ExerciseAttemptRecord>[];
              final recent = records.take(5).toList();
              final errors = recent.where((record) => !record.isCorrect).length;
              return (
                discovered: records.isNotEmpty,
                mastered: hasStableMastery(records),
                needsPractice: records.length >= 3 && errors >= 2 &&
                    errors / recent.length >= 0.4,
              );
            }).toList();
            final discovered = lessonStates.where((state) => state.discovered).length;
            final mastered = lessonStates.where((state) => state.mastered).length;
            final needsPractice = lessonStates.where((state) => state.needsPractice).length;
            final total = chapterLessons.length;
            final ratio = total == 0 ? 0.0 : mastered / total;
            final status = total == 0
                ? 'Contenu à venir'
                : mastered == total
                    ? 'Maîtrisé'
                    : needsPractice > 0
                        ? 'À renforcer'
                        : discovered == 0
                            ? 'À découvrir'
                            : 'En apprentissage';
            return (
              chapter: chapter,
              total: total,
              discovered: discovered,
              mastered: mastered,
              needsPractice: needsPractice,
              ratio: ratio,
              status: status,
            );
          }).where((item) => item.total > 0).toList();
          final chaptersByTerm = <String, List<dynamic>>{};
          for (final item in chapterMastery) {
            chaptersByTerm.putIfAbsent(item.chapter.term.toString(), () => []).add(item);
          }
          final termOrder = chaptersByTerm.keys.toList()..sort();
          final trimesterMastery = termOrder.map((term) {
            final chapters = chaptersByTerm[term]!;
            final totalLessons = chapters.fold<int>(0, (sum, item) => sum + (item.total as int));
            final discoveredLessons = chapters.fold<int>(0, (sum, item) => sum + (item.discovered as int));
            final masteredLessons = chapters.fold<int>(0, (sum, item) => sum + (item.mastered as int));
            final chaptersToStrengthen = chapters.where((item) => item.needsPractice > 0).length;
            final ratio = totalLessons == 0 ? 0.0 : masteredLessons / totalLessons;
            final status = discoveredLessons == 0
                ? 'À découvrir'
                : masteredLessons == totalLessons
                    ? 'Maîtrisé'
                    : chaptersToStrengthen > 0
                        ? 'À renforcer'
                        : 'En cours';
            final normalizedTerm = term.toString().toLowerCase();
            final label = normalizedTerm.contains('1') || normalizedTerm.contains('premier')
                ? 'Trimestre 1'
                : normalizedTerm.contains('2') || normalizedTerm.contains('deux')
                    ? 'Trimestre 2'
                    : normalizedTerm.contains('3') || normalizedTerm.contains('trois')
                        ? 'Trimestre 3'
                        : 'Période $term';
            return (
              label: label,
              chapters: chapters.length,
              totalLessons: totalLessons,
              discoveredLessons: discoveredLessons,
              masteredLessons: masteredLessons,
              chaptersToStrengthen: chaptersToStrengthen,
              ratio: ratio,
              status: status,
            );
          }).toList();
          final history = allHistory.where((r) => r.level == selectedLevel.label && (subjectIds.contains(r.subjectId) || r.subjectId.startsWith('composition_${selectedLevel.name}_${selectedTrack.name}_${selectedSeries}_'))).toList();
          final exercisesBySubject = <String, List<String>>{};
          for (final subject in subjects) {
            final chapterIds = [...demoChapters, ...annualCoreChapters].where((c) => c.subjectId == subject.id).map((c) => c.id).toSet();
            final lessonIds = [...demoLessons, ...annualCoreLessons].where((l) => chapterIds.contains(l.chapterId)).map((l) => l.id).toSet();
            exercisesBySubject[subject.id] = [...demoExercises, ...annualCoreExercises]
                .where((e) => lessonIds.contains(e.lessonId)).map((e) => e.id).toList();
          }
          final subjectLearningSummary = subjects.map((subject) {
            final subjectChapterIds = selectedChapters
                .where((chapter) => chapter.subjectId == subject.id)
                .map((chapter) => chapter.id)
                .toSet();
            final subjectLessons = selectedLessons
                .where((lesson) => subjectChapterIds.contains(lesson.chapterId))
                .toList();
            final subjectLessonIds = subjectLessons.map((lesson) => lesson.id).toSet();
            final subjectAttempts = selectedAttempts
                .where((attempt) => subjectLessonIds.contains(attempt.lessonId))
                .toList()
              ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
            final recent = subjectAttempts.take(10).toList();
            final recentCorrect = recent.where((attempt) => attempt.isCorrect).length;
            final accuracy = recent.isEmpty ? 0.0 : recentCorrect / recent.length;
            final studiedLessons = subjectLessons.where((lesson) =>
                (attemptsByLesson[lesson.id] ?? const <ExerciseAttemptRecord>[]).isNotEmpty).length;
            final masteredLessons = subjectLessons.where((lesson) =>
                hasStableMastery(attemptsByLesson[lesson.id] ?? const <ExerciseAttemptRecord>[])).length;
            final weakLessons = subjectLessons.where((lesson) =>
                lessonsNeedingPractice.any((weak) => weak.id == lesson.id)).length;
            final status = subjectAttempts.isEmpty
                ? 'À découvrir'
                : weakLessons > 0
                    ? 'À renforcer'
                    : subjectLessons.isNotEmpty && masteredLessons == subjectLessons.length
                        ? 'Maîtrisée'
                        : 'En cours';
            return (
              subject: subject,
              totalLessons: subjectLessons.length,
              studiedLessons: studiedLessons,
              masteredLessons: masteredLessons,
              weakLessons: weakLessons,
              attempts: subjectAttempts.length,
              accuracy: accuracy,
              status: status,
            );
          }).toList();
          final bonusIds = supplementalLessons
              .where((lesson) => lesson.level == selectedLevel)
              .expand((lesson) => lesson.questions)
              .map((question) => question.id)
              .toSet();
          final allIds = {
            ...exercisesBySubject.values.expand((ids) => ids),
            ...bonusIds,
          };
          final answered = allIds.where(progress.answeredExerciseIds.contains).length;
          final bonusAnswered = bonusIds.where(progress.answeredExerciseIds.contains).length;
          final xp = progress.xp;
          final overall = allIds.isEmpty ? 0.0 : answered / allIds.length;
          final average = history.isEmpty ? 0.0 : history.map((r) => r.score).reduce((a, b) => a + b) / history.length;
          final best = history.isEmpty ? 0 : history.map((r) => r.score).reduce((a, b) => a > b ? a : b);
          final dailyMissionLesson = lessonsNeedingPractice.isNotEmpty
              ? lessonsNeedingPractice.first
              : nextUnseenLesson ?? adaptiveLesson;
          final dailyMissionIsNew = dailyMissionLesson != null &&
              (attemptsByLesson[dailyMissionLesson.id] ?? const <ExerciseAttemptRecord>[]).isEmpty;
          final dailyMissionReason = lessonsNeedingPractice.isNotEmpty
              ? 'ProfTogo a repéré une notion à renforcer dans tes réponses récentes.'
              : dailyMissionIsNew
                  ? 'Découvre une notion de ton programme et avance à ton rythme.'
                  : dailyMissionLesson != null
                      ? 'Consolide tes acquis avec quelques exercices ciblés.'
                      : 'Choisis une matière et commence une petite séance.';
          final vocalLessonSummary = selectedLessons.map((lesson) {
            final entries = vocalProgress.entries
                .where((entry) => entry.key.startsWith('${lesson.id}::'))
                .toList();
            final masteredParts = entries.where((entry) => entry.value['mastered'] == true).length;
            final needsReview = entries.where((entry) =>
                entry.value['mastered'] != true &&
                (entry.value['attempts'] is List) &&
                (entry.value['attempts'] as List).isNotEmpty).length;
            final dueParts = entries.where((entry) {
              final dueAt = DateTime.tryParse(entry.value['nextReviewAt']?.toString() ?? '');
              return dueAt != null && !dueAt.isAfter(now);
            }).length;
            final scores = entries.expand((entry) {
              final attempts = entry.value['attempts'];
              if (attempts is! List) return <int>[];
              return attempts.whereType<Map>().map((attempt) =>
                (attempt['score'] as num?)?.toInt() ?? 0);
            }).toList();
            final attemptCount = scores.length;
            final averageScore = attemptCount == 0
                ? 0
                : (scores.reduce((a, b) => a + b) / attemptCount).round();
            return (
              lesson: lesson,
              practiced: entries.length,
              mastered: masteredParts,
              review: needsReview,
              due: dueParts,
              attempts: attemptCount,
              average: averageScore,
              priority: dueParts * 3 + needsReview * 2 + (entries.length - masteredParts - needsReview),
            );
          }).where((item) => item.practiced > 0).toList()
            ..sort((a, b) => b.priority.compareTo(a.priority));
          final vocalMasteredTotal = vocalLessonSummary.fold<int>(0, (sum, item) => sum + item.mastered);
          final vocalReviewTotal = vocalLessonSummary.fold<int>(0, (sum, item) => sum + item.review);
          final vocalDueTotal = vocalLessonSummary.fold<int>(0, (sum, item) => sum + item.due);
          final vocalAttemptTotal = vocalLessonSummary.fold<int>(0, (sum, item) => sum + item.attempts);
          final vocalScoreCount = vocalLessonSummary.fold<int>(0, (sum, item) => sum + item.attempts);
          final vocalWeightedScore = vocalLessonSummary.fold<int>(0, (sum, item) => sum + item.average * item.attempts);
          final vocalAverage = vocalScoreCount == 0 ? 0 : (vocalWeightedScore / vocalScoreCount).round();
          final lessonMastery = selectedLessons.map((lesson) {
            final records = (attemptsByLesson[lesson.id] ?? const <ExerciseAttemptRecord>[]).take(5).toList();
            final correct = records.where((record) => record.isCorrect).length;
            final accuracy = records.isEmpty ? 0.0 : correct / records.length;
            final status = records.isEmpty
                ? 'À découvrir'
                : hasStableMastery(attemptsByLesson[lesson.id] ?? const <ExerciseAttemptRecord>[])
                    ? 'Maîtrisée'
                    : records.length >= 2 && (1 - accuracy) >= 0.4
                        ? 'À renforcer'
                        : 'En apprentissage';
            final priority = status == 'À renforcer' ? 0 : status == 'À découvrir' ? 1 : status == 'En apprentissage' ? 2 : 3;
            return (lesson: lesson, records: records, accuracy: accuracy, status: status, priority: priority);
          }).toList()
            ..sort((a, b) {
              final priorityOrder = a.priority.compareTo(b.priority);
              if (priorityOrder != 0) return priorityOrder;
              return a.accuracy.compareTo(b.accuracy);
            });

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: const Color(0xFFE8F5F0), borderRadius: BorderRadius.circular(18)),
                child: Column(children: [
                  const Text('Tes points d’apprentissage', style: TextStyle(color: Color(0xFF245B48))),
                  const SizedBox(height: 5),
                  Text('$xp XP', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF006A4E))),
                  Text(selectedLevel.label + (selectedLevel.index >= SchoolLevel.seconde.index ? ' • ${selectedTrack.label} • Série $selectedSeries' : '')),
                ]),
              ),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(child: _statCard('Exercices validés', '$answered/${allIds.length}', Icons.edit_note)),
                const SizedBox(width: 10),
                Expanded(child: _statCard('Exercices restants', '${allIds.length - answered}', Icons.pending_actions)),
              ]),
              const SizedBox(height: 22),
              const Text('Progression générale', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              LinearProgressIndicator(value: overall, minHeight: 10, borderRadius: BorderRadius.circular(8)),
              const SizedBox(height: 6),
              Text('${(overall * 100).round()} % des exercices validés'),
              const SizedBox(height: 20),
              const Text('Mes parcours de maîtrise',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text(
                'Progresse matière par matière. Les bonnes réponses te rapprochent de la maîtrise.',
                style: TextStyle(height: 1.35),
              ),
              const SizedBox(height: 10),
              ...subjects.map((subject) {
                final ids = exercisesBySubject[subject.id] ?? const <String>[];
                final total = ids.length;
                final mastered = ids.where((id) {
                  final latest = latestAttemptByExercise[id];
                  // Les identifiants historiques restent utilisables si
                  // aucune tentative détaillée n'est disponible.
                  return latest?.isCorrect ?? progress.correctExerciseIds.contains(id);
                }).length;
                final chapterIds = [...demoChapters, ...annualCoreChapters]
                    .where((chapter) => chapter.subjectId == subject.id)
                    .map((chapter) => chapter.id)
                    .toSet();
                final lessonIds = [...demoLessons, ...annualCoreLessons]
                    .where((lesson) => chapterIds.contains(lesson.chapterId))
                    .map((lesson) => lesson.id)
                    .toSet();
                final subjectAttempts = selectedAttempts
                    .where((attempt) => lessonIds.contains(attempt.lessonId))
                    .toList();
                final subjectCorrect = subjectAttempts.where((attempt) => attempt.isCorrect).length;
                final subjectAccuracy = subjectAttempts.isEmpty
                    ? 0
                    : (subjectCorrect / subjectAttempts.length * 100).round();
                final subjectAdvice = subjectAttempts.isEmpty
                    ? 'Commence par une courte leçon pour établir ton niveau.'
                    : subjectAttempts.length < 5
                        ? 'Bilan provisoire : réalise encore ${5 - subjectAttempts.length} tentative(s) pour affiner le conseil.'
                        : subjectAccuracy < 50
                            ? 'Priorité : reprends une leçon et refais les exercices corrigés.'
                            : subjectAccuracy < 80
                                ? 'Continue avec des exercices ciblés pour consolider.'
                                : 'Bon résultat récent : programme une révision pour retenir durablement.';
                final ratio = total == 0 ? 0.0 : mastered / total;
                final stage = ratio >= 1
                    ? 'Maîtrisé'
                    : ratio >= 0.75
                        ? 'Très bon niveau'
                        : ratio >= 0.50
                            ? 'En bonne voie'
                            : ratio >= 0.25
                                ? 'En progression'
                                : 'À découvrir';
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(13),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(subject.name,
                                  style: const TextStyle(fontWeight: FontWeight.w800)),
                            ),
                            Text(stage,
                                style: const TextStyle(
                                    color: Color(0xFF087443),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: ratio,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          total == 0
                              ? 'Les exercices de cette matière arrivent bientôt.'
                              : '$mastered bonne(s) réponse(s) sur $total exercice(s) • ${(ratio * 100).round()} %',
                          style: const TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          subjectAttempts.isEmpty
                              ? 'Aucune tentative récente dans cette matière.'
                              : 'Résultats récents : $subjectCorrect/${subjectAttempts.length} • $subjectAccuracy %',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(subjectAdvice,
                            style: const TextStyle(fontSize: 12, height: 1.3, color: Colors.black87)),
                      ],
                    ),
                  ),
                );
              }),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(children: [
                        Icon(Icons.record_voice_over_rounded, color: Color(0xFF087443)),
                        SizedBox(width: 8),
                        Expanded(child: Text('Mon professeur vocal', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
                      ]),
                      const SizedBox(height: 6),
                      const Text('Bilan de tes récitations et de tes réponses orales enregistrées sur cet appareil.'),
                      const SizedBox(height: 10),
                      Row(children: [
                        Expanded(child: _statCard('Parties maîtrisées', '$vocalMasteredTotal', Icons.check_circle_outline)),
                        const SizedBox(width: 8),
                        Expanded(child: _statCard('À retravailler', '$vocalReviewTotal', Icons.replay_circle_filled_outlined)),
                      ]),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(child: _statCard('Récitations', '$vocalAttemptTotal', Icons.record_voice_over_outlined)),
                        const SizedBox(width: 8),
                        Expanded(child: _statCard('Rappels dus', '$vocalDueTotal', Icons.event_repeat_rounded)),
                      ]),
                      const SizedBox(height: 8),
                      Text('Moyenne des mots-clés reconnus : $vocalAverage %',
                        style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF087443))),
                      const SizedBox(height: 10),
                      if (vocalLessonSummary.isEmpty)
                        const Text('Ton bilan vocal apparaîtra après tes premières séances dans « Apprendre mes cours ».')
                      else ...[
                        ...vocalLessonSummary.take(4).map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(item.lesson.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                            Text('${item.mastered} maîtrisée(s) • ${item.review} à consolider • ${item.due} rappel(s) dû(s)',
                              style: const TextStyle(fontSize: 12, color: Colors.black54)),
                            Text('${item.attempts} récitation(s) • moyenne ${item.average} %',
                              style: const TextStyle(fontSize: 11, color: Colors.black54)),
                          ]),
                        )),
                        const Text('La maîtrise vocale est suivie séparément des résultats aux exercices écrits.',
                          style: TextStyle(fontSize: 11, color: Colors.black54)),
                      ],
                    ],
                  ),
                ),
              ),
              if (trimesterMastery.isNotEmpty) ...[
                const SizedBox(height: 18),
                const Text('Mon bilan des trimestres',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text(
                  'Suis tes acquis sur l’année scolaire. Chaque bilan évolue avec tes réponses aux exercices.',
                  style: TextStyle(height: 1.35),
                ),
                const SizedBox(height: 10),
                ...trimesterMastery.map((item) {
                  final color = item.status == 'Maîtrisé'
                      ? const Color(0xFF087443)
                      : item.status == 'À renforcer'
                          ? Colors.deepOrange
                          : const Color(0xFF55708A);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 9),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Expanded(child: Text(item.label,
                                style: const TextStyle(fontWeight: FontWeight.w800))),
                            Text(item.status, style: TextStyle(
                                color: color, fontSize: 12, fontWeight: FontWeight.w800)),
                          ]),
                          const SizedBox(height: 9),
                          LinearProgressIndicator(value: item.ratio, minHeight: 8,
                              borderRadius: BorderRadius.circular(8)),
                          const SizedBox(height: 7),
                          Text(
                            '${item.masteredLessons}/${item.totalLessons} leçon(s) maîtrisée(s) • '
                            '${item.discoveredLessons} commencée(s) • '
                            '${item.chaptersToStrengthen} chapitre(s) à renforcer',
                            style: const TextStyle(fontSize: 12, color: Colors.black54),
                          ),
                          const SizedBox(height: 3),
                          Text('${(item.ratio * 100).round()} % de maîtrise confirmée',
                              style: const TextStyle(fontSize: 11, color: Colors.black54)),
                        ],
                      ),
                    ),
                  );
                }),
              ],
              const SizedBox(height: 18),
              const SizedBox(height: 18),
              const Text('Progression par chapitre',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text(
                'Retrouve les chapitres déjà commencés, les leçons consolidées et les points à retravailler.',
                style: TextStyle(height: 1.35),
              ),
              const SizedBox(height: 10),
              if (chapterMastery.isEmpty)
                const Text('Les chapitres de cette classe apparaîtront ici.')
              else
                ...chapterMastery.take(12).map((item) {
                  final color = item.status == 'Maîtrisé'
                      ? const Color(0xFF087443)
                      : item.status == 'À renforcer'
                          ? Colors.deepOrange
                          : const Color(0xFF55708A);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(13),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Expanded(child: Text(item.chapter.title,
                                style: const TextStyle(fontWeight: FontWeight.w800))),
                            Text(item.status, style: TextStyle(
                                color: color, fontSize: 12, fontWeight: FontWeight.w800)),
                          ]),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(value: item.ratio, minHeight: 7,
                              borderRadius: BorderRadius.circular(8)),
                          const SizedBox(height: 5),
                          Text(
                            '${item.discovered}/${item.total} leçon(s) commencée(s) • '
                            '${item.mastered} maîtrisée(s) • ${item.needsPractice} à renforcer',
                            style: const TextStyle(fontSize: 12, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 10),
              const Text('Bilan de compréhension par notion',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Une notion est considérée comme maîtrisée après au moins 5 tentatives récentes, avec 80 % de réussite ou plus, réparties sur au moins 2 jours différents.',
                  style: TextStyle(height: 1.35)),
              const SizedBox(height: 10),
              if (lessonMastery.isEmpty)
                const Text('Les notions de cette classe apparaîtront ici.')
              else
                ...lessonMastery.take(8).map((item) {
                  final color = item.status == 'Maîtrisée'
                      ? const Color(0xFF087443)
                      : item.status == 'À renforcer'
                          ? Colors.deepOrange
                          : const Color(0xFF55708A);
                  final ratio = item.records.isEmpty ? 0.0 : item.accuracy;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(13),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(item.lesson.title,
                                  style: const TextStyle(fontWeight: FontWeight.w800))),
                              Text(item.status,
                                  style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w800)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(value: ratio, minHeight: 7, borderRadius: BorderRadius.circular(8)),
                          const SizedBox(height: 5),
                          Text(
                            item.records.isEmpty
                                ? 'Aucune tentative pour le moment.'
                                : '${(ratio * 100).round()} % de réussite sur ${item.records.length} tentative(s) récente(s).',
                            style: const TextStyle(fontSize: 12, color: Colors.black54),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () async {
                                if (item.status == 'À découvrir') {
                                  await Navigator.of(context).push<void>(
                                    MaterialPageRoute(builder: (_) => LessonContentScreen(lesson: item.lesson)),
                                  );
                                } else {
                                  await Navigator.of(context).push<void>(
                                    MaterialPageRoute(builder: (_) => ExerciseScreen(lesson: item.lesson)),
                                  );
                                }
                                if (context.mounted) _refresh();
                              },
                              icon: Icon(item.status == 'À découvrir' ? Icons.menu_book_rounded : Icons.fitness_center_rounded),
                              label: Text(item.status == 'À découvrir' ? 'Découvrir la leçon' : item.status == 'Maîtrisée' ? 'Consolider' : 'M’entraîner'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1D6),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.local_fire_department_rounded, color: Color(0xFFE58A16), size: 32),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('$studyStreak jour(s) de suite', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(
                              studyStreak == 0
                                  ? 'Commence une petite séance aujourd’hui. Chaque effort compte.'
                                  : studyStreak == 1
                                      ? 'Belle reprise ! Reviens demain pour continuer ta série.'
                                      : 'Bravo ! Tu construis une belle habitude d’apprentissage.',
                              style: const TextStyle(height: 1.35),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Mon activité des 7 derniers jours',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      const Text('Tentatives réalisées, bonnes réponses et erreurs comprises.',
                          style: TextStyle(fontSize: 12)),
                      const SizedBox(height: 10),
                      Text('Cette semaine : ${weekAttempts.length} tentatives • $weekCorrect bonnes • $weekWrong erreurs',
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                      const SizedBox(height: 4),
                      Text('Taux de réussite : $weekAccuracy %',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF006A4E))),
                      const SizedBox(height: 12),
                      ...List.generate(activityDays.length, (index) {
                        final day = activityDays[index];
                        final weekday = const ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'][day.weekday - 1];
                        final label = day == today ? 'Aujourd’hui' : weekday;
                        final count = activityCounts[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(children: [
                            SizedBox(width: 76, child: Text(label, style: const TextStyle(fontSize: 12))),
                            Expanded(child: LinearProgressIndicator(
                              value: count / maxActivity,
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(8),
                            )),
                            const SizedBox(width: 10),
                            SizedBox(width: 24, child: Text('$count', textAlign: TextAlign.end,
                                style: const TextStyle(fontWeight: FontWeight.w600))),
                          ]),
                        );
                      }),
                      if (weekAttempts.isEmpty)
                        const Text('Ton activité apparaîtra ici après tes premières réponses cette semaine.',
                            style: TextStyle(fontSize: 12)),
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
                      Row(
                        children: [
                          const Icon(Icons.flag_rounded, color: Color(0xFF087443)),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text('Mon défi du jour',
                                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                          ),
                          Text('${activityCounts.last.clamp(0, 3)}/3',
                              style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF087443))),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text('Trois petites étapes pour faire travailler ta mémoire chaque jour.'),
                      const SizedBox(height: 14),
                      Row(
                        children: List.generate(3, (index) {
                          final completed = activityCounts.last > index;
                          final labels = ['Je commence', 'Je continue', 'Je termine'];
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(right: index == 2 ? 0 : 8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                                decoration: BoxDecoration(
                                  color: completed ? const Color(0xFFE4F4EC) : const Color(0xFFF2F5F4),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: completed ? const Color(0xFF087443) : Colors.black12,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      completed ? Icons.check_circle_rounded : Icons.circle_outlined,
                                      color: completed ? const Color(0xFF087443) : Colors.black38,
                                      size: 22,
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      labels[index],
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: completed ? const Color(0xFF087443) : Colors.black54,
                                      ),
                                    ),
                                    Text('${index + 1} essai',
                                        style: const TextStyle(fontSize: 10, color: Colors.black54)),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        activityCounts.last >= 3
                            ? 'Défi réussi ! Bravo pour tes efforts. Tu peux continuer à explorer tes leçons.'
                            : 'Chaque tentative te rapproche de ton objectif. Avance tranquillement, étape par étape.',
                        style: const TextStyle(height: 1.4),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: (activityCounts.last / 3).clamp(0.0, 1.0),
                          minHeight: 10,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5F0),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Ta mission personnalisée',
                                style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF006A4E))),
                            const SizedBox(height: 5),
                            Text(dailyMissionReason, style: const TextStyle(height: 1.35)),
                            if (dailyMissionLesson != null) ...[
                              const SizedBox(height: 5),
                              Text(dailyMissionLesson.title,
                                  style: const TextStyle(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: () async {
                                    if (dailyMissionIsNew) {
                                      await Navigator.of(context).push<void>(
                                        MaterialPageRoute(
                                          builder: (_) => LessonContentScreen(lesson: dailyMissionLesson),
                                        ),
                                      );
                                    } else {
                                      await Navigator.of(context).push<void>(
                                        MaterialPageRoute(
                                          builder: (_) => ExerciseScreen(lesson: dailyMissionLesson),
                                        ),
                                      );
                                    }
                                    if (context.mounted) _refresh();
                                  },
                                  icon: Icon(dailyMissionIsNew ? Icons.menu_book_rounded : Icons.school_rounded),
                                  label: Text(dailyMissionIsNew ? 'Ouvrir ma leçon' : 'Faire ma mission'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.psychology_alt_rounded, color: Color(0xFF006A4E), size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Mon conseil personnalisé',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text(learnerAdvice.title,
                                style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF006A4E))),
                            const SizedBox(height: 4),
                            Text(learnerAdvice.message),
                            if (learnerAdvice.strategySteps.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Text(learnerAdvice.strategyTitle,
                                  style: const TextStyle(fontWeight: FontWeight.w800)),
                              const SizedBox(height: 6),
                              ...learnerAdvice.strategySteps.asMap().entries.map((entry) => Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      radius: 11,
                                      backgroundColor: const Color(0xFFE8F5F0),
                                      child: Text('${entry.key + 1}',
                                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF006A4E))),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(entry.value, style: const TextStyle(height: 1.35))),
                                  ],
                                ),
                              )),
                            ],
                            if (learnerAdvice.lessonId != null &&
                                selectedLessons.any((lesson) => lesson.id == learnerAdvice.lessonId)) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Leçon à revoir : ${selectedLessons.firstWhere((lesson) => lesson.id == learnerAdvice.lessonId).title}',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    final lesson = selectedLessons.firstWhere(
                                      (item) => item.id == learnerAdvice.lessonId,
                                    );
                                    await Navigator.of(context).push<void>(
                                      MaterialPageRoute(
                                        builder: (_) => LessonContentScreen(lesson: lesson),
                                      ),
                                    );
                                    if (context.mounted) _refresh();
                                  },
                                  icon: const Icon(Icons.menu_book_rounded),
                                  label: const Text('Reprendre cette leçon'),
                                ),
                              ),
                            ],
                            const SizedBox(height: 6),
                            const Text('Ce conseil se base sur tes réponses récentes dans cette classe et ces matières.',
                                style: TextStyle(fontSize: 11, color: Colors.black54)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (adaptiveLesson != null) ...[
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(children: [
                          Icon(Icons.psychology_alt_rounded, color: Color(0xFF087443)),
                          SizedBox(width: 8),
                          Expanded(child: Text('Ma prochaine étape', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
                        ]),
                        const SizedBox(height: 8),
                        Text(
                          adaptiveLessonIsWeak
                              ? 'Renforcement ciblé : plusieurs réponses récentes montrent que cette notion mérite un nouvel entraînement.'
                              : adaptiveLessonIsNew
                                  ? 'Découverte : commence cette notion progressivement, avec des explications et des exercices guidés.'
                                  : adaptiveLessonIsStrong
                                      ? 'Défi : tes cinq dernières réponses montrent de bons acquis. Essaie maintenant de les mobiliser dans un nouvel entraînement.'
                                      : 'Consolidation : poursuis les exercices pour confirmer tes acquis et progresser régulièrement.',
                        ),
                        const SizedBox(height: 6),
                        Text(adaptiveLesson.title, style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF006A4E))),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () async {
                              await Navigator.of(context).push<void>(
                                MaterialPageRoute(
                                  builder: (_) => ExerciseScreen(lesson: adaptiveLesson),
                                ),
                              );
                              if (context.mounted) _refresh();
                            },
                            icon: const Icon(Icons.fitness_center_rounded),
                            label: Text(
                              adaptiveLessonIsWeak
                                  ? 'Renforcer cette notion'
                                  : adaptiveLessonIsNew
                                      ? 'Découvrir cette notion'
                                      : adaptiveLessonIsStrong
                                          ? 'Relever le défi'
                                          : 'Consolider mes acquis',
                            ),
                          ),
                        ),
                        if (adaptiveLessonIsWeak &&
                            adaptiveRemediationExerciseIds.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                await Navigator.of(context).push<void>(
                                  MaterialPageRoute(
                                    builder: (_) => ExerciseScreen(
                                      lesson: adaptiveLesson,
                                      focusExerciseIds: adaptiveRemediationExerciseIds,
                                      isRemediation: true,
                                    ),
                                  ),
                                );
                                if (context.mounted) _refresh();
                              },
                              icon: const Icon(Icons.track_changes_rounded),
                              label: const Text('Faire une reprise ciblée de mes erreurs'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 22),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Icon(Icons.auto_awesome_rounded, color: Color(0xFF087443)),
                        const SizedBox(width: 8),
                        const Expanded(child: Text('Révisions intelligentes', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
                        Chip(label: Text('${dueReviewIds.length} à revoir')),
                      ]),
                      const SizedBox(height: 6),
                      const Text('ProfTogo te repropose les notions au bon moment : rapidement après une difficulté, puis à intervalles plus espacés lorsque tu réussis.'),
                      if (dueReviewIds.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Builder(builder: (context) {
                          final exerciseMap = <String, Exercise>{for (final item in [...demoExercises, ...annualCoreExercises]) item.id: item};
                          final dueExercises = dueReviewIds.map((id) => exerciseMap[id]).whereType<Exercise>().toList();
                          final dueExercise = dueExercises.isEmpty ? null : dueExercises.first;
                          final matchingLessons = dueExercise == null ? <Lesson>[] : [...demoLessons, ...annualCoreLessons].where((item) => item.id == dueExercise.lessonId).toList();
                          final lesson = matchingLessons.isEmpty ? null : matchingLessons.first;
                          if (dueExercise == null || lesson == null) return const SizedBox.shrink();
                          return SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () async {
                                await Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => ExerciseScreen(lesson: lesson, reviewExerciseId: dueExercise.id)));
                                if (context.mounted) _refresh();
                              },
                              icon: const Icon(Icons.replay_circle_filled_rounded),
                              label: const Text('Commencer ma révision'),
                            ),
                          );
                        }),
                      ] else ...[
                        const SizedBox(height: 8),
                        const Text('Aucune révision urgente. Continue tes nouvelles leçons : ProfTogo te proposera les rappels lorsqu’ils seront utiles.', style: TextStyle(color: Color(0xFF087443), fontWeight: FontWeight.w600)),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(children: [
                        Icon(Icons.calendar_month_rounded, color: Color(0xFF087443)),
                        SizedBox(width: 8),
                        Expanded(child: Text('Mon calendrier de mémorisation',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
                      ]),
                      const SizedBox(height: 6),
                      const Text('Après tes réussites, PROFTOGO programme des rappels pour t’aider à garder les notions en mémoire.'),
                      const SizedBox(height: 12),
                      Row(children: [
                        _reviewDateTile('Demain', upcomingReviewCounts[1] ?? 0),
                        const SizedBox(width: 6),
                        _reviewDateTile('3 jours', upcomingReviewCounts[3] ?? 0),
                        const SizedBox(width: 6),
                        _reviewDateTile('7 jours', upcomingReviewCounts[7] ?? 0),
                        const SizedBox(width: 6),
                        _reviewDateTile('30 jours', upcomingReviewCounts[30] ?? 0),
                      ]),
                      const SizedBox(height: 8),
                      const Text('Les révisions déjà arrivées à échéance apparaissent dans « Révisions intelligentes ». ',
                          style: TextStyle(fontSize: 11, color: Colors.black54)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: Text('Mes erreurs à revoir',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  Chip(label: Text('${reviewIds.where((id) => [...demoExercises, ...annualCoreExercises].any((e) => e.id == id && allIds.contains(e.id))).length + bonusReviewQuestions.length}')),
                ],
              ),
              const SizedBox(height: 8),
              ...[...demoExercises, ...annualCoreExercises].where((e) => reviewIds.contains(e.id) && allIds.contains(e.id)).map((exercise) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('À retravailler', style: TextStyle(fontWeight: FontWeight.w800, color: Colors.deepOrange)),
                      const SizedBox(height: 6),
                      Text(exercise.question, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.35)),
                      const SizedBox(height: 8),
                      Text('Bonne réponse : ${exercise.options[exercise.correctIndex]}'),
                      const SizedBox(height: 6),
                      Text('Explication : ${exercise.explanation}', style: const TextStyle(height: 1.4)),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () async {
                            final matchingLessons = [...demoLessons, ...annualCoreLessons]
                                .where((lesson) => lesson.id == exercise.lessonId);
                            if (matchingLessons.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('La leçon liée à cet exercice est momentanément indisponible.'),
                                ),
                              );
                              return;
                            }
                            await Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (_) => ExerciseScreen(
                                  lesson: matchingLessons.first,
                                  reviewExerciseId: exercise.id,
                                ),
                              ),
                            );
                            if (context.mounted) _refresh();
                          },
                          icon: const Icon(Icons.replay_rounded),
                          label: const Text('Retravailler cette question'),
                        ),
                      ),
                    ],
                  ),
                ),
              )),
              ...bonusReviewQuestions.map((entry) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Cours bonus • À retravailler',
                          style: TextStyle(fontWeight: FontWeight.w800, color: Colors.deepOrange)),
                      const SizedBox(height: 6),
                      Text(entry.key.title,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      Text(entry.value.prompt, style: const TextStyle(height: 1.35)),
                      const SizedBox(height: 8),
                      Text('Bonne réponse : ${entry.value.choices[entry.value.correctIndex]}'),
                      const SizedBox(height: 6),
                      Text('Explication : ${entry.value.explanation}',
                          style: const TextStyle(height: 1.4)),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () async {
                            await Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (_) => SupplementalCurriculumScreen(
                                  initialLessonId: entry.key.id,
                                ),
                              ),
                            );
                            if (context.mounted) _refresh();
                          },
                          icon: const Icon(Icons.replay_rounded),
                          label: const Text('Ouvrir cette leçon bonus'),
                        ),
                      ),
                    ],
                  ),
                ),
              )),
              if (![...demoExercises, ...annualCoreExercises].any((e) => reviewIds.contains(e.id) && allIds.contains(e.id)) &&
                  bonusReviewQuestions.isEmpty)
                const Text('Aucune erreur à revoir pour ce niveau. Continue à t’entraîner !'),
              const SizedBox(height: 24),
              const Text('Résultats des évaluations', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: _statCard('Moyenne', history.isEmpty ? '—' : '${average.toStringAsFixed(1)}/20', Icons.functions)),
                const SizedBox(width: 10),
                Expanded(child: _statCard('Meilleure note', history.isEmpty ? '—' : '$best/20', Icons.emoji_events_outlined)),
              ]),
              const SizedBox(height: 10),
              Text('${history.length} évaluation(s) effectuée(s) en ${selectedLevel.label}.'),
              const SizedBox(height: 12),
              if (history.isEmpty)
                const Text('Tes notes apparaîtront ici après tes premières évaluations.')
              else
                ...history.take(5).map((record) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.assignment_turned_in_outlined, color: Color(0xFF006A4E)),
                  title: Text('${record.subjectName} : ${record.score}/20'),
                  subtitle: Text('${record.chapterTitle.isEmpty ? 'Toute la matière' : record.chapterTitle} • ${record.correct}/${record.total} bonnes réponses • ${record.date.day.toString().padLeft(2, '0')}/${record.date.month.toString().padLeft(2, '0')}/${record.date.year}'),
                  trailing: Icon(record.score >= 10 ? Icons.check_circle : Icons.trending_up,
                    color: record.score >= 10 ? Colors.green : Colors.orange),
                )),
              const SizedBox(height: 24),
              const Text('Bilan des compétences par matière',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text(
                'ProfTogo distingue les notions découvertes, maîtrisées et celles qui demandent encore un entraînement.',
                style: TextStyle(height: 1.35),
              ),
              const SizedBox(height: 10),
              if (subjectLearningSummary.isEmpty)
                const Text('Aucune matière disponible pour ce niveau.')
              else
                ...subjectLearningSummary.map((item) {
                  final color = item.status == 'Maîtrisée'
                      ? const Color(0xFF087443)
                      : item.status == 'À renforcer'
                          ? Colors.deepOrange
                          : const Color(0xFF55708A);
                  final ids = exercisesBySubject[item.subject.id] ?? const <String>[];
                  final done = ids.where(progress.answeredExerciseIds.contains).length;
                  final exerciseRatio = ids.isEmpty ? 0.0 : done / ids.length;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Expanded(child: Text(item.subject.name,
                                style: const TextStyle(fontWeight: FontWeight.w800))),
                            Text(item.status, style: TextStyle(
                                color: color, fontSize: 12, fontWeight: FontWeight.w800)),
                          ]),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(value: exerciseRatio, minHeight: 8,
                              borderRadius: BorderRadius.circular(8)),
                          const SizedBox(height: 6),
                          Text('$done/${ids.length} exercice(s) abordé(s) • '
                              '${item.studiedLessons}/${item.totalLessons} leçon(s) commencée(s)',
                              style: const TextStyle(fontSize: 12, color: Colors.black54)),
                          const SizedBox(height: 4),
                          Text('${item.masteredLessons} maîtrisée(s) • '
                              '${item.weakLessons} à renforcer • '
                              '${item.accuracy == 0 && item.attempts == 0 ? 'aucune réponse' : '${(item.accuracy * 100).round()} % de réussite récente'}',
                              style: const TextStyle(fontSize: 12, color: Colors.black54)),
                        ],
                      ),
                    ),
                  );
                }),
              if (bonusIds.isNotEmpty) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Expanded(
                          child: Text('Cours bonus',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                        ),
                        Text('$bonusAnswered/${bonusIds.length}'),
                      ]),
                      const SizedBox(height: 7),
                      LinearProgressIndicator(
                        value: bonusIds.isEmpty ? 0 : bonusAnswered / bonusIds.length,
                        minHeight: 9,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${(bonusAnswered / bonusIds.length * 100).round()} %',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Text(
                'Sans compte connecté, la progression et les notes restent sur cet appareil. Avec un compte et une connexion disponible, elles peuvent être synchronisées avec Firestore.',
                style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _reviewDateTile(String label, int count) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5F0),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(children: [
        Text('$count', style: const TextStyle(
          fontSize: 19, fontWeight: FontWeight.bold, color: Color(0xFF006A4E))),
        const SizedBox(height: 3),
        Text(label, textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
      ]),
    ),
  );

  Widget _statCard(String label, String value, IconData icon) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: const Color(0xFFF2F5F4), borderRadius: BorderRadius.circular(14)),
    child: Column(children: [
      Icon(icon, color: const Color(0xFF006A4E)),
      const SizedBox(height: 6),
      Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
      Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
    ]),
  );
}
