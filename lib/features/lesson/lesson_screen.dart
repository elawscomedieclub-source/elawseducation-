import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/progress_service.dart';

import '../../data/models/models.dart';
import '../../data/sample/sample_data.dart';
import '../../data/sample/annual_core_catalog.dart';
import 'exercise_screen.dart';
import 'apc_lesson_guide.dart';
import 'apc_mission_screen.dart';
import 'lesson_visual_support.dart';
import 'lesson_extended_visual_support.dart';
import 'physics_course_support.dart';

class LessonScreen extends StatelessWidget {
  final Chapter chapter;
  const LessonScreen({super.key, required this.chapter});

  @override
  Widget build(BuildContext context) {
    // Fusionner les catalogues par identifiant : une leçon annuelle
    // remplace sa version de démonstration au lieu d'être affichée deux fois.
    final lessonsById = <String, Lesson>{
      for (final lesson in demoLessons) lesson.id: lesson,
      for (final lesson in annualCoreLessons) lesson.id: lesson,
    };
    final lessons = lessonsById.values
        .where((lesson) => lesson.chapterId == chapter.id)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(chapter.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF075B42), Color(0xFF0B8A62), Color(0xFF123B65)],
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 14, offset: Offset(0, 7))],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 66,
                  height: 82,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: Colors.white.withOpacity(0.55), width: 1.3),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.auto_stories_rounded, color: Colors.white, size: 32),
                      SizedBox(height: 5),
                      Text('MON LIVRE', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('MON LIVRE DE CLASSE', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.1)),
                      const SizedBox(height: 5),
                      Text(chapter.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900, height: 1.15)),
                      const SizedBox(height: 7),
                      Text('${lessons.length} leçon(s) à découvrir',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 3),
                      const Text('Lis • Écoute • Comprends • Entraîne-toi',
                          style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.3)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (lessons.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text('Les leçons de ce chapitre seront bientôt disponibles.'),
              ),
            ),
          ...lessons.asMap().entries.map((entry) {
            final index = entry.key;
            final lesson = entry.value;
            final exercisesById = <String, Exercise>{
              for (final exercise in demoExercises) exercise.id: exercise,
              for (final exercise in annualCoreExercises) exercise.id: exercise,
            };
            final exerciseCount = exercisesById.values
                .where((exercise) => exercise.lessonId == lesson.id)
                .length;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    child: Text('${index + 1}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        )),
                  ),
                  title: Text(lesson.title,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(lesson.summary,
                            maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            _LessonMeta(
                              icon: Icons.schedule_rounded,
                              label: '${lesson.durationMinutes} min',
                            ),
                            _LessonMeta(
                              icon: Icons.quiz_outlined,
                              label: '$exerciseCount exercice(s)',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 17),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LessonContentScreen(lesson: lesson),
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class LessonContentScreen extends StatefulWidget {
  final Lesson lesson;
  const LessonContentScreen({super.key, required this.lesson});

  @override
  State<LessonContentScreen> createState() => _LessonContentScreenState();
}

class _LessonContentScreenState extends State<LessonContentScreen> {
  final FlutterTts _tts = FlutterTts();
  bool _speaking = false;
  bool _paused = false;
  double _speechRate = 0.74;
  bool _showUnderstandingCheck = false;
  bool _needsLessonReview = false;
  bool _understandingConfirmed = false;
  final Set<int> _recalledKeyPointIndices = <int>{};
  int _memorizationIndex = 0;
  final Set<int> _memorizedSectionIndices = <int>{};

  double _defaultSpeechRateForLesson() {
    final chapter = [...demoChapters, ...annualCoreChapters].where((item) => item.id == widget.lesson.chapterId);
    if (chapter.isEmpty) return 0.74;
    final subject = [...demoSubjects, ...annualCoreSubjects].where((item) => item.id == chapter.first.subjectId);
    if (subject.isEmpty) return 0.74;
    final level = subject.first.level;
    if (level.index <= SchoolLevel.cp2.index) return 0.58;
    if (level.index <= SchoolLevel.cm2.index) return 0.66;
    if (level.index <= SchoolLevel.troisieme.index) return 0.74;
    return 0.80;
  }

  @override
  void initState() {
    super.initState();
    _speechRate = _defaultSpeechRateForLesson();
    _loadSavedSpeechRate();
    ProgressService.saveLastLesson(widget.lesson.id);
    _tts.setStartHandler(() {
      if (mounted) setState(() { _speaking = true; _paused = false; });
    });
    _tts.setCompletionHandler(() {
      if (mounted) setState(() { _speaking = false; _paused = false; });
    });
    _tts.setCancelHandler(() {
      if (mounted) setState(() => _speaking = false);
    });
    _tts.setErrorHandler((_) {
      if (mounted) setState(() => _speaking = false);
    });
    _tts.awaitSpeakCompletion(true);
  }

  Future<void> _loadSavedSpeechRate() async {
    final prefs = await SharedPreferences.getInstance();
    final savedRate = prefs.getDouble('proftogo_voice_rate');
    if (!mounted || savedRate == null) return;
    setState(() => _speechRate = savedRate.clamp(0.50, 1.0).toDouble());
  }

  Future<void> _changeSpeechRate(double value) async {
    setState(() => _speechRate = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('proftogo_voice_rate', value);
  }

  String get _lessonText {
    final points = widget.lesson.keyPoints.isEmpty
        ? ''
        : ' À retenir : ${widget.lesson.keyPoints.join('. ')}.';
    return '${widget.lesson.title}. ${widget.lesson.summary}. ${widget.lesson.content}.$points';
  }

  List<String> get _memorizationSections {
    final paragraphs = widget.lesson.content
        .split(RegExp(r'\\n\\s*\\n'))
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    final sections = <String>[
      widget.lesson.summary.trim(),
      ...paragraphs,
      ...widget.lesson.keyPoints.map((point) => 'À retenir : $point'),
    ].where((part) => part.isNotEmpty).toList();
    return sections.isEmpty ? [widget.lesson.title] : sections;
  }

  Future<void> _readMemorizationSection() async {
    final sections = _memorizationSections;
    if (_memorizationIndex >= sections.length) return;
    try {
      await _tts.stop();
      final prefs = await SharedPreferences.getInstance();
      await _tts.setLanguage(prefs.getString('proftogo_voice_language') ?? 'fr-FR');
      final savedVoiceKey = prefs.getString('proftogo_voice_key');
      if (savedVoiceKey != null) {
        final separator = savedVoiceKey.lastIndexOf('|');
        if (separator > 0) {
          await _tts.setVoice({
            'name': savedVoiceKey.substring(0, separator),
            'locale': savedVoiceKey.substring(separator + 1),
          });
        }
      }
      await _tts.setSpeechRate(_speechRate.clamp(0.50, 1.0).toDouble());
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      if (mounted) setState(() { _speaking = true; _paused = false; });
      await _tts.speak(sections[_memorizationIndex]);
    } catch (_) {
      if (!mounted) return;
      setState(() { _speaking = false; _paused = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La lecture vocale est indisponible sur cet appareil.')),
      );
    }
  }

  void _confirmMemorizedSection() {
    final total = _memorizationSections.length;
    setState(() {
      _memorizedSectionIndices.add(_memorizationIndex);
      if (_memorizationIndex < total - 1) {
        _memorizationIndex++;
      }
    });
    if (_memorizationIndex == total - 1 &&
        _memorizedSectionIndices.length == total) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bravo ! Tu as parcouru toutes les parties du cours. Reviens les réciter sans regarder pour vérifier ta mémoire.')),
      );
    }
  }

  Future<void> _startReading() async {
    try {
      await _tts.stop();
      final prefs = await SharedPreferences.getInstance();
      await _tts.setLanguage(prefs.getString('proftogo_voice_language') ?? 'fr-FR');
      final savedVoiceKey = prefs.getString('proftogo_voice_key');
      if (savedVoiceKey != null) {
        final separator = savedVoiceKey.lastIndexOf('|');
        if (separator > 0) {
          final voiceName = savedVoiceKey.substring(0, separator);
          final voiceLocale = savedVoiceKey.substring(separator + 1);
          await _tts.setVoice({'name': voiceName, 'locale': voiceLocale});
        }
      }
      await _tts.setSpeechRate(_speechRate.clamp(0.50, 1.0).toDouble());
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      if (mounted) setState(() { _speaking = true; _paused = false; });
      await _tts.speak(_lessonText);
    } catch (_) {
      if (!mounted) return;
      setState(() { _speaking = false; _paused = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lecture vocale indisponible. Vérifie que la synthèse vocale française est installée sur ton téléphone.'),
        ),
      );
    }
  }

  Future<void> _pauseReading() async {
    try {
      await _tts.pause();
      if (mounted) setState(() => _paused = true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('La pause vocale n’est pas prise en charge par cette voix.')),
        );
      }
    }
  }


  Future<void> _stopReading() async {
    await _tts.stop();
    if (mounted) setState(() { _speaking = false; _paused = false; });
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final chaptersById = <String, Chapter>{
      for (final item in demoChapters) item.id: item,
      for (final item in annualCoreChapters) item.id: item,
    };
    final allChapters = chaptersById.values.toList();
    final chapter = allChapters.firstWhere(
      (item) => item.id == lesson.chapterId,
      orElse: () => allChapters.first,
    );
    final apc = ApcLessonGuide.forLesson(lesson, chapter);
    final subjectsById = <String, Subject>{
      for (final item in demoSubjects) item.id: item,
      for (final item in annualCoreSubjects) item.id: item,
    };
    final allSubjects = subjectsById.values.toList();
    final subject = allSubjects.firstWhere(
      (item) => item.id == chapter.subjectId,
      orElse: () => allSubjects.first,
    );
    final childMode = subject.level.index <= SchoolLevel.cm2.index;

    return Scaffold(
      appBar: AppBar(title: Text(lesson.title), actions: [const Padding(padding: EdgeInsets.only(right: 14), child: Icon(Icons.auto_stories_rounded))]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 30),
        children: [
          if (childMode) Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tu peux écouter le cours', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  const Text('Appuie sur le bouton pour entendre les explications. Tu peux arrêter la voix quand tu veux.'),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _speaking ? _stopReading : _startReading,
                      icon: Icon(_speaking ? Icons.stop_rounded : Icons.volume_up_rounded),
                      label: Text(_speaking ? 'Arrêter la lecture' : 'Écouter le cours'),
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(58), textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              initiallyExpanded: false,
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE8F5F0),
                child: Icon(Icons.lightbulb_outline, color: Color(0xFF006A4E)),
              ),
              title: const Text('Mission APC',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(
                apc.competence,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5F0),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFB7DCCB)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Situation-problème',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(apc.situation),
                      const SizedBox(height: 12),
                      const Text('Ta mission',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(apc.mission),
                      const SizedBox(height: 12),
                      const Text('Démarche de travail',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      ...apc.steps.asMap().entries.map((entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 11,
                              backgroundColor: const Color(0xFF087443),
                              child: Text(
                                '${entry.key + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(entry.value)),
                          ],
                        ),
                      )),
                      const SizedBox(height: 8),
                      const Text('Production attendue',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(apc.production),
                      const SizedBox(height: 12),
                      const Text('Critères de réussite',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      ...apc.criteria.map((criterion) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.check_circle_outline,
                                size: 18, color: Color(0xFF006A4E)),
                            const SizedBox(width: 6),
                            Expanded(child: Text(criterion)),
                          ],
                        ),
                      )),
                      const SizedBox(height: 12),
                      const Text('Questions de transfert',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      const Text('1. Quelle connaissance de la leçon as-tu utilisée pour traiter cette situation ?'),
                      const SizedBox(height: 4),
                      const Text('2. Explique les étapes de ta démarche avec tes propres mots.'),
                      const SizedBox(height: 4),
                      const Text('3. Dans quelle autre situation de la vie quotidienne peux-tu réutiliser cet apprentissage ?'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.flag_rounded,
                          color: Theme.of(context).colorScheme.onPrimaryContainer),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('L’essentiel de la leçon',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                            )),
                      ),
                      Text('${lesson.durationMinutes} min',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                          )),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    lesson.summary,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.45,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            elevation: 0,
            color: const Color(0xFFEAF6FF),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFFB9DDF4)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Color(0xFF176B9A),
                        child: Icon(Icons.school_rounded, color: Colors.white),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text('Ton professeur PROFTOGO te conseille',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF124D70))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    '1. Lis d’abord le cours doucement.\n'
                    '2. Repère les mots et les idées importantes.\n'
                    '3. Explique la leçon avec tes propres mots.\n'
                    '4. Fais les exercices sans regarder la correction, puis vérifie tes réponses.',
                    style: TextStyle(fontSize: 14, height: 1.55, color: Color(0xFF17445E)),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Tu as le droit de te tromper : chaque erreur peut t’aider à apprendre. Avance à ton rythme !',
                    style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF176B9A), height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(Icons.record_voice_over, color: Theme.of(context).colorScheme.onSecondaryContainer),
                    const SizedBox(width: 8),
                    Expanded(child: Text('Écouter le cours', style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSecondaryContainer))),
                  ]),
                  const SizedBox(height: 4),
                  Text('La voix lit le cours en français. En cas de pause, tu peux relancer la lecture depuis le début.', style: Theme.of(context).textTheme.bodySmall),
                  Row(children: [
                    const Text('Lent'),
                    Expanded(
                      child: Slider(
                        value: _speechRate,
                        min: 0.50,
                        max: 1.0,
                        divisions: 10,
                        label: _speechRate.toStringAsFixed(2),
                        onChanged: _changeSpeechRate,
                      ),
                    ),
                    const Text('Rapide'),
                  ]),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _speaking && !_paused ? _pauseReading : _startReading,
                          icon: Icon(_speaking && !_paused ? Icons.pause : (_paused ? Icons.replay_rounded : Icons.play_arrow)),
                          label: Text(_speaking && !_paused ? 'Pause' : (_paused ? 'Relire depuis le début' : 'Écouter')),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: 'Arrêter la voix',
                        onPressed: _speaking || _paused ? _stopReading : null,
                        icon: const Icon(Icons.stop),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E8),
              border: Border.all(color: const Color(0xFFE6D8B8)),
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 3))],
            ),
            child: const Text('📖  Mon cahier de leçon', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF72552B))),
          ),
          const SizedBox(height: 10),
          const Text(
            'Le cours pas à pas',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 2,
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Builder(builder: (context) {
                final sections = _memorizationSections;
                final finished = _memorizedSectionIndices.length == sections.length;
                final current = _memorizationIndex.clamp(0, sections.length - 1);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.record_voice_over_rounded, size: 26),
                      const SizedBox(width: 9),
                      Expanded(child: Text('Mon professeur vocal — je lis et je mémorise',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
                    ]),
                    const SizedBox(height: 7),
                    const Text('Écoute une petite partie, lis-la à ton tour à voix haute, puis répète-la avec tes propres mots. Quand tu la connais, valide pour passer à la suivante.'),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: _memorizedSectionIndices.length / sections.length,
                      minHeight: 8,
                    ),
                    const SizedBox(height: 6),
                    Text('${_memorizedSectionIndices.length} partie(s) mémorisée(s) sur ${sections.length}'),
                    const SizedBox(height: 12),
                    if (!finished) ...[
                      Text('ÉTAPE ${current + 1} / ${sections.length}',
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(sections[current],
                            style: const TextStyle(fontSize: 16, height: 1.55)),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _readMemorizationSection,
                          icon: const Icon(Icons.volume_up_rounded),
                          label: const Text('Le professeur lit cette partie'),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text('À toi : lis le passage à haute voix, puis répète-le une deuxième fois sans regarder si possible. Tu peux réécouter autant que nécessaire.',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _confirmMemorizedSection,
                          icon: const Icon(Icons.check_circle_outline_rounded),
                          label: const Text('J’ai lu et répété, je passe à la suite'),
                        ),
                      ),
                    ] else ...[
                      const Text('Félicitations ! Tu as travaillé toutes les parties. Ferme le cours quelques instants et essaie de le réciter de mémoire. Si tu bloques, reviens écouter la partie concernée.',
                          style: TextStyle(fontWeight: FontWeight.w700, height: 1.4)),
                      OutlinedButton.icon(
                        onPressed: () => setState(() {
                          _memorizationIndex = 0;
                          _memorizedSectionIndices.clear();
                        }),
                        icon: const Icon(Icons.replay_rounded),
                        label: const Text('Recommencer la mémorisation'),
                      ),
                    ],
                  ],
                );
              }),
            ),
          ),
          ..._buildCourseBlocks(context, lesson.content),
          LessonVisualSupport(lesson: lesson),
          ExtendedLessonVisualSupport(lesson: lesson),
          PhysicsCourseSupport(lesson: lesson, chapterTitle: chapter.title, chapterId: chapter.id),
          const SizedBox(height: 20),
          const Text(
            'À retenir',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          ...lesson.keyPoints.map(
            (point) => ListTile(
              leading: const Icon(Icons.check_circle, color: Color(0xFF006A4E)),
              title: Text(point),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.assignment_outlined),
            label: const Text('Réaliser la mission APC'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ApcMissionScreen(lesson: lesson)),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            color: Theme.of(context).colorScheme.tertiaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.psychology_alt_rounded),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text('Je vérifie si j’ai compris',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  const Text('Avant les exercices, essaie d’expliquer avec tes propres mots ce que tu viens d’apprendre.'),
                  const SizedBox(height: 10),
                  if (!_showUnderstandingCheck)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => setState(() {
                          _showUnderstandingCheck = true;
                          _needsLessonReview = false;
                          _understandingConfirmed = false;
                        }),
                        icon: const Icon(Icons.checklist_rounded),
                        label: const Text('Faire mon petit bilan'),
                      ),
                    )
                  else ...[
                    const Text('Petit défi de mémoire : sans regarder le cours, vérifie les idées que tu arrives à expliquer avec tes propres mots.',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    if (lesson.keyPoints.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      ...lesson.keyPoints.asMap().entries.map((entry) =>
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          controlAffinity: ListTileControlAffinity.leading,
                          value: _recalledKeyPointIndices.contains(entry.key),
                          title: Text(entry.value),
                          subtitle: const Text('Je peux expliquer cette idée'),
                          onChanged: (checked) => setState(() {
                            if (checked == true) {
                              _recalledKeyPointIndices.add(entry.key);
                            } else {
                              _recalledKeyPointIndices.remove(entry.key);
                            }
                            _understandingConfirmed = false;
                          }),
                        ),
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: _recalledKeyPointIndices.length / lesson.keyPoints.length,
                        minHeight: 7,
                      ),
                      const SizedBox(height: 5),
                      Text('${_recalledKeyPointIndices.length} idée(s) maîtrisée(s) sur ${lesson.keyPoints.length}'),
                    ],
                    const SizedBox(height: 12),
                    const Text('Maintenant, peux-tu expliquer l’idée principale de cette leçon sans regarder le cours ?',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => setState(() {
                            _understandingConfirmed = true;
                            _needsLessonReview = false;
                          }),
                          icon: const Icon(Icons.thumb_up_alt_outlined),
                          label: const Text('Oui, je peux expliquer'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => setState(() {
                            _needsLessonReview = true;
                            _understandingConfirmed = false;
                          }),
                          icon: const Icon(Icons.menu_book_outlined),
                          label: const Text('Je veux revoir'),
                        ),
                      ],
                    ),
                    if (_understandingConfirmed) ...[
                      const SizedBox(height: 8),
                      const Text('Bravo ! Tu as pris le temps de vérifier ta compréhension. Passe aux exercices pour t’entraîner.',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ],
                    if (_needsLessonReview) ...[
                      const Divider(height: 20),
                      const Text('Reprenons doucement : relis ce résumé et les idées importantes.',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      Text(lesson.summary),
                      if (lesson.keyPoints.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        ...lesson.keyPoints.map((point) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text('• $point'),
                        )),
                      ],
                      TextButton.icon(
                        onPressed: _startReading,
                        icon: const Icon(Icons.volume_up_rounded),
                        label: const Text('Écouter encore le cours'),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ExerciseScreen(lesson: lesson)),
            ),
            child: const Text('Faire les exercices'),
          ),
        ],
      ),
    );
  }
}

