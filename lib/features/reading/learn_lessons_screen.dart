import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/school_level_provider.dart';
import '../../core/progress_service.dart';
import '../../core/oral_answer_evaluator.dart';
import '../../data/models/models.dart';
import '../../data/sample/sample_data.dart';
import '../../data/sample/annual_core_catalog.dart';
import '../../shared/widgets/menu_button.dart';

/// Espace autonome pour apprendre les leçons avec un accompagnement vocal.
class LearnLessonsScreen extends ConsumerStatefulWidget {
  const LearnLessonsScreen({super.key});
  @override
  ConsumerState<LearnLessonsScreen> createState() => _LearnLessonsScreenState();
}

class _LearnLessonsScreenState extends ConsumerState<LearnLessonsScreen> {
  final FlutterTts _tts = FlutterTts();
  final SpeechToText _speech = SpeechToText();
  Lesson? _lesson;
  List<String> _parts = [];
  int _part = 0;
  bool _speaking = false, _listening = false;
  String _recognized = '';
  String? _feedback;
  bool _hideTextForRecitation = false;
  Map<String, Map<String, dynamic>> _vocalProgress = {};
  Map<String, Map<String, dynamic>> _vocalDueParts = {};
  String? _lastSavedRecitation;
  int _oralQuestionIndex = 0;
  String _oralAnswer = '';
  String? _oralFeedback;
  bool _oralMode = false;
  int _oralAttempts = 0;
  final Map<int, int> _oralQuestionErrors = {};
  final Map<int, Map<String, dynamic>> _oralQuestionReviews = {};
  bool _showOralHint = false;
  bool _oralNeedsRetry = false;
  int _explanationLevel = 0;
  // Empêche une ancienne sélection asynchrone de remplacer la leçon la plus récente.
  int _lessonSelectionRequestId = 0;
  int _progressRequestId = 0;
  StreamSubscription<User?>? _authSubscription;

