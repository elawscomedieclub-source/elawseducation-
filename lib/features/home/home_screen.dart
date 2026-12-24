import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/progress_service.dart';
import '../../core/adaptive_learning_service.dart';
import '../../core/school_level_provider.dart';
import '../../core/student_profile_cloud_service.dart';
import '../../data/models/models.dart';
import '../../data/sample/sample_data.dart';
import '../../data/sample/annual_core_catalog.dart';
import '../../shared/widgets/menu_button.dart';
import '../subjects/subjects_screen.dart';
import '../lesson/lesson_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeData {
  final String name;
  final String? photoBase64;
  final ProgressSnapshot progress;
  final int attempts;
  final int correctAttempts;
  final int todayAttempts;
  final Set<String> studyDays;
  final int studyStreak;
  final List<_LessonInsight> lessonInsights;

  const _HomeData({
    required this.name,
    required this.photoBase64,
    required this.progress,
    required this.attempts,
    required this.correctAttempts,
    required this.todayAttempts,
    required this.studyDays,
    required this.studyStreak,
    required this.lessonInsights,
  });

  double get accuracy => attempts == 0 ? 0 : correctAttempts / attempts;
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late Future<_HomeData> _homeFuture;
  late final StreamSubscription<User?> _authSubscription;

  @override
  void initState() {
    super.initState();
    _homeFuture = _loadHomeData();
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((_) {
      if (mounted) setState(() => _homeFuture = _loadHomeData());
    });
  }

  Future<_HomeData> _loadHomeData() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      throw StateError('Le compte a changé pendant le chargement.');
    }

    var name = prefs.getString(studentPreferenceKeyForUid('student_name', uid)) ?? '';
    var photo = prefs.getString(uid == null ? 'student_photo_local' : 'student_photo_$uid');

    if (uid != null) {
      try {
        final profile = await StudentProfileCloudService.load();
        if (FirebaseAuth.instance.currentUser?.uid != uid) {
          throw StateError('Le compte a changé pendant le chargement.');
        }
        final cloudName = profile?['name'];
        final cloudPhoto = profile?['photoBase64'];
        if (cloudName is String && cloudName.trim().isNotEmpty) {
          name = cloudName.trim();
          await prefs.setString(studentPreferenceKeyForUid('student_name', uid), name);
        }
        if (cloudPhoto is String && cloudPhoto.isNotEmpty) {
          photo = cloudPhoto;
          await prefs.setString('student_photo_$uid', photo);
        }
      } catch (_) {
        // Le profil local propre à cet UID reste disponible hors connexion.
      }
    }

    final results = await Future.wait<dynamic>([
      ProgressService.load(),
      ProgressService.loadAttemptHistory(),
      ProgressService.loadStudyDays(),
    ]);
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      throw StateError('Le compte a changé pendant le chargement.');
    }
    final progress = results[0] as ProgressSnapshot;
    final attempts = results[1] as List<ExerciseAttemptRecord>;
    final studyDays = results[2] as Set<String>;
    final now = DateTime.now();
    final todayAttempts = attempts.where((attempt) {
      final date = attempt.timestamp.toLocal();
      return date.year == now.year && date.month == now.month && date.day == now.day;
    }).length;
    return _HomeData(
      name: name.trim().isEmpty
          ? (FirebaseAuth.instance.currentUser?.displayName?.trim().isNotEmpty == true
              ? FirebaseAuth.instance.currentUser!.displayName!.trim()
              : 'Élève ProfTogo')
          : name.trim(),
      photoBase64: photo,
      progress: progress,
      attempts: attempts.length,
      correctAttempts: attempts.where((attempt) => attempt.isCorrect).length,
      todayAttempts: todayAttempts,
      studyDays: studyDays,
      studyStreak: _calculateStudyStreak(studyDays),
      lessonInsights: _buildLessonInsights(attempts),
    );
  }

  Future<void> _refresh() async {
    final future = _loadHomeData();
    setState(() => _homeFuture = future);
    try {
      await future;
    } catch (_) {
      // Le FutureBuilder affiche l'état d'erreur et permet une nouvelle tentative.
    }
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final level = ref.watch(schoolLevelProvider);
    final track = ref.watch(schoolTrackProvider);
    final series = ref.watch(schoolSeriesProvider);
    final levelLabel = level.index >= SchoolLevel.seconde.index
        ? '${level.label} • ${track.label} • Série $series'
        : level.label;

    return Scaffold(
      appBar: AppBar(
        leading: const ProfTogoMenuButton(),
        title: const Text('PROFTOGO',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: .7)),
        actions: [
          IconButton(
            tooltip: 'Actualiser mon espace',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<_HomeData>(
          future: _homeFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off_rounded, size: 38),
                      const SizedBox(height: 10),
                      const Text('Ton espace est momentanément indisponible.',
                          textAlign: TextAlign.center),
                      TextButton(onPressed: _refresh, child: const Text('Réessayer')),
                    ],
                  ),
                ),
              );
            }
            final data = snapshot.data!;
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
                children: [
                  _StudentWelcomeCard(
                    name: data.name,
                    photoBase64: data.photoBase64,
                    levelLabel: levelLabel,
                  ),
                  const SizedBox(height: 14),
                  _DailyGoalCard(todayAttempts: data.todayAttempts),
                  const SizedBox(height: 12),
                  _StudyWeekCard(studyDays: data.studyDays, streak: data.studyStreak),
                  const SizedBox(height: 16),
                  Text('Mon évolution',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                          )),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _ProgressTile(
                          icon: Icons.stars_rounded,
                          value: '${data.progress.xp}',
                          label: 'XP gagnés',
                          color: const Color(0xFFFFB300),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ProgressTile(
                          icon: Icons.task_alt_rounded,
                          value: '${data.progress.correctExerciseIds.length}',
                          label: 'Exercices validés',
                          color: const Color(0xFF008A65),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Réussite aux entraînements',
                                  style: TextStyle(fontWeight: FontWeight.w800)),
                              Text('${(data.accuracy * 100).round()}%',
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 18,
                                  )),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LinearProgressIndicator(
                              value: data.accuracy,
                              minHeight: 10,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${data.attempts} réponses effectuées • ${data.correctAttempts} bonnes réponses',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _LessonDiagnosticCard(insights: data.lessonInsights),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const SubjectsScreen(),
                      ));
                    },
                    icon: const Icon(Icons.menu_book_rounded),
                    label: const Text('Reprendre mes cours et exercices'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      textStyle: const TextStyle(fontWeight: FontWeight.w900),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(17),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tes cours, tes outils et toutes les matières restent accessibles dans le menu ☰.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}


