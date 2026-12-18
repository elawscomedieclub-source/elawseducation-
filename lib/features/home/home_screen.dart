import 'dart:async';
import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/progress_service.dart';
import '../../core/learner_adaptation_service.dart';
import '../lesson/exercise_screen.dart';
import '../../core/school_level_provider.dart';
import '../../data/models/models.dart';
import '../../data/sample/sample_data.dart';
import '../../data/sample/supplemental_curriculum.dart';
import '../../data/sample/annual_core_catalog.dart';
import '../../shared/widgets/menu_button.dart';
import '../subjects/subject_detail_screen.dart';
import '../lesson/supplemental_curriculum_screen.dart';
import '../lesson/lesson_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late Future<ProgressSnapshot> _progressFuture;
  late Future<List<ExerciseAttemptRecord>> _attemptHistoryFuture;
  late Future<Map<String, int>> _learningBarrierFuture;
  late Future<String?> _lastLessonFuture;
  late Future<int> _studyDaysFuture;
  late Future<Set<String>> _reviewFuture;
  late final StreamSubscription<User?> _authSubscription;

  @override
  void initState() {
    super.initState();
    _progressFuture = ProgressService.load();
    _attemptHistoryFuture = ProgressService.loadAttemptHistory();
    _learningBarrierFuture = ProgressService.loadLearningBarrierCounts();
    _lastLessonFuture = ProgressService.loadLastLesson();
    _studyDaysFuture = ProgressService.loadStudyDayCount();
    _reviewFuture = ProgressService.loadReviewExerciseIds();
    // L'écran reste monté dans l'IndexedStack : recharger les données dès
    // qu'un élève se connecte ou se déconnecte sur cet appareil.
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((_) {
      if (!mounted) return;
      setState(() {
        _progressFuture = ProgressService.load();
        _attemptHistoryFuture = ProgressService.loadAttemptHistory();
        _learningBarrierFuture = ProgressService.loadLearningBarrierCounts();
        _lastLessonFuture = ProgressService.loadLastLesson();
        _studyDaysFuture = ProgressService.loadStudyDayCount();
        _reviewFuture = ProgressService.loadReviewExerciseIds();
      });
    });
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  void _refreshProgress() {
    setState(() {
      _progressFuture = ProgressService.load();
      _attemptHistoryFuture = ProgressService.loadAttemptHistory();
      _learningBarrierFuture = ProgressService.loadLearningBarrierCounts();
      _lastLessonFuture = ProgressService.loadLastLesson();
      _studyDaysFuture = ProgressService.loadStudyDayCount();
      _reviewFuture = ProgressService.loadReviewExerciseIds();
    });
  }

  @override
  Widget build(BuildContext context) {
    final level = ref.watch(schoolLevelProvider);
    final childMode = level.index <= SchoolLevel.cm2.index;
    final track = ref.watch(schoolTrackProvider);
    final series = ref.watch(schoolSeriesProvider);
    final subjectsById = <String, Subject>{
      for (final subject in demoSubjects.where((item) => subjectMatchesPath(item, level, track, series)))
        subject.id: subject,
      for (final subject in annualCoreSubjects.where((item) => subjectMatchesPath(item, level, track, series)))
        subject.id: subject,
    };
    final subjects = subjectsById.values.toList();
    final chapterIds = [...demoChapters, ...annualCoreChapters]
        .where((chapter) => subjects.any((subject) => subject.id == chapter.subjectId))
        .map((chapter) => chapter.id).toSet();
    final lessonIds = [...demoLessons, ...annualCoreLessons]
        .where((lesson) => chapterIds.contains(lesson.chapterId))
        .map((lesson) => lesson.id).toSet();
    final exerciseIds = {
      ...[...demoExercises, ...annualCoreExercises]
          .where((exercise) => lessonIds.contains(exercise.lessonId))
          .map((exercise) => exercise.id),
      ...supplementalLessons
          .where((lesson) => lesson.level == level)
          .expand((lesson) => lesson.questions)
          .map((question) => question.id),
    };
    final trackLabel = level.index >= SchoolLevel.seconde.index
        ? ' • ${track.label} • Série $series'
        : '';

    // Réinitialise les instantanés visuels lors d'un changement de compte.
    final currentUid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';

    return Scaffold(
      appBar: AppBar(
        leading: const ProfTogoMenuButton(),
        title: const Text('PROFTOGO', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: .7)),
        actions: [
          IconButton(
            tooltip: 'Actualiser ma progression',
            onPressed: _refreshProgress,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: FutureBuilder<ProgressSnapshot>(
        key: ValueKey('home-progress-$currentUid'),
        future: _progressFuture,
        builder: (context, snapshot) {
          final progress = snapshot.data;
          final validated = progress == null
              ? 0
              : exerciseIds.where(progress.correctExerciseIds.contains).length;
          final percent = exerciseIds.isEmpty
              ? 0
              : (validated / exerciseIds.length * 100).round();

          return RefreshIndicator(
            onRefresh: () async => _refreshProgress(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                _WelcomePanel(
                  levelLabel: '${level.label}$trackLabel',
                  onRefresh: _refreshProgress,
                ),
                const SizedBox(height: 12),
                FutureBuilder<int>(
                  key: ValueKey('home-study-days-$currentUid'),
                  future: _studyDaysFuture,
                  builder: (context, studySnapshot) => _DailyMissionCard(
                    childMode: childMode,
                    activeDays: studySnapshot.data ?? 0,
                    onStart: () {
                      if (subjects.isNotEmpty) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SubjectDetailScreen(subject: subjects.first),
                          ),
                        ).then((_) {
                          if (mounted) _refreshProgress();
                        });
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SupplementalCurriculumScreen(),
                          ),
                        ).then((_) {
                          if (mounted) _refreshProgress();
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<ExerciseAttemptRecord>>(
                  key: ValueKey('home-weekly-activity-$currentUid'),
                  future: _attemptHistoryFuture,
                  builder: (context, activitySnapshot) => _WeeklyLearningCard(
                    records: activitySnapshot.data ?? const <ExerciseAttemptRecord>[],
                    childMode: childMode,
                    isLoading: activitySnapshot.connectionState == ConnectionState.waiting,
                  ),
                ),
                const SizedBox(height: 12),
                FutureBuilder<String?>(
                  key: ValueKey('home-last-lesson-$currentUid'),
                  future: _lastLessonFuture,
                  builder: (context, lastSnapshot) {
                    final lastId = lastSnapshot.data;
                    if (lastId == null) return const SizedBox.shrink();
                    final matchingLessons = [...demoLessons, ...annualCoreLessons].where((item) => item.id == lastId);
                    if (matchingLessons.isEmpty) return const SizedBox.shrink();
                    final lastLesson = matchingLessons.first;
                    final matchingChapters = [...demoChapters, ...annualCoreChapters].where((item) => item.id == lastLesson.chapterId);
                    if (matchingChapters.isEmpty) return const SizedBox.shrink();
                    final lastChapter = matchingChapters.first;
                    final matchingSubjects = [...demoSubjects, ...annualCoreSubjects].where((item) => item.id == lastChapter.subjectId);
                    if (matchingSubjects.isEmpty ||
                        !subjectMatchesPath(matchingSubjects.first, level, track, series)) {
                      return const SizedBox.shrink();
                    }
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.history_rounded)),
                        title: const Text('Reprendre ma dernière leçon',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text(lastLesson.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                        trailing: const Icon(Icons.play_arrow_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LessonContentScreen(lesson: lastLesson),
                          ),
                        ).then((_) {
                          if (mounted) _refreshProgress();
                        }),
                      ),
                    );
                  },
                ),
                FutureBuilder<Set<String>>(
                  key: ValueKey('home-review-$currentUid'),
                  future: _reviewFuture,
                  builder: (context, reviewSnapshot) {
                    final pending = reviewSnapshot.data ?? <String>{};
                    final reviewExercises = [...demoExercises, ...annualCoreExercises]
                        .where((exercise) =>
                            pending.contains(exercise.id) &&
                            exerciseIds.contains(exercise.id))
                        .toList();
                    final nextExercise =
                        reviewExercises.isEmpty ? null : reviewExercises.first;
                    final matchingLessons = nextExercise == null
                        ? <Lesson>[]
                        : [...demoLessons, ...annualCoreLessons]
                            .where((lesson) => lesson.id == nextExercise.lessonId)
                            .toList();
                    // Les erreurs des cours bonus utilisent la même liste de
                    // révision que les exercices du programme principal.
                    final reviewSupplementalLessons = supplementalLessons
                        .where((lesson) =>
                            lesson.level == level &&
                            lesson.questions.any((question) => pending.contains(question.id)))
                        .toList();
                    final nextSupplementalLesson = reviewSupplementalLessons.isEmpty
                        ? null
                        : reviewSupplementalLessons.first;
                    final supplementalReviewCount = reviewSupplementalLessons
                        .fold<int>(0, (count, lesson) => count +
                            lesson.questions.where((question) => pending.contains(question.id)).length);
                    final reviewCount = reviewExercises.length + supplementalReviewCount;
                    final canReview =
                        (nextExercise != null && matchingLessons.isNotEmpty) ||
                        nextSupplementalLesson != null;
                    final hasStarted = progress != null &&
                        progress.answeredExerciseIds.any(exerciseIds.contains);
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                                  child: Icon(Icons.support_agent_rounded,
                                      color: Theme.of(context).colorScheme.onSecondaryContainer),
                                ),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Text('Mon accompagnement',
                                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                                ),
                                if (canReview)
                                  Chip(label: Text('$reviewCount à revoir')),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              reviewSnapshot.connectionState == ConnectionState.waiting
                                  ? 'Je prépare ta prochaine étape…'
                                  : reviewSnapshot.hasError
                                      ? 'Ta liste de révision est momentanément indisponible. Tu peux continuer tes cours.'
                                      : canReview
                                          ? (childMode
                                              ? 'Ce n’est pas grave de se tromper. Reprenons une question tranquillement, avec son explication.'
                                              : 'Une question mérite encore un peu de pratique. Revois-la, comprends la correction, puis réessaie.')
                                          : hasStarted
                                              ? 'Bravo pour tes efforts. Aucune erreur à reprendre pour le moment. Continue avec une petite leçon et avance à ton rythme.'
                                              : (childMode
                                                  ? 'Nous allons avancer doucement, étape par étape. Commence par une petite leçon et essaie les questions.'
                                                  : 'Commençons par une leçon et quelques exercices. Tes réponses nous aideront à repérer ce qu’il faudra retravailler.'),
                              style: const TextStyle(height: 1.4),
                            ),
                            if (canReview) ...[
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: () {
                                    final Widget reviewScreen =
                                        nextExercise != null && matchingLessons.isNotEmpty
                                            ? ExerciseScreen(
                                                lesson: matchingLessons.first,
                                                reviewExerciseId: nextExercise.id,
                                              )
                                            : SupplementalCurriculumScreen(
                                                initialLessonId: nextSupplementalLesson!.id,
                                              );
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => reviewScreen),
                                    ).then((_) {
                                      if (mounted) _refreshProgress();
                                    });
                                  },
                                  icon: const Icon(Icons.replay_rounded),
                                  label: const Text('Retravailler une question'),
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size.fromHeight(48),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                              child: Icon(Icons.rocket_launch_rounded,
                                  color: Theme.of(context).colorScheme.onPrimaryContainer),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text('Ton prochain petit pas',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          childMode
                              ? 'Découvre une matière, écoute une explication et réponds à quelques questions. Tu peux avancer à ton rythme.'
                              : 'Commence simplement : une leçon, un exemple compris, puis quelques exercices. Chaque petite séance compte.',
                          style: const TextStyle(height: 1.4),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () {
                              if (subjects.isNotEmpty) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => SubjectDetailScreen(subject: subjects.first),
                                  ),
                                ).then((_) {
                                  if (mounted) _refreshProgress();
                                });
                              } else {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const SupplementalCurriculumScreen(),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: const Text('Commencer à apprendre'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                              textStyle: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                if (!childMode) Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.stars_rounded,
                        value: progress == null ? '—' : '${progress.xp}',
                        label: 'Points XP',
                        tint: const Color(0xFFFFF4CC),
                        iconColor: const Color(0xFF946500),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.check_circle_rounded,
                        value: '$validated',
                        label: 'Exercices réussis',
                        tint: const Color(0xFFE5F4EC),
                        iconColor: const Color(0xFF087443),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.menu_book_rounded,
                        value: '${subjects.length}',
                        label: 'Matières',
                        tint: const Color(0xFFEAF1FF),
                        iconColor: const Color(0xFF3159A5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (!childMode) Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text('Mon objectif de progression',
                                  style: TextStyle(fontWeight: FontWeight.w800)),
                            ),
                            Text('$percent %',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                )),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            value: snapshot.connectionState == ConnectionState.waiting
                                ? null
                                : (exerciseIds.isEmpty ? 0 : validated / exerciseIds.length),
                            minHeight: 10,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          snapshot.connectionState == ConnectionState.waiting
                              ? 'Chargement de tes résultats…'
                              : snapshot.hasError
                                  ? 'Ta progression est momentanément indisponible. Tu peux continuer à apprendre.'
                                  : exerciseIds.isEmpty
                                      ? 'Les exercices de cette classe seront bientôt enrichis.'
                                      : '$validated exercice(s) réussi(s) sur ${exerciseIds.length}. Continue régulièrement !',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                if (childMode) Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        const Icon(Icons.face_rounded, size: 42),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Bienvenue ! Choisis une matière. Tu peux écouter les questions dans les exercices.',
                            style: TextStyle(fontSize: 18, height: 1.35, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onPrimaryContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(childMode ? 'Choisis ta matière' : 'Tes matières',
                          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                    ),
                    Text('${subjects.length} disponibles',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  childMode ? 'Touche une grande carte pour commencer.' : 'Choisis une matière pour ouvrir ses chapitres, ses leçons et ses exercices.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 12),
                if (subjects.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(Icons.auto_stories_rounded,
                              size: 42, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(height: 10),
                          Text('Programme en préparation',
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 6),
                          Text(
                            'Les ressources de ${level.label} seront ajoutées et vérifiées progressivement.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...subjects.map((subject) {
                    final subjectChapterIds = [...demoChapters, ...annualCoreChapters]
                        .where((chapter) => chapter.subjectId == subject.id)
                        .map((chapter) => chapter.id)
                        .toSet();
                    final subjectLessonsById = {
                      for (final lesson in [...demoLessons, ...annualCoreLessons]
                          .where((item) => subjectChapterIds.contains(item.chapterId)))
                        lesson.id: lesson,
                    };
                    final subjectLessons = subjectLessonsById.values.toList();
                    final subjectLessonIds = subjectLessonsById.keys.toSet();
                    final subjectExercisesById = {
                      for (final exercise in [...demoExercises, ...annualCoreExercises]
                          .where((item) => subjectLessonIds.contains(item.lessonId)))
                        exercise.id: exercise,
                    };
                    final subjectExercises = subjectExercisesById.values.toList();
                    final done = progress == null
                        ? 0
                        : subjectExercises
                            .where((exercise) => progress.correctExerciseIds.contains(exercise.id))
                            .length;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _SubjectCard(
                        subject: subject,
                        chapterCount: subjectChapterIds.length,
                        lessonCount: subjectLessons.length,
                        exerciseCount: subjectExercises.length,
                        completedCount: done,
                        childMode: childMode,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SubjectDetailScreen(subject: subject),
                          ),
                        ).then((_) {
                          if (mounted) _refreshProgress();
                        }),
                      ),
                    );
                  }),
                const SizedBox(height: 12),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: childMode ? 12 : 6),
                    leading: CircleAvatar(radius: childMode ? 27 : 22, child: const Icon(Icons.auto_stories_rounded)),
                    title: Text(childMode ? 'Mes leçons bonus' : 'Cours bonus et révisions', style: TextStyle(fontWeight: FontWeight.w800, fontSize: childMode ? 19 : 16)),
                    subtitle: Text(childMode ? 'Petites leçons, écoute et exercices faciles.' : 'Leçons et exercices supplémentaires pour ta classe.'),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 17),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SupplementalCurriculumScreen())),
                  ),
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<ExerciseAttemptRecord>>(
                  future: _attemptHistoryFuture,
                  builder: (context, historySnapshot) {
                    final titles = <String, String>{
                      for (final lesson in [...demoLessons, ...annualCoreLessons])
                        lesson.id: lesson.title,
                      for (final lesson in supplementalLessons)
                        lesson.id: lesson.title,
                    };
                    return FutureBuilder<Map<String, int>>(
                      future: _learningBarrierFuture,
                      builder: (context, barrierSnapshot) {
                        final advice = LearnerAdaptationService.buildAdvice(
                          historySnapshot.data ?? const <ExerciseAttemptRecord>[],
                          lessonTitles: titles,
                          learningBarrierCounts:
                              barrierSnapshot.data ?? const <String, int>{},
                        );
                        final colors = Theme.of(context).colorScheme;
                        return Card(
                          color: colors.primaryContainer,
                          child: ListTile(
                            leading: Icon(Icons.lightbulb_outline_rounded,
                                color: colors.onPrimaryContainer),
                            title: Text(advice.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: colors.onPrimaryContainer,
                                )),
                            subtitle: Text(
                              advice.message,
                              style: TextStyle(
                                color: colors.onPrimaryContainer,
                                height: 1.35,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _WeeklyLearningCard extends StatelessWidget {
  final List<ExerciseAttemptRecord> records;
  final bool childMode;
  final bool isLoading;

  const _WeeklyLearningCard({
    required this.records,
    required this.childMode,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final daily = List<int>.filled(7, 0);
    final correct = List<int>.filled(7, 0);
    for (final record in records) {
      final localDate = record.timestamp.toLocal();
      final day = DateTime(localDate.year, localDate.month, localDate.day);
      final index = day.difference(monday).inDays;
      if (index >= 0 && index < 7) {
        daily[index]++;
        if (record.isCorrect) correct[index]++;
      }
    }
    final total = daily.fold<int>(0, (sum, value) => sum + value);
    final successes = correct.fold<int>(0, (sum, value) => sum + value);
    final activeDays = daily.where((count) => count > 0).length;
    const labels = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.tertiaryContainer,
                  child: Icon(Icons.insights_rounded, color: colors.onTertiaryContainer),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(childMode ? 'Mes progrès de la semaine' : 'Mon bilan de la semaine',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
                Text('$activeDays/7 jours actifs', style: TextStyle(color: colors.primary, fontWeight: FontWeight.w800, fontSize: 11)),
              ],
            ),
            const SizedBox(height: 16),
            if (isLoading) const LinearProgressIndicator() else Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final height = daily[index] == 0 ? 5.0 : (12.0 + daily[index] * 9).clamp(12.0, 54.0).toDouble();
                final isToday = index == now.weekday - 1;
                return Expanded(child: Column(children: [
                  Text('${daily[index]}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: colors.onSurfaceVariant)),
                  const SizedBox(height: 5),
                  Container(height: height, width: 17, decoration: BoxDecoration(
                    color: daily[index] == 0 ? colors.surfaceContainerHighest : colors.primary,
                    borderRadius: BorderRadius.circular(8))),
                  const SizedBox(height: 6),
                  Text(labels[index], style: TextStyle(fontSize: 11, fontWeight: isToday ? FontWeight.w900 : FontWeight.w500, color: isToday ? colors.primary : colors.onSurfaceVariant)),
                ]));
              }),
            ),
            const SizedBox(height: 12),
            Text(isLoading ? 'Je prépare ton bilan…' : total == 0
              ? (childMode ? 'Ta semaine commence ici. Essaie une petite question pour voir tes progrès apparaître !' : 'Aucune réponse enregistrée cette semaine. Une courte séance suffit pour commencer ton bilan.')
              : total < 5
                ? (childMode ? 'Bravo pour tes essais ! Continue doucement : quelques questions de plus rendront ton bilan plus précis.' : 'Tu as commencé. Avec au moins cinq réponses, ton bilan de réussite sera plus représentatif.')
                : childMode
                  ? 'Tu as réussi $successes question${successes > 1 ? 's' : ''} cette semaine. Chaque effort t’aide à mieux comprendre !'
                  : '$successes bonne${successes > 1 ? 's' : ''} réponse${successes > 1 ? 's' : ''} sur $total cette semaine (${(successes * 100 / total).round()} %). Tu as pratiqué $activeDays jour${activeDays > 1 ? 's' : ''}.',
              style: const TextStyle(height: 1.4)),
          ],
        ),
      ),
    );
  }
}
class _DailyMissionCard extends StatelessWidget {
  final bool childMode;
  final int activeDays;
  final VoidCallback onStart;

  const _DailyMissionCard({
    required this.childMode,
    required this.activeDays,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    const dayNames = [
      'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi', 'dimanche'
    ];
    const childMissions = [
      ('Je découvre une idée !', 'Observe un exemple, écoute bien et trouve une chose nouvelle à retenir.'),
      ('Je deviens professeur !', 'Explique avec tes mots une idée que tu viens de comprendre.'),
      ('Je relève un défi !', 'Essaie trois questions et prends le temps de comprendre chaque réponse.'),
      ('Mon erreur devient une force !', 'Reprends une question difficile et découvre pourquoi la correction est juste.'),
      ('Je relie l’école à la vie !', 'Trouve un exemple de ta leçon dans la maison, la rue ou la nature.'),
      ('Je m’entraîne avec courage !', 'Refais quelques exercices sans te presser. Chaque essai te fait progresser.'),
      ('Je célèbre mes progrès !', 'Raconte ce que tu as appris cette semaine et choisis une notion à revoir.'),
    ];
    const olderMissions = [
      ('Découvrir une notion', 'Lis une explication et identifie l’idée essentielle à retenir.'),
      ('Expliquer pour comprendre', 'Reformule la notion sans regarder le cours, avec tes propres mots.'),
      ('Tester ses acquis', 'Résous trois questions et vérifie précisément tes raisonnements.'),
      ('Transformer une erreur en progrès', 'Reprends une réponse incorrecte et comprends l’étape qui t’a manqué.'),
      ('Appliquer au quotidien', 'Relie une notion étudiée à une situation concrète de la vie courante.'),
      ('Consolider ses acquis', 'Fais une courte série d’exercices en autonomie, puis vérifie tes réponses.'),
      ('Faire le bilan', 'Résume trois choses apprises et choisis un point à renforcer la semaine prochaine.'),
    ];
    final weekday = DateTime.now().weekday;
    final day = dayNames[weekday - 1];
    final mission = (childMode ? childMissions : olderMissions)[weekday - 1];
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF173B72), Color(0xFF34266D), Color(0xFF542D78)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x222E2A79), blurRadius: 18, offset: Offset(0, 8)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.bolt_rounded, color: Color(0xFFFFDF75), size: 22),
                const SizedBox(width: 7),
                const Expanded(
                  child: Text('TA MISSION DU JOUR',
                      style: TextStyle(color: Color(0xFFFFE9A8),
                          fontWeight: FontWeight.w900, letterSpacing: 1.1, fontSize: 11)),
                ),
                Text(day.toUpperCase(),
                    style: const TextStyle(color: Colors.white70,
                        fontWeight: FontWeight.w800, fontSize: 10)),
              ],
            ),
            const SizedBox(height: 9),
            Text(
              mission.$1,
              style: const TextStyle(color: Colors.white, fontSize: 18,
                  height: 1.25, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 7),
            Text(
              mission.$2,
              style: const TextStyle(color: Color(0xFFE2E1FF), fontSize: 12, height: 1.45),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.calendar_month_rounded,
                    color: Color(0xFFFFE28A), size: 17),
                const SizedBox(width: 7),
                Text(
                  '$activeDays jour${activeDays > 1 ? 's' : ''} d’apprentissage',
                  style: const TextStyle(
                    color: Color(0xFFFFE9A8),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                const Text('Chaque petit pas compte !',
                    style: TextStyle(color: Colors.white70, fontSize: 10)),
              ],
            ),
            const SizedBox(height: 13),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onStart,
                icon: const Icon(Icons.rocket_launch_rounded),
                label: const Text('Je commence ma mission'),
                style: FilledButton.styleFrom(
                  foregroundColor: const Color(0xFF25245B),
                  backgroundColor: const Color(0xFFFFE28A),
                  minimumSize: const Size.fromHeight(47),
                  textStyle: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomePanel extends StatelessWidget {
  final String levelLabel;
  final VoidCallback onRefresh;

  const _WelcomePanel({required this.levelLabel, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF071B2C), Color(0xFF073F3B), Color(0xFF075B50)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x2600BFA5), blurRadius: 26, offset: Offset(0, 12)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            const Positioned(right: -42, top: -38, child: _QuantumOrb()),
            Positioned(
              right: 18,
              bottom: 16,
              child: Icon(Icons.auto_awesome_rounded,
                  size: 22, color: Colors.white.withValues(alpha: .24)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7CF7D4).withValues(alpha: .13),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: const Color(0xFF7CF7D4).withValues(alpha: .35)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.blur_on_rounded, color: Color(0xFF7CF7D4), size: 15),
                            SizedBox(width: 6),
                            Text('CAMPUS QUANTIQUE',
                                style: TextStyle(color: Color(0xFFB7FFEA), fontSize: 10,
                                    fontWeight: FontWeight.w900, letterSpacing: 1.1)),
                          ],
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Actualiser ma progression',
                        onPressed: onRefresh,
                        icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  const Text('BONJOUR, EXPLORATEUR !',
                      style: TextStyle(color: Color(0xFF9CEBD6), fontWeight: FontWeight.w800,
                          letterSpacing: 1.3, fontSize: 11)),
                  const SizedBox(height: 8),
                  const Text(
                    'Ton savoir n’a pas de limites.',
                    style: TextStyle(color: Colors.white, fontSize: 25,
                        height: 1.13, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Explore, comprends et progresse à ton rythme.',
                    style: TextStyle(color: Color(0xFFD5F4EB), fontSize: 13, height: 1.4),
                  ),
                  const SizedBox(height: 17),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withValues(alpha: .18)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.school_rounded, color: Color(0xFFFFD76A), size: 18),
                        const SizedBox(width: 8),
                        Flexible(child: Text(levelLabel,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuantumOrb extends StatefulWidget {
  const _QuantumOrb();

  @override
  State<_QuantumOrb> createState() => _QuantumOrbState();
}

class _QuantumOrbState extends State<_QuantumOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Transform.rotate(
        angle: _controller.value * 2 * math.pi,
        child: child,
      ),
      child: SizedBox(
        width: 190,
        height: 190,
        child: CustomPaint(painter: _QuantumOrbPainter()),
      ),
    );
  }
}

class _QuantumOrbPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final glow = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x667CF7D4), Color(0x2272CFFF), Color(0x0072CFFF)],
      ).createShader(Rect.fromCircle(center: center, radius: 88));
    canvas.drawCircle(center, 88, glow);

    final orbit = Paint()
      ..color = const Color(0x887CF7D4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    for (final angle in [0.0, math.pi / 3, -math.pi / 3]) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 158, height: 62), orbit);
      canvas.restore();
    }

    final core = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFFFFF), Color(0xFF7CF7D4), Color(0xFF2587B8)],
      ).createShader(Rect.fromCircle(center: center, radius: 22));
    canvas.drawCircle(center, 19, core);

    final nodePaint = Paint()..color = const Color(0xFFFFD76A);
    for (final point in [
      Offset(center.dx + 78, center.dy),
      Offset(center.dx - 39, center.dy - 35),
      Offset(center.dx + 20, center.dy + 45),
    ]) {
      canvas.drawCircle(point, 4, nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _QuantumOrbPainter oldDelegate) => false;
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color tint;
  final Color iconColor;

  const _MetricCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.tint,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
        child: Column(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: tint,
              child: Icon(icon, size: 19, color: iconColor),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value,
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 2),
            Text(label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}

class _SubjectCard extends StatelessWidget {
  final Subject subject;
  final int chapterCount;
  final int lessonCount;
  final int exerciseCount;
  final int completedCount;
  final bool childMode;
  final VoidCallback onTap;

  const _SubjectCard({
    required this.subject,
    required this.chapterCount,
    required this.lessonCount,
    required this.exerciseCount,
    required this.completedCount,
    required this.childMode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = exerciseCount == 0 ? 0.0 : completedCount / exerciseCount;
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(childMode ? 20 : 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: childMode ? 28 : 20,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Icon(Icons.menu_book_rounded,
                        size: childMode ? 30 : 24,
                        color: theme.colorScheme.onPrimaryContainer),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(subject.name,
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: childMode ? 20 : 16)),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                ],
              ),
              if (!childMode) const SizedBox(height: 12),
              if (!childMode) Wrap(
                spacing: 12,
                runSpacing: 5,
                children: [
                  _MiniInfo(icon: Icons.folder_open_outlined, label: '$chapterCount chapitres'),
                  _MiniInfo(icon: Icons.article_outlined, label: '$lessonCount leçons'),
                  _MiniInfo(icon: Icons.quiz_outlined, label: '$exerciseCount exercices'),
                ],
              ),
              if (!childMode) const SizedBox(height: 12),
              if (!childMode) Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: LinearProgressIndicator(value: ratio, minHeight: 7),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('$completedCount/$exerciseCount',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [],
                      )),
                ],
              ),
              if (!childMode) const SizedBox(height: 4),
              if (!childMode) Text('Exercices réussis',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  )),
              if (childMode) const Align(
                alignment: Alignment.centerRight,
                child: Text('Touche pour ouvrir →', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniInfo extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MiniInfo({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