List<Widget> _buildCourseBlocks(BuildContext context, String content) {
  final paragraphs = content
      .split(RegExp(r'\n\s*\n'))
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .toList();

  return paragraphs.asMap().entries.map((entry) {
    final index = entry.key;
    final paragraph = entry.value;
    final firstLine = paragraph.split('\n').first.trim();
    final mission = RegExp(r'^(MISSION APC|MISSION|À TOI DE JOUER)', caseSensitive: false)
        .hasMatch(firstLine);

    if (mission) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5F0),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFB7DCCB)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('MISSION / APPLICATION',
                style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF006A4E))),
            const SizedBox(height: 6),
            Text(paragraph, style: const TextStyle(fontSize: 15, height: 1.55)),
          ],
        ),
      );
    }

    final numbered = RegExp(r'^(\d+)\.\s*([^\n.]+)\.?').firstMatch(firstLine);
    if (numbered != null) {
      final title = numbered.group(2)!.trim();
      final remainder = paragraph.substring(numbered.end).trim();
      final scheme = Theme.of(context).colorScheme;
      final sectionColor = index.isEven ? scheme.primaryContainer : scheme.secondaryContainer;
      final sectionTextColor = index.isEven ? scheme.onPrimaryContainer : scheme.onSecondaryContainer;
      return Card(
        color: sectionColor,
        margin: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(Icons.bookmark, size: 19, color: sectionTextColor),
                const SizedBox(width: 7),
                Expanded(child: Text('${numbered.group(1)}. $title',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: sectionTextColor))),
              ]),
              if (remainder.isNotEmpty) ...[
                const SizedBox(height: 7),
                Text(remainder, style: const TextStyle(fontSize: 15, height: 1.55)),
              ],
            ],
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: index == 0
            ? Theme.of(context).colorScheme.surfaceContainerHighest
            : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Text(paragraph,
          style: TextStyle(
            fontSize: 15,
            height: 1.55,
            fontWeight: index == 0 ? FontWeight.w600 : FontWeight.normal,
          )),
    );
  }).toList();
}

class _LessonMeta extends StatelessWidget {
  final IconData icon;
  final String label;

  const _LessonMeta({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