class _LessonInsight {
  final String lessonId;
  final String lessonTitle;
  final String chapterTitle;
  final String subjectName;
  final int attempts;
  final int errors;
  final double successRate;
  const _LessonInsight({required this.lessonId, required this.lessonTitle, required this.chapterTitle, required this.subjectName, required this.attempts, required this.errors, required this.successRate});
}

List<_LessonInsight> _buildLessonInsights(List<ExerciseAttemptRecord> attempts) {
  final totals = <String, int>{};
  final rates = AdaptiveLearningService.lessonSuccessRates(attempts);
  final errors = AdaptiveLearningService.lessonErrorCounts(attempts);
  for (final attempt in attempts) {
    final id = attempt.lessonId.trim();
    if (id.isNotEmpty) totals[id] = (totals[id] ?? 0) + 1;
  }
  final lessons = <String, Lesson>{
    for (final lesson in demoLessons) lesson.id: lesson,
    for (final lesson in annualCoreLessons) lesson.id: lesson,
  };
  final chapters = <String, Chapter>{
    for (final chapter in demoChapters) chapter.id: chapter,
    for (final chapter in annualCoreChapters) chapter.id: chapter,
  };
  final subjects = <String, Subject>{
    for (final subject in demoSubjects) subject.id: subject,
    for (final subject in annualCoreSubjects) subject.id: subject,
  };
  final insights = rates.entries
      .where((entry) => (totals[entry.key] ?? 0) >= 2 && entry.value < .7)
      .map((entry) {
        final lesson = lessons[entry.key];
        final chapter = lesson == null ? null : chapters[lesson.chapterId];
        final subject = chapter == null ? null : subjects[chapter.subjectId];
        return _LessonInsight(
            lessonId: entry.key,
            lessonTitle: lesson?.title ?? _readableLessonId(entry.key),
            chapterTitle: chapter?.title ?? '',
            subjectName: subject?.name ?? '',
            attempts: totals[entry.key] ?? 0,
            errors: errors[entry.key] ?? 0,
            successRate: entry.value,
          );
      })
      .toList()
    ..sort((a, b) => a.successRate.compareTo(b.successRate));
  return insights.take(3).toList();
}