  @override
  void initState() {
    super.initState();
    _tts.awaitSpeakCompletion(true);
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (!mounted) return;
      ++_lessonSelectionRequestId;
      ++_progressRequestId;
      unawaited(_tts.stop());
      unawaited(_speech.stop());
      setState(() {
        // Ne jamais laisser apparaître la progression du compte précédent.
        _lesson = null;
        _parts = [];
        _part = 0;
        _vocalProgress = {};
        _vocalDueParts = {};
        _oralQuestionErrors.clear();
        _oralQuestionReviews.clear();
        _recognized = '';
        _feedback = null;
        _oralAnswer = '';
        _oralFeedback = null;
        _oralAttempts = 0;
        _oralNeedsRetry = false;
        _showOralHint = false;
        _oralQuestionIndex = 0;
        _speaking = false;
        _listening = false;
      });
      unawaited(_loadVocalProgress(expectedUid: user?.uid));
    });
    _tts.setStartHandler(() { if (mounted) setState(() => _speaking = true); });
    _tts.setCompletionHandler(() { if (mounted) setState(() => _speaking = false); });
    _tts.setCancelHandler(() { if (mounted) setState(() => _speaking = false); });
    _tts.setErrorHandler((_) { if (mounted) setState(() => _speaking = false); });
  }

  Future<void> _loadVocalProgress({required String? expectedUid}) async {
    final requestId = ++_progressRequestId;
    final progress = await ProgressService.loadVocalPartProgress();
    final due = await ProgressService.loadVocalPartsDueForReview();
    if (!mounted || requestId != _progressRequestId ||
        FirebaseAuth.instance.currentUser?.uid != expectedUid) return;
    setState(() {
      _vocalProgress = progress;
      _vocalDueParts = due;
    });
  }

  int _lessonWeakPartCount(Lesson lesson) {
    final parts = _splitLesson(lesson);
    var count = 0;
    for (var i = 0; i < parts.length; i++) {
      final saved = _vocalProgress['${lesson.id}::$i'];
      if (saved != null && saved['mastered'] != true) count++;
    }
    return count;
  }

  int _lessonDuePartCount(Lesson lesson) {
    final prefix = '${lesson.id}::';
    return _vocalDueParts.keys.where((key) => key.startsWith(prefix)).length;
  }

  int _lessonMasteredPartCount(Lesson lesson) {
    final parts = _splitLesson(lesson);
    var count = 0;
    for (var i = 0; i < parts.length; i++) {
      if (_vocalProgress['${lesson.id}::$i']?['mastered'] == true) count++;
    }
    return count;
  }

  List<Lesson> _prioritizedLessons(List<Lesson> lessons) {
    final ordered = [...lessons];
    ordered.sort((a, b) {
      final due = _lessonDuePartCount(b).compareTo(_lessonDuePartCount(a));
      if (due != 0) return due;
      final weak = _lessonWeakPartCount(b).compareTo(_lessonWeakPartCount(a));
      if (weak != 0) return weak;
      final mastered = _lessonMasteredPartCount(a).compareTo(_lessonMasteredPartCount(b));
      return mastered;
    });
    return ordered;
  }

  List<Lesson> _lessons(SchoolLevel level, SchoolTrack track, String series) {
    final subjects = mergeSubjectsByPath(
      demoSubjects.where((s) => subjectMatchesPath(s, level, track, series)),
      annualCoreSubjects.where((s) => subjectMatchesPath(s, level, track, series)),
    );
    final ids = subjects.map((s) => s.id).toSet();
    final chapterIds = [...demoChapters, ...annualCoreChapters]
        .where((c) => ids.contains(c.subjectId)).map((c) => c.id).toSet();
    final unique = <String, Lesson>{};
    for (final l in [...demoLessons.whereType<Lesson>(), ...annualCoreLessons]) {
      if (chapterIds.contains(l.chapterId)) unique.putIfAbsent(l.id, () => l);
    }
    return unique.values.toList();
  }

  List<String> _splitLesson(Lesson lesson) {
    final result = <String>[];
    if (lesson.summary.trim().isNotEmpty) result.add('Résumé : ${lesson.summary}');
    result.addAll(lesson.content
        .split(RegExp(r'\n\s*\n|(?<=[.!?])\s+(?=[A-ZÀ-ÖØ-Þ])'))
        .map((s) => s.trim()).where((s) => s.length > 12));
    if (lesson.keyPoints.isNotEmpty) result.add('À retenir : ${lesson.keyPoints.join('. ')}.');
    if (result.isEmpty) result.add(lesson.content.trim().isEmpty ? lesson.title : lesson.content.trim());
    return result;
  }

  Future<void> _choose(Lesson lesson) async {
    final requestId = ++_lessonSelectionRequestId;
    await _tts.stop();
    await _speech.stop();
    final savedProgress = await ProgressService.loadVocalPartProgress();
    final savedOralErrors = await ProgressService.loadOralQuestionErrors(lesson.id);
    final savedOralReviews =
        await ProgressService.loadOralQuestionReviews(lesson.id);
    // Une ancienne sauvegarde peut contenir un index devenu invalide après
    // modification des points clés de la leçon.
    final questionCount =
        lesson.keyPoints.where((point) => point.trim().isNotEmpty).length;
    final validQuestionCount = questionCount > 0 ? questionCount : 1;
    savedOralErrors.removeWhere((index, count) =>
        index < 0 || index >= validQuestionCount || count <= 0);
    savedOralReviews.removeWhere((index, review) =>
        index < 0 || index >= validQuestionCount);
    if (!mounted || requestId != _lessonSelectionRequestId) return;
    setState(() {
      _vocalProgress = savedProgress;
      _oralQuestionErrors
        ..clear()
        ..addAll(savedOralErrors);
      _oralQuestionReviews
        ..clear()
        ..addAll(savedOralReviews);
      _lastSavedRecitation = null;
      _lesson = lesson;
      _parts = _splitLesson(lesson);
      _part = 0;
      _recognized = '';
      _feedback = null;
      _speaking = false;
      _listening = false;
      _hideTextForRecitation = false;
      _oralMode = false;
      _oralAnswer = '';
      _oralFeedback = null;
      _oralQuestionIndex = 0;
      _oralAttempts = 0;
      _oralNeedsRetry = false;
      _showOralHint = false;
    });
  }

  Future<void> _saveOralQuestionResult({
    required String lessonId,
    required int questionIndex,
    required bool needsRetry,
  }) async {
    final expectedUid = FirebaseAuth.instance.currentUser?.uid;
    await ProgressService.recordOralQuestionResult(
      lessonId: lessonId,
      questionIndex: questionIndex,
      needsRetry: needsRetry,
    );
    final errors = await ProgressService.loadOralQuestionErrors(lessonId);
    final reviews = await ProgressService.loadOralQuestionReviews(lessonId);
    if (!mounted ||
        FirebaseAuth.instance.currentUser?.uid != expectedUid ||
        _lesson?.id != lessonId) {
      return;
    }
    setState(() {
      _oralQuestionErrors
        ..clear()
        ..addAll(errors);
      _oralQuestionReviews
        ..clear()
        ..addAll(reviews);
    });
  }

  int _nextOralQuestionIndex(int total) {
    final due = _oralQuestionReviews.entries
        .where((entry) => entry.value['isDue'] == true)
        .toList()
      ..sort((a, b) {
        final errorOrder = (_oralQuestionErrors[b.key] ?? 0)
            .compareTo(_oralQuestionErrors[a.key] ?? 0);
        if (errorOrder != 0) return errorOrder;
        final aDate = DateTime.tryParse(
          a.value['nextReviewAt']?.toString() ?? '',
        );
        final bDate = DateTime.tryParse(
          b.value['nextReviewAt']?.toString() ?? '',
        );
        if (aDate == null) return -1;
        if (bDate == null) return 1;
        return aDate.compareTo(bDate);
      });
    if (due.isNotEmpty) return due.first.key;

    final weakest = _oralQuestionErrors.entries
        .where((entry) => entry.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (weakest.isNotEmpty) return weakest.first.key;
    return (_oralQuestionIndex + 1) % total;
  }

  /// Applique la voix choisie si elle est encore disponible. Si le téléphone
  /// a supprimé ou renommé cette voix, on garde la voix française par défaut
  /// au lieu de bloquer complètement la lecture du cours.
  Future<void> _applySavedTeacherVoice(SharedPreferences prefs) async {
    final key = prefs.getString('proftogo_voice_key');
    if (key == null || !key.contains('|')) return;
    final separator = key.lastIndexOf('|');
    final name = key.substring(0, separator);
    final locale = key.substring(separator + 1);
    if (name.trim().isEmpty || locale.trim().isEmpty) return;
    try {
      await _tts.setVoice({'name': name, 'locale': locale});
    } catch (_) {
      try {
        await _tts.setLanguage('fr-FR');
      } catch (_) {
        // Le moteur conserve alors sa voix système par défaut.
      }
    }
  }

  Future<void> _speak() async {
    if (_parts.isEmpty) return;
    try {
      await _speech.stop();
      await _tts.stop();
      final prefs = await SharedPreferences.getInstance();
      await _tts.setLanguage('fr-FR');
      await _applySavedTeacherVoice(prefs);
      await _tts.setSpeechRate((prefs.getDouble('proftogo_voice_rate') ?? .72).clamp(.5, 1.0).toDouble());
      await _tts.setPitch((prefs.getDouble('proftogo_voice_pitch') ?? 1.0).clamp(.75, 1.3).toDouble());
      await _tts.speak(_parts[_part]);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lecture vocale indisponible sur cet appareil.')));
    }
  }

  Future<void> _listen() async {
    await _tts.stop();
    setState(() { _recognized = ''; _feedback = null; });
    try {
      final available = await _speech.initialize(
        onStatus: (s) { if (mounted) setState(() => _listening = s == 'listening'); },
        onError: (e) {
          if (!mounted) return;
          setState(() => _listening = false);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Microphone : ${e.errorMsg}')));
        },
      );
      if (!available) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reconnaissance vocale indisponible. Vérifie le microphone et le service vocal du téléphone.')));
        return;
      }
      await _speech.listen(
        localeId: 'fr-FR',
        listenFor: const Duration(seconds: 45),
        pauseFor: const Duration(seconds: 5),
        onResult: _onResult,
      );
      if (mounted) setState(() => _listening = _speech.isListening);
    } catch (_) {
      if (mounted) setState(() => _listening = false);
    }
  }

  Future<void> _saveCurrentRecitation() async {
    if (_lesson == null || _recognized.isEmpty) return;
    final score = OralAnswerEvaluator.score(_parts[_part], _recognized);
    if (score == null) return;
    final fingerprint = '${_lesson!.id}::$_part::$_recognized';
    if (_lastSavedRecitation == fingerprint) return;
    _lastSavedRecitation = fingerprint;
    await ProgressService.recordVocalRecitation(
      lessonId: _lesson!.id, partIndex: _part, score: score,
    );
    final updated = await ProgressService.loadVocalPartProgress();
    final due = await ProgressService.loadVocalPartsDueForReview();
    if (mounted) setState(() {
      _vocalProgress = updated;
      _vocalDueParts = due;
    });
  }

  String _simpleExplanation() {
    final summary = _lesson?.summary.trim() ?? '';
    if (summary.isNotEmpty) return summary;
    final firstParagraph = _lesson?.content
        .split(RegExp(r'\n\s*\n|(?<=[.!?])\s+'))
        .map((part) => part.trim())
        .firstWhere((part) => part.length > 12, orElse: () => '') ?? '';
    return firstParagraph.isNotEmpty ? firstParagraph : (_lesson?.title ?? '');
  }

  String _progressiveExplanation(int stage, SchoolLevel level) {
    final lesson = _lesson;
    if (lesson == null) return '';
    if (stage == 0) return _simpleExplanation();
    if (stage == 1) {
      final current = _parts.isNotEmpty ? _parts[_part] : _simpleExplanation();
      return '$current\n\n${_examplePrompt(level)}';
    }
    final details = lesson.content.trim().isNotEmpty
        ? lesson.content.trim()
        : _parts.join('\n\n');
    final points = lesson.keyPoints.isEmpty
        ? ''
        : '\n\nPoints essentiels à retenir :\n• ${lesson.keyPoints.join('\n• ')}';
    return '$details$points';
  }

  String _explanationTitle(int stage) {
    switch (stage) {
      case 1: return 'Avec un exemple';
      case 2: return 'Pour approfondir';
      default: return 'Très simple';
    }
  }

  String _examplePrompt(SchoolLevel level) {
    if (level.index <= SchoolLevel.cm2.index) {
      return 'Exemple : cherche un objet, une personne ou une situation autour de toi qui te fait penser à cette idée. Explique le lien en une phrase.';
    }
    if (level.index <= SchoolLevel.troisieme.index) {
      return 'Exemple : relie cette notion à une situation de la maison, de l’école ou de ton quartier. Dis ce qui se passe et pourquoi cette notion aide à l’expliquer.';
    }
    return 'Exemple : imagine une situation concrète où cette notion serait utile. Présente le contexte, applique la notion, puis explique le résultat.';
  }

  /// Niveau d'aide adapté aux difficultés récentes et aux réussites espacées.
  /// 1 = guidage renforcé, 2 = accompagnement, 3 = autonomie.
  int _oralSupportLevel(int index) {
    final errors = _oralQuestionErrors[index] ?? 0;
    final review = _oralQuestionReviews[index];
    final streak = review?['successStreak'] is num
        ? (review!['successStreak'] as num).toInt()
        : 0;
    if (errors >= 3) return 1;
    if (errors > 0 || streak == 0) return 2;
    return 3;
  }

  String _oralSupportLabel(int index) {
    switch (_oralSupportLevel(index)) {
      case 1:
        return 'Niveau 1 · guidage renforcé';
      case 2:
        return 'Niveau 2 · compréhension accompagnée';
      default:
        return 'Niveau 3 · autonomie';
    }
  }

  List<String> _oralQuestions() {
    final points = _lesson?.keyPoints.where((p) => p.trim().isNotEmpty).toList() ?? [];
    if (points.isEmpty) {
      final title = _lesson?.title ?? '';
      final level = _oralSupportLevel(0);
      if (level == 1) {
        return ['Avec mon aide, explique la leçon « $title » en trois petites étapes : de quoi parle-t-elle, que signifie-t-elle, et quel exemple peux-tu donner ?'];
      }
      if (level == 2) {
        return ['Explique simplement l’idée principale de « $title », puis dis à quoi elle sert.'];
      }
      return ['Sans regarder le cours, explique avec tes propres mots l’idée principale de cette leçon : $title, puis donne un exemple.'];
    }
    return points.asMap().entries.map((entry) {
      final index = entry.key;
      final point = entry.value;
      final level = _oralSupportLevel(index);
      if (level == 1) {
        return 'Décomposons cette notion ensemble : « $point ». Dis d’abord ce qu’elle signifie, puis à quoi elle sert, et termine par un exemple.';
      }
      if (level == 2) {
        return 'Prenons le temps de comprendre : « $point ». Explique cette idée, puis donne un exemple simple.';
      }
      return 'En autonomie, explique avec tes propres mots : $point. Ajoute un exemple pour montrer que tu as compris.';
    }).toList();
  }

  Future<void> _startOralRemediation() async {
    final weakest = _oralQuestionErrors.entries
        .where((entry) => entry.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (weakest.isEmpty) return;

    setState(() {
      _oralQuestionIndex = weakest.first.key;
      _oralAnswer = '';
      _oralFeedback = null;
      _oralNeedsRetry = false;
      _showOralHint = false;
    });
    await _askOralQuestion();
    if (!mounted) return;
    setState(() {
      _oralNeedsRetry = true;
      _showOralHint = true;
    });
  }

  Future<void> _askOralQuestion() async {
    if (_lesson == null) return;
    await _speech.stop();
    await _tts.stop();
    final questions = _oralQuestions();
    setState(() {
      _oralMode = true;
      _oralQuestionIndex = _oralQuestionIndex % questions.length;
      _oralAnswer = '';
      _oralFeedback = null;
      _showOralHint = false;
      _oralNeedsRetry = false;
      _recognized = '';
      _listening = false;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await _tts.setLanguage('fr-FR');
      await _applySavedTeacherVoice(prefs);
      await _tts.setSpeechRate((prefs.getDouble('proftogo_voice_rate') ?? .72).clamp(.5, 1.0).toDouble());
      await _tts.setPitch((prefs.getDouble('proftogo_voice_pitch') ?? 1.0).clamp(.75, 1.3).toDouble());
      await _tts.speak(questions[_oralQuestionIndex]);
    } catch (_) {}
  }

  Future<void> _listenToOralAnswer() async {
    await _tts.stop();
    setState(() { _oralMode = true; _oralAnswer = ''; _oralFeedback = null; _showOralHint = false; _oralNeedsRetry = false; });
    try {
      final available = await _speech.initialize(
        onStatus: (s) { if (mounted) setState(() => _listening = s == 'listening'); },
        onError: (_) { if (mounted) setState(() => _listening = false); },
      );
      if (!available) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reconnaissance vocale indisponible sur ce téléphone.')));
        return;
      }
      await _speech.listen(
        localeId: 'fr-FR',
        listenFor: const Duration(seconds: 35),
        pauseFor: const Duration(seconds: 5),
        onResult: _onResult,
      );
    } catch (_) {
      if (mounted) setState(() => _listening = false);
    }
  }

  String _oralHint() {
    final lesson = _lesson;
    if (lesson == null) {
      return 'Relis le passage étudié, repère une idée importante et explique-la avec une phrase simple.';
    }

    final points = lesson.keyPoints.where((point) => point.trim().isNotEmpty).toList();
    final point = points.isEmpty
        ? lesson.title
        : points[_oralQuestionIndex % points.length];
    final courseReminder = lesson.summary.trim().isNotEmpty
        ? lesson.summary.trim()
        : lesson.content.trim();
    final shortReminder = courseReminder.length > 280
        ? '${courseReminder.substring(0, 277).trimRight()}…'
        : courseReminder;

    final reminder = shortReminder.isEmpty
        ? ''
        : 'Rappel du cours : « $shortReminder »\n\n';
    // Les mots affichés sont des indices issus de la transcription, pas une note.
    final missing = _oralAnswer.trim().isEmpty
        ? <String>[]
        : OralAnswerEvaluator.missingWords(point, _oralAnswer, limit: 3);
    final focusedReminder = missing.isEmpty
        ? ''
        : 'Mots-clés non repérés dans la transcription : ${missing.join(', ')}. '
            'Revois-les dans le cours, puis explique leur idée avec tes propres mots. '
            'Le téléphone peut avoir oublié ou mal reconnu certains mots.\n\n';
    final errors = _oralQuestionErrors[_oralQuestionIndex] ?? 0;
    final guidedStep = errors >= 3
        ? 'Complète ces trois débuts de phrases : « Cette idée parle de… », '
            '« Cela signifie que… », « Un exemple est… ». Prends ton temps et réponds en une ou plusieurs phrases.'
        : errors == 2
            ? 'Avance en deux étapes : dis d’abord ce que cette idée signifie, puis explique à quoi elle sert ou ce qu’elle permet de comprendre.'
            : 'Relis cette idée, explique-la d’abord simplement, puis donne un exemple de la vie quotidienne.';
    final workedExample = 'Exemple guidé : « $point » signifie, avec mes mots, que… '
        'Dans une situation réelle, je peux observer cela lorsque… '
        'Cet exemple montre que… Complète ces trois débuts de phrases avec une idée du cours.';
    return '${reminder}${focusedReminder}Idée à retravailler : « $point ». '
        '$guidedStep\n\n$workedExample\n\n'
        'Tu peux répondre avec tes propres mots : le but est de comprendre, pas de réciter exactement.';
  }

  String _oralEvaluation(String answer) {
    final points = _lesson?.keyPoints ?? [];
    final target = points.isNotEmpty
        ? points[_oralQuestionIndex % points.length]
        : (_lesson?.summary ?? _lesson?.title ?? '');
    final score = OralAnswerEvaluator.score(target, answer);
    if (answer.trim().isEmpty || score == null) {
      return 'Je n’ai pas assez entendu ta réponse. Essaie de répondre avec une phrase complète.';
    }
    if (score >= 65) {
      return 'Bonne réponse ! Tu as retrouvé les idées et les mots-clés essentiels. Essaie maintenant d’expliquer cette notion avec tes propres mots.';
    }
    final missing = OralAnswerEvaluator.missingWords(target, answer);
    final clue = missing.isEmpty
        ? ''
        : ' Quelques mots du cours à revoir : ${missing.join(', ')}.';
    return 'Merci pour ta réponse. Le repérage des mots-clés est encore incomplet.$clue '
        'Cela ne signifie pas forcément que tu n’as pas compris : la transcription du téléphone peut aussi oublier des mots. '
        'Demande un indice, explique autrement et réessaie. Le professeur ne note pas ton accent.';
  }

  void _onResult(SpeechRecognitionResult result) {
    if (!mounted) return;
    setState(() {
      _recognized = result.recognizedWords;
      if (_oralMode) _oralAnswer = result.recognizedWords;
      if (result.finalResult) {
        _listening = false;
        if (_oralMode) {
          _oralFeedback = _oralEvaluation(_oralAnswer);
          _oralAttempts++;
          final target = _lesson?.keyPoints.isNotEmpty == true
              ? _lesson!.keyPoints[_oralQuestionIndex % _lesson!.keyPoints.length]
              : (_lesson?.summary ?? '');
          final oralScore = OralAnswerEvaluator.score(target, _oralAnswer) ?? 0;
          _oralNeedsRetry = oralScore < 65;
          if (_oralNeedsRetry) {
            _oralQuestionErrors[_oralQuestionIndex] =
                (_oralQuestionErrors[_oralQuestionIndex] ?? 0) + 1;
          } else {
            _oralQuestionErrors[_oralQuestionIndex] =
                ((_oralQuestionErrors[_oralQuestionIndex] ?? 0) - 1).clamp(0, 99);
          }
        } else {
          _feedback = _compare(_parts[_part], _recognized);
        }
      }
    });
    if (result.finalResult && !_oralMode) unawaited(_saveCurrentRecitation());
    if (result.finalResult && _oralMode && _lesson != null) {
      final target = _lesson!.keyPoints.isNotEmpty
          ? _lesson!.keyPoints[_oralQuestionIndex % _lesson!.keyPoints.length]
          : (_lesson!.summary.isNotEmpty ? _lesson!.summary : _lesson!.title);
      final score = OralAnswerEvaluator.score(target, _oralAnswer) ?? 0;
      unawaited(_saveOralQuestionResult(
        lessonId: _lesson!.id,
        questionIndex: _oralQuestionIndex,
        needsRetry: score < 65,
      ));
    }
  }

  /// Retient les mots porteurs de sens et neutralise quelques pluriels simples.
  /// Ce score reste un repère lexical, pas une note de prononciation ni une
  /// preuve automatique de compréhension.

  String _compare(String expected, String actual) {
    final score = OralAnswerEvaluator.score(expected, actual);
    if (score == null) return 'Je n’ai pas reçu assez de mots. Réessaie doucement.';
    if (score >= 85) return 'Très bonne répétition : environ $score % des mots importants ont été reconnus. Répète encore une fois pour mémoriser.';
    if (score >= 55) return 'Bon effort : environ $score % des mots importants ont été reconnus. Reprends le passage et réessaie.';
    return 'On recommence tranquillement : environ $score % des mots importants ont été reconnus. Écoute le professeur, puis lis phrase par phrase.';
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    if (!mounted) return;
    // Certains services vocaux ne renvoient pas de résultat final lors d'un
    // arrêt manuel. Dans ce cas, on conserve tout de même la difficulté.
    final shouldSaveOralResult =
        _oralMode && _oralAnswer.trim().isNotEmpty && _oralFeedback == null;
    final oralLessonId = _lesson?.id;
    final oralQuestionIndex = _oralQuestionIndex;
    final oralTarget = _lesson == null
        ? ''
        : (_lesson!.keyPoints.isNotEmpty
            ? _lesson!.keyPoints[_oralQuestionIndex % _lesson!.keyPoints.length]
            : (_lesson!.summary.isNotEmpty ? _lesson!.summary : _lesson!.title));
    final oralScore = shouldSaveOralResult
        ? (OralAnswerEvaluator.score(oralTarget, _oralAnswer) ?? 0)
        : 0;
    final oralNeedsRetry = shouldSaveOralResult && oralScore < 65;
    if (shouldSaveOralResult && oralLessonId != null) {
      final needsRetry = oralNeedsRetry;
      _oralQuestionErrors[oralQuestionIndex] = needsRetry
          ? (_oralQuestionErrors[oralQuestionIndex] ?? 0) + 1
          : ((_oralQuestionErrors[oralQuestionIndex] ?? 0) - 1).clamp(0, 99);
      unawaited(_saveOralQuestionResult(
        lessonId: oralLessonId,
        questionIndex: oralQuestionIndex,
        needsRetry: needsRetry,
      ));
    }
    setState(() {
      _listening = false;
      if (shouldSaveOralResult) _oralNeedsRetry = oralNeedsRetry;
      if (_oralMode && _oralAnswer.isNotEmpty) _oralFeedback = _oralEvaluation(_oralAnswer);
      else if (_recognized.isNotEmpty) _feedback = _compare(_parts[_part], _recognized);
    });
    if (!_oralMode) unawaited(_saveCurrentRecitation());
  }

  Future<void> _backToList() async {
    ++_lessonSelectionRequestId;
    await _tts.stop(); await _speech.stop();
    if (!mounted) return;
    setState(() { _lesson = null; _parts = []; _part = 0; _recognized = ''; _feedback = null; _speaking = false; _listening = false; _hideTextForRecitation = false; _oralMode = false; _oralAnswer = ''; _oralFeedback = null; });
  }

  @override
  void dispose() {
    ++_lessonSelectionRequestId;
    _authSubscription?.cancel();
    unawaited(_speech.cancel());
    unawaited(_tts.stop());
    super.dispose();
  }

  Widget _summaryChip(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: const Color(0xFF006A4E)),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final level = ref.watch(schoolLevelProvider);
    final track = ref.watch(schoolTrackProvider);
    final series = ref.watch(schoolSeriesProvider);
    final lessons = _lessons(level, track, series);
    return Scaffold(
      appBar: AppBar(
        leading: const ProfTogoMenuButton(),
        title: const Text('Apprendre mes cours'),
        actions: [_lesson == null ? const SizedBox.shrink() : IconButton(onPressed: _backToList, icon: const Icon(Icons.library_books_outlined), tooltip: 'Toutes les leçons')],
      ),
      body: _lesson == null
          ? ListView(padding: const EdgeInsets.all(16), children: [
              Card(color: const Color(0xFFE8F5EF), child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Row(children: [Icon(Icons.record_voice_over_rounded, size: 32, color: Color(0xFF006A4E)), SizedBox(width: 10), Expanded(child: Text('Ton professeur personnel', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)))]),
                  const SizedBox(height: 8),
                  Text('Choisis une leçon de ${level.label}. Écoute le professeur, lis à voix haute et répète les passages pour mieux mémoriser.'),
                ]),
              )),
              const SizedBox(height: 12),
              Text('${lessons.length} leçon(s) · ${level.label}', style: const TextStyle(fontWeight: FontWeight.bold)),
              if (_vocalDueParts.isNotEmpty && lessons.isNotEmpty)
                Builder(builder: (context) {
                  final dueLesson = _prioritizedLessons(lessons).firstWhere(
                    (lesson) => _lessonDuePartCount(lesson) > 0,
                    orElse: () => lessons.first,
                  );
                  final dueCount = _lessonDuePartCount(dueLesson);
                  return Card(
                    color: const Color(0xFFE8F5EF),
                    child: ListTile(
                      leading: const Icon(Icons.event_repeat_rounded, color: Color(0xFF006A4E), size: 30),
                      title: const Text('Révision vocale du jour', style: TextStyle(fontWeight: FontWeight.w900)),
                      subtitle: Text('$dueCount partie(s) à réviser dans « ${dueLesson.title} ». Le professeur espace les rappels selon tes résultats.'),
                      trailing: const Icon(Icons.play_arrow_rounded),
                      onTap: dueCount > 0 ? () => _choose(dueLesson) : null,
                    ),
                  );
                }),
              if (_vocalProgress.isNotEmpty && lessons.isNotEmpty)
                Builder(builder: (context) {
                  final prioritized = _prioritizedLessons(lessons);
                  final recommended = prioritized.first;
                  final weakCount = _lessonWeakPartCount(recommended);
                  return Card(
                    color: const Color(0xFFFFF4DF),
                    child: ListTile(
                      leading: const Icon(Icons.lightbulb_outline_rounded, color: Color(0xFF9A5B00)),
                      title: const Text('Conseil de ton professeur', style: TextStyle(fontWeight: FontWeight.w900)),
                      subtitle: Text(weakCount > 0
                        ? 'Reprends « ${recommended.title} » : $weakCount partie(s) restent à consolider.'
                        : 'Continue tes leçons. Les passages difficiles seront proposés ici après tes récitations.'),
                      trailing: const Icon(Icons.play_arrow_rounded),
                      onTap: weakCount > 0 ? () => _choose(recommended) : null,
                    ),
                  );
                }),
              if (lessons.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('Aucune leçon disponible pour cette classe et cette série pour le moment.'))),
              ..._prioritizedLessons(lessons).map((lesson) => Card(child: ListTile(
                leading: const CircleAvatar(backgroundColor: Color(0xFFE8F5EF), child: Icon(Icons.menu_book_rounded, color: Color(0xFF006A4E))),
                title: Text(lesson.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(_lessonWeakPartCount(lesson) > 0
                  ? '${lesson.summary} · ${_lessonWeakPartCount(lesson)} partie(s) à revoir'
                  : _lessonMasteredPartCount(lesson) > 0
                    ? '${lesson.summary} · ${_lessonMasteredPartCount(lesson)} partie(s) maîtrisée(s)'
                    : lesson.summary, maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _choose(lesson),
              ))),
              const Text('Les leçons correspondent à la classe, à la filière et à la série choisies dans ton profil.', style: TextStyle(color: Colors.grey, fontSize: 12)),
            ])
          : ListView(padding: const EdgeInsets.all(16), children: [
              Text(_lesson!.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              LinearProgressIndicator(value: (_part + 1) / _parts.length, minHeight: 7),
              const SizedBox(height: 6),
              Text('Partie ${_part + 1} sur ${_parts.length}', style: const TextStyle(color: Colors.grey)),
              Builder(builder: (context) {
                final saved = _vocalProgress['${_lesson!.id}::$_part'];
                final mastered = saved?['mastered'] == true;
                final lastScore = (saved?['lastScore'] as num?)?.toInt();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(children: [
                    Icon(mastered ? Icons.verified_rounded : Icons.replay_circle_filled_rounded,
                      size: 18, color: mastered ? Colors.green : Colors.orange.shade800),
                    const SizedBox(width: 6),
                    Expanded(child: Text(
                      mastered ? 'Partie maîtrisée : deux bonnes récitations sur des jours différents.'
                        : lastScore == null ? 'Pas encore évaluée : récite pour suivre tes progrès.'
                        : 'Dernier résultat : $lastScore % · à revoir pour consolider.',
                      style: TextStyle(fontSize: 12, color: mastered ? Colors.green.shade800 : Colors.grey.shade700),
                    )),
                  ]),
                );
              }),
              const SizedBox(height: 10),
              Builder(builder: (context) {
                final lesson = _lesson!;
                var masteredParts = 0;
                var reviewedParts = 0;
                var attemptedParts = 0;
                for (var i = 0; i < _parts.length; i++) {
                  final saved = _vocalProgress['${lesson.id}::$i'];
                  if (saved == null) continue;
                  attemptedParts++;
                  if (saved['mastered'] == true) {
                    masteredParts++;
                  } else {
                    reviewedParts++;
                  }
                }
                final remainingParts = (_parts.length - attemptedParts).clamp(0, _parts.length);
                final oralQuestions = _oralQuestions();
                final validOralIndexes = List<int>.generate(oralQuestions.length, (index) => index);
                final oralMastered = validOralIndexes.where((index) {
                  final review = _oralQuestionReviews[index];
                  return review != null &&
                      (review['successStreak'] is num
                          ? (review['successStreak'] as num).toInt()
                          : 0) >= 3 &&
                      review['isDue'] != true &&
                      (_oralQuestionErrors[index] ?? 0) == 0;
                }).length;
                final oralDue = validOralIndexes.where((index) =>
                    _oralQuestionReviews[index]?['isDue'] == true).length;
                final oralToStrengthen = validOralIndexes.where((index) =>
                    (_oralQuestionErrors[index] ?? 0) > 0 ||
                    _oralQuestionReviews[index]?['lastOutcome'] == 'retry').length;
                final oralDifficulties = _oralQuestionErrors.values.fold<int>(0, (sum, value) => sum + value);
                return Card(
                  color: const Color(0xFFE8F5EF),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(children: [
                          Icon(Icons.insights_rounded, color: Color(0xFF006A4E)),
                          SizedBox(width: 8),
                          Expanded(child: Text('Bilan de ta leçon', style: TextStyle(fontWeight: FontWeight.w900))),
                        ]),
                        const SizedBox(height: 10),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          _summaryChip('$masteredParts maîtrisée(s)', Icons.verified_rounded),
                          _summaryChip('$reviewedParts à consolider', Icons.replay_rounded),
                          _summaryChip('$remainingParts non évaluée(s)', Icons.menu_book_rounded),
                        ]),
                        const SizedBox(height: 10),
                        const Text('Mon bilan avec le professeur vocal',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 7),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          _summaryChip('$oralMastered bien mémorisée(s)', Icons.workspace_premium_rounded),
                          _summaryChip('$oralDue à revoir', Icons.event_repeat_rounded),
                          _summaryChip('$oralToStrengthen à renforcer', Icons.lightbulb_outline_rounded),
                        ]),
                        const SizedBox(height: 8),
                        Text(
                          oralMastered == oralQuestions.length
                              ? 'Bravo ! Toutes les notions ont été réussies plusieurs fois sur des jours différents. Continue les révisions pour les retenir.'
                              : 'Une notion est considérée comme bien mémorisée après trois réussites espacées sur des jours différents. Le professeur reprend les autres selon tes résultats.',
                          style: const TextStyle(fontSize: 12, height: 1.4)),
                        const SizedBox(height: 8),
                        Text('Questions orales traitées pendant cette séance : $_oralAttempts. '
                          'Difficultés encore enregistrées : $oralDifficulties.',
                          style: const TextStyle(fontSize: 13, height: 1.4)),
                        const SizedBox(height: 6),
                        Text(
                          _lessonDuePartCount(lesson) > 0
                            ? '${_lessonDuePartCount(lesson)} partie(s) sont prêtes pour une révision.'
                            : 'Le professeur proposera une prochaine révision selon tes résultats.',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF006A4E)),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),
              Card(
                color: const Color(0xFFF0F5FF),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Row(children: [
                      Icon(Icons.auto_awesome_rounded, color: Color(0xFF315B9A)),
                      SizedBox(width: 8),
                      Expanded(child: Text('Comprendre progressivement', style: TextStyle(fontWeight: FontWeight.w900))),
                    ]),
                    const SizedBox(height: 10),
                    Wrap(spacing: 6, runSpacing: 6, children: [
                      for (var stage = 0; stage < 3; stage++)
                        ChoiceChip(
                          label: Text(_explanationTitle(stage)),
                          selected: _explanationLevel == stage,
                          onSelected: (_) => setState(() => _explanationLevel = stage),
                        ),
                    ]),
                    const SizedBox(height: 10),
                    Text(_progressiveExplanation(_explanationLevel, level),
                      style: const TextStyle(fontSize: 15, height: 1.5)),
                    if (_explanationLevel == 2)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text('Relis les points essentiels, puis essaie de les expliquer sans regarder.',
                          style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF315B9A))),
                      ),
                  ]),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                color: _hideTextForRecitation ? const Color(0xFFF3F4F6) : null,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: _hideTextForRecitation
                      ? const Column(children: [
                          Icon(Icons.visibility_off_rounded, size: 34, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('Le cours est caché. Essaie de réciter cette partie de mémoire.', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        ])
                      : Text(_parts[_part], style: const TextStyle(fontSize: 18, height: 1.55)),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.psychology_alt_rounded, color: Color(0xFF006A4E)),
                title: const Text('Mode mémorisation', style: TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(_hideTextForRecitation ? 'Récite sans regarder le texte.' : 'Cache le texte pour tester ta mémoire.'),
                value: _hideTextForRecitation,
                onChanged: (value) => setState(() {
                  _hideTextForRecitation = value;
                  _recognized = '';
                  _feedback = null;
                }),
              ),
              if (_recognized.isNotEmpty && OralAnswerEvaluator.score(_parts[_part], _recognized) != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    const Icon(Icons.assessment_outlined, color: Color(0xFF006A4E)),
                    const SizedBox(width: 8),
                    Text('Mots-clés retrouvés : ${OralAnswerEvaluator.score(_parts[_part], _recognized)} %', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                ),
              FilledButton.icon(
                onPressed: _listening ? null : (_speaking ? () => _tts.stop() : _speak),
                icon: Icon(_speaking ? Icons.stop_circle : Icons.volume_up_rounded),
                label: Text(_speaking ? 'Arrêter le professeur' : '1. Écouter le professeur'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _listening ? _stopListening : _listen,
                icon: Icon(_listening ? Icons.stop_circle : Icons.mic),
                label: Text(_listening ? 'Arrêter ma lecture' : '2. Lire à voix haute'),
              ),
              if (_listening) const Padding(padding: EdgeInsets.all(10), child: Text('Je t’écoute… lis clairement, sans te presser.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF006A4E), fontWeight: FontWeight.bold))),
              if (_recognized.isNotEmpty) Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Ce que le téléphone a reconnu', style: TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 6), Text(_recognized)]))),
              if (_feedback != null) Card(color: const Color(0xFFE8F5EF), child: Padding(padding: const EdgeInsets.all(14), child: Text(_feedback!, style: const TextStyle(fontWeight: FontWeight.w600)))),
              const SizedBox(height: 16),
              Card(
                color: const Color(0xFFEAF1FF),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Row(children: [
                      Icon(Icons.record_voice_over_rounded, color: Color(0xFF254F91)),
                      SizedBox(width: 8),
                      Expanded(child: Text('Le professeur vérifie ta compréhension', style: TextStyle(fontWeight: FontWeight.w900))),
                    ]),
                    const SizedBox(height: 8),
                    const Text('Après avoir étudié le cours, réponds oralement à une question. Essaie d’expliquer l’idée avec tes propres mots.'),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5EF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _oralSupportLabel(_oralQuestionIndex % _oralQuestions().length),
                        style: const TextStyle(
                          color: Color(0xFF006A4E),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(_oralQuestions()[_oralQuestionIndex % _oralQuestions().length],
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: _askOralQuestion,
                      icon: const Icon(Icons.volume_up_rounded),
                      label: const Text('Écouter la question'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _listening ? _stopListening : _listenToOralAnswer,
                      icon: Icon(_listening && _oralMode ? Icons.stop_circle : Icons.mic),
                      label: Text(_listening && _oralMode ? 'Arrêter ma réponse' : 'Répondre au professeur'),
                    ),
                    if (_oralAnswer.isNotEmpty) Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('Ta réponse reconnue : $_oralAnswer'),
                    ),
                    if (_oralFeedback != null) Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(_oralFeedback!, style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    if (_oralNeedsRetry) Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        OutlinedButton.icon(
                          onPressed: () => setState(() => _showOralHint = !_showOralHint),
                          icon: const Icon(Icons.lightbulb_outline_rounded),
                          label: Text(_showOralHint ? 'Masquer l’explication' : 'Voir l’explication et l’exemple guidé'),
                        ),
                        if (_showOralHint) Text(_oralHint(), style: const TextStyle(height: 1.4)),
                        const SizedBox(height: 6),
                        FilledButton.icon(
                          onPressed: () async {
                            await _askOralQuestion();
                          },
                          icon: const Icon(Icons.replay_rounded),
                          label: const Text('Réécouter et réessayer'),
                        ),
                      ]),
                    ),
                    if (_oralQuestionReviews.values.any(
                      (review) => review['isDue'] == true,
                    ))
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '${_oralQuestionReviews.values.where((review) => review['isDue'] == true).length} question(s) à réviser aujourd’hui. Le professeur les proposera en priorité.',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF006A4E),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    if (_oralQuestionErrors.values.any((count) => count > 0))
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          '${_oralQuestionErrors.values.where((count) => count > 0).length} notion(s) à retravailler ; ${_oralQuestionErrors.values.fold<int>(0, (total, count) => total + count)} difficulté(s) encore enregistrée(s). Le professeur les reprendra en priorité.',
                          style: TextStyle(fontSize: 12, color: Colors.orange.shade900, fontWeight: FontWeight.w600),
                        ),
                      ),
                    if (_oralQuestionErrors.values.any((count) => count > 0))
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _startOralRemediation,
                            icon: const Icon(Icons.school_rounded),
                            label: const Text('Commencer le rattrapage ciblé'),
                          ),
                        ),
                      ),
                    TextButton.icon(
                      onPressed: () => setState(() {
                        final total = _oralQuestions().length;
                        // Priorité aux rappels arrivés à échéance, puis aux
                        // questions qui ont encore le plus d'erreurs.
                        _oralQuestionIndex = _nextOralQuestionIndex(total);
                        _oralAnswer = '';
                        _oralFeedback = null;
                        _oralNeedsRetry = false;
                        _showOralHint = false;
                        _oralMode = false;
                      }),
                      icon: const Icon(Icons.navigate_next_rounded),
                      label: const Text('Question suivante'),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: OutlinedButton(onPressed: _part == 0 ? null : () => setState(() { _part--; _recognized = ''; _feedback = null; }), child: const Text('Précédent'))),
                const SizedBox(width: 10),
                Expanded(child: FilledButton(onPressed: () => setState(() { _part = (_part + 1) % _parts.length; _recognized = ''; _feedback = null; _lastSavedRecitation = null; }), child: Text(_part + 1 < _parts.length ? 'Partie suivante' : 'Recommencer'))),
              ]),
              TextButton.icon(onPressed: _backToList, icon: const Icon(Icons.list_alt), label: const Text('Choisir une autre leçon')),
              const Text('La comparaison porte sur les mots reconnus par le service vocal du téléphone. Elle ne mesure pas parfaitement la prononciation.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey)),
            ]),
    );
  }
}