class _LessonDiagnosticCard extends StatelessWidget {
  final List<_LessonInsight> insights;
  const _LessonDiagnosticCard({required this.insights});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.psychology_alt_rounded, color: theme.colorScheme.primary),
              const SizedBox(width: 9),
              const Expanded(child: Text('Mes notions à renforcer', style: TextStyle(fontWeight: FontWeight.w900))),
            ]),
            const SizedBox(height: 8),
            if (insights.isEmpty)
              Text('Continue tes exercices : dès deux réponses sur une même leçon, ProfTogo peut commencer à repérer les notions à revoir.',
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.4))
            else ...[
              Text('Voici les leçons où tes réponses montrent que tu peux encore progresser.',
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.4)),
              const SizedBox(height: 8),
              for (final insight in insights) ...[
                const Divider(height: 14),
                Row(children: [
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(insight.lessonTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                      if (insight.subjectName.isNotEmpty || insight.chapterTitle.isNotEmpty)
                        Text(
                          [insight.subjectName, insight.chapterTitle].where((part) => part.isNotEmpty).join(' • '),
                          style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                    ],
                  )),
                  Text('${(insight.successRate * 100).round()}%',
                      style: TextStyle(fontWeight: FontWeight.w900, color: insight.successRate < .4 ? theme.colorScheme.error : theme.colorScheme.primary)),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Revoir cette leçon',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.menu_book_rounded),
                    onPressed: () {
                      final lesson = [...demoLessons, ...annualCoreLessons]
                          .where((item) => item.id == insight.lessonId)
                          .fold<Lesson?>(null, (_, item) => item);
                      if (lesson == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Cette leçon n’est pas encore disponible dans le catalogue.')),
                        );
                        return;
                      }
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => LessonContentScreen(lesson: lesson),
                      ));
                    },
                  ),
                ]),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(value: insight.successRate, minHeight: 7),
                ),
                const SizedBox(height: 3),
                Text('${insight.errors} erreur(s) sur ${insight.attempts} réponse(s)',
                    style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

String _readableLessonId(String id) => id
    .replaceAll(RegExp(r'[_-]+'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

String _studyDayKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

int _calculateStudyStreak(Set<String> days) {
  var cursor = DateTime.now();
  if (!days.contains(_studyDayKey(cursor))) cursor = cursor.subtract(const Duration(days: 1));
  var streak = 0;
  while (days.contains(_studyDayKey(cursor))) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return streak;
}

class _StudyWeekCard extends StatelessWidget {
  final Set<String> studyDays;
  final int streak;
  const _StudyWeekCard({required this.studyDays, required this.streak});
  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final monday = today.subtract(Duration(days: today.weekday - 1));
    const labels = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.local_fire_department_rounded, color: Color(0xFFFF8A00)),
              const SizedBox(width: 8),
              const Expanded(child: Text('Mon rythme d’apprentissage', style: TextStyle(fontWeight: FontWeight.w900))),
              Text('$streak jour${streak > 1 ? 's' : ''} de suite', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w800, fontSize: 12)),
            ]),
            const SizedBox(height: 13),
            Row(children: List.generate(7, (index) {
              final date = monday.add(Duration(days: index));
              final studied = studyDays.contains(_studyDayKey(date));
              final isFuture = date.isAfter(DateTime(today.year, today.month, today.day));
              return Expanded(child: Column(children: [
                Text(labels[index], style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(height: 6),
                Container(width: 31, height: 31, decoration: BoxDecoration(shape: BoxShape.circle, color: studied ? const Color(0xFF008A65) : Theme.of(context).colorScheme.surfaceContainerHighest, border: isFuture ? Border.all(color: Theme.of(context).colorScheme.outlineVariant) : null),
                  child: Icon(studied ? Icons.check_rounded : Icons.circle_outlined, size: studied ? 19 : 12, color: studied ? Colors.white : Theme.of(context).colorScheme.onSurfaceVariant)),
                const SizedBox(height: 5),
                Text('${date.day}', style: Theme.of(context).textTheme.labelSmall),
              ]));
            })),
            const SizedBox(height: 9),
            Text(studyDays.isEmpty ? 'Tes journées d’étude apparaîtront ici après tes premières activités.' : 'Chaque rond vert correspond à une journée où tu as réellement travaillé.', style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.3)),
          ],
        ),
      ),
    );
  }
}
class _StudentWelcomeCard extends StatelessWidget {
  final String name;
  final String? photoBase64;
  final String levelLabel;

  const _StudentWelcomeCard({
    required this.name,
    required this.photoBase64,
    required this.levelLabel,
  });

  @override
  Widget build(BuildContext context) {
    ImageProvider? photo;
    if (photoBase64 != null && photoBase64!.isNotEmpty) {
      try {
        photo = MemoryImage(base64Decode(photoBase64!));
      } catch (_) {}
    }
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF071B2C), Color(0xFF075447), Color(0xFF087B68)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x2200A98B), blurRadius: 20, offset: Offset(0, 9)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFFFD76A), width: 2),
            ),
            child: CircleAvatar(
              radius: 34,
              backgroundColor: Colors.white.withOpacity(.16),
              backgroundImage: photo,
              child: photo == null
                  ? const Icon(Icons.person_rounded, color: Colors.white, size: 36)
                  : null,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('HEUREUX DE TE RETROUVER !',
                    style: TextStyle(
                      color: Color(0xFFB7FFEA),
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .7,
                    )),
                const SizedBox(height: 5),
                Text(name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    )),
                const SizedBox(height: 9),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.13),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.school_rounded,
                          color: Color(0xFFFFD76A), size: 16),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(levelLabel,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            )),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _ProgressTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        child: Column(
          children: [
            Icon(icon, color: color, size: 27),
            const SizedBox(height: 7),
            Text(value,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 3),
            Text(label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}


class _DailyGoalCard extends StatelessWidget {
  final int todayAttempts;

  const _DailyGoalCard({required this.todayAttempts});

  @override
  Widget build(BuildContext context) {
    const target = 3;
    final completed = todayAttempts.clamp(0, target);
    final progress = completed / target;
    final finished = todayAttempts >= target;
    final message = finished
        ? 'Bravo ! Ton objectif du jour est atteint. Continue comme ça !'
        : todayAttempts == 0
            ? 'Commence par trois petites questions pour faire travailler ta mémoire.'
            : 'Très bien ! Encore ${target - completed} question(s) pour atteindre ton objectif.';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF2D1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.flag_rounded,
                      color: Color(0xFFB97800)),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text('Mon défi du jour',
                      style: TextStyle(fontWeight: FontWeight.w900)),
                ),
                Text('$completed/$target',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w900)),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: const Color(0xFFE7ECEA),
                color: finished
                    ? const Color(0xFF008A65)
                    : const Color(0xFFFFB300),
              ),
            ),
            const SizedBox(height: 9),
            Text(message,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      height: 1.35,
                    )),
          ],
        ),
      ),
    );
  }
}
