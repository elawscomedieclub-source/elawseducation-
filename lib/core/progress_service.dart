import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cloud_progress_service.dart';
import 'reading_practice_service.dart';

class ProgressSnapshot {
  final Set<String> answeredExerciseIds;
  final Set<String> correctExerciseIds;
  final int xp;

  const ProgressSnapshot({
    required this.answeredExerciseIds,
    required this.correctExerciseIds,
    required this.xp,
  });
}

class ExerciseAttemptRecord {
  final String exerciseId;
  final String lessonId;
  final bool isCorrect;
  final DateTime timestamp;

  const ExerciseAttemptRecord({
    required this.exerciseId,
    required this.lessonId,
    required this.isCorrect,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'exerciseId': exerciseId,
    'lessonId': lessonId,
    'isCorrect': isCorrect,
    'timestamp': timestamp.toUtc().toIso8601String(),
  };

  factory ExerciseAttemptRecord.fromJson(Map<String, dynamic> json) {
    // Les anciennes sauvegardes ou données cloud peuvent contenir des types
    // inattendus. Une entrée mal formée ne doit pas interrompre le chargement
    // de tout l'historique de l'élève.
    final exerciseId = json['exerciseId'];
    final lessonId = json['lessonId'];
    final rawTimestamp = json['timestamp'];
    final timestamp = rawTimestamp is String
        ? DateTime.tryParse(rawTimestamp)?.toUtc()
        : null;
    return ExerciseAttemptRecord(
      exerciseId: exerciseId is String ? exerciseId : '',
      lessonId: lessonId is String ? lessonId : '',
      isCorrect: json['isCorrect'] is bool ? json['isCorrect'] as bool : false,
      timestamp: timestamp ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

class ProgressService {
  static Future<Map<String, dynamic>> _mergeLearningMap({
    required String kind,
    required Map<String, dynamic> local,
    required String? uid,
  }) async {
    if (uid == null || FirebaseAuth.instance.currentUser?.uid != uid) return local;
    try {
      final merged = await CloudProgressService.mergeLearningData(
        kind: kind,
        localData: local,
        expectedUid: uid,
      );
      if (FirebaseAuth.instance.currentUser?.uid != uid || merged == null) return local;
      return merged;
    } catch (_) {
      // L'apprentissage reste disponible hors connexion ; la prochaine lecture
      // retentera la fusion avec les données du compte.
      return local;
    }
  }

  // Les caches locaux sont séparés par UID. Le cache invité est indépendant
  // de tous les comptes connectés.
  static String localStorageKey(String base, String? uid) =>
      uid == null ? '${base}_guest' : '${base}_user_$uid';

  // Dernière leçon consultée : clé locale isolée par compte et par invité.
  static Future<void> saveLastLesson(String lessonId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    await prefs.setString(localStorageKey('proftogo_last_lesson', uid), lessonId);
  }

  static Future<String?> loadLastLesson() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return null;
    return prefs.getString(localStorageKey('proftogo_last_lesson', uid));
  }

  static Future<List<ExerciseAttemptRecord>> loadAttemptHistory() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return <ExerciseAttemptRecord>[];
    final raw = prefs.getStringList(localStorageKey('proftogo_attempt_history', uid)) ?? <String>[];
    var records = <ExerciseAttemptRecord>[];
    for (final item in raw) {
      try {
        final decoded = jsonDecode(item);
        if (decoded is Map<String, dynamic>) {
          final record = ExerciseAttemptRecord.fromJson(decoded);
          if (record.exerciseId.isNotEmpty && record.lessonId.isNotEmpty && record.timestamp.millisecondsSinceEpoch > 0) records.add(record);
        }
      } catch (_) {}
    }
    records.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    if (uid != null) {
      try {
        final merged = await CloudProgressService.mergeAttemptHistoryForCurrentUser(
          attempts: records.map((record) => record.toJson()).toList(),
          expectedUid: uid,
        );
        if (FirebaseAuth.instance.currentUser?.uid != uid) return <ExerciseAttemptRecord>[];
        if (merged != null) {
          records = merged
              .map(ExerciseAttemptRecord.fromJson)
              .where((record) =>
                  record.exerciseId.trim().isNotEmpty &&
                  record.lessonId.trim().isNotEmpty &&
                  record.timestamp.millisecondsSinceEpoch > 0)
              .toList()
            ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
          await prefs.setStringList(
            localStorageKey('proftogo_attempt_history', uid),
            records.map((record) => jsonEncode(record.toJson())).toList(),
          );
        }
      } catch (_) {
        // L'historique local reste disponible si le réseau est indisponible.
        if (FirebaseAuth.instance.currentUser?.uid != uid) {
          return <ExerciseAttemptRecord>[];
        }
      }
    }
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      return <ExerciseAttemptRecord>[];
    }
    return records;
  }

  /// Nettoie et conserve les 200 tentatives les plus récentes, même si
  /// une ancienne sauvegarde contient des entrées désordonnées ou invalides.
  static List<String> normalizeAttemptHistoryForStorage(List<String> raw) {
    final valid = <MapEntry<DateTime, String>>[];
    for (final encoded in raw) {
      try {
        final decoded = jsonDecode(encoded);
        if (decoded is! Map<String, dynamic>) continue;
        final record = ExerciseAttemptRecord.fromJson(decoded);
        if (record.exerciseId.isEmpty ||
            record.lessonId.isEmpty ||
            record.timestamp.millisecondsSinceEpoch <= 0) {
          continue;
        }
        valid.add(MapEntry(record.timestamp, encoded));
      } catch (_) {
        // Une entrée abîmée ne doit pas bloquer l'enregistrement des réponses.
      }
    }
    valid.sort((a, b) => a.key.compareTo(b.key));
    if (valid.length > 200) valid.removeRange(0, valid.length - 200);
    return valid.map((entry) => entry.value).toList();
  }

  /// Enregistre un jour d'apprentissage dès qu'une activité est réellement tentée.
  /// Les dates sont isolées par compte et les 365 dernières journées sont gardées.
  static Future<void> recordStudyDay({DateTime? date}) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    final now = date ?? DateTime.now();
    final day = '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final key = localStorageKey('proftogo_study_days', uid);
    final days = (prefs.getStringList(key) ?? <String>[]).toSet()..add(day);
    final sorted = days.toList()..sort();
    if (sorted.length > 365) sorted.removeRange(0, sorted.length - 365);
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    await prefs.setStringList(key, sorted);
  }

  /// Retourne uniquement les dates réellement enregistrées pour le compte courant.
  static Future<Set<String>> loadStudyDays() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return <String>{};
    return (prefs.getStringList(localStorageKey('proftogo_study_days', uid)) ?? <String>[]).toSet();
  }

  /// Progression du professeur vocal, séparée par UID et par partie de leçon.
  static Future<Map<String, Map<String, dynamic>>> loadVocalPartProgress() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return {};
    final raw = prefs.getString(localStorageKey('proftogo_vocal_part_progress', uid));
    Map<String, dynamic> decodedMap = {};
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) decodedMap = decoded;
      } catch (_) {}
    }
    final merged = await _mergeLearningMap(
      kind: 'vocal', local: decodedMap, uid: uid,
    );
    if (FirebaseAuth.instance.currentUser?.uid != uid) return {};
    await prefs.setString(
      localStorageKey('proftogo_vocal_part_progress', uid),
      jsonEncode(merged),
    );
    if (FirebaseAuth.instance.currentUser?.uid != uid) return {};
    return merged.map((key, value) => MapEntry(
      key, value is Map<String, dynamic> ? value : <String, dynamic>{},
    ));
  }

  /// Retourne les parties vocales dont la date de rappel est arrivée.
  static Future<Map<String, Map<String, dynamic>>> loadVocalPartsDueForReview({DateTime? now}) async {
    final progress = await loadVocalPartProgress();
    final reference = now ?? DateTime.now();
    final due = <String, Map<String, dynamic>>{};
    for (final entry in progress.entries) {
      final next = DateTime.tryParse(entry.value['nextReviewAt']?.toString() ?? '');
      if (next != null && !next.isAfter(reference)) due[entry.key] = entry.value;
    }
    return due;
  }

  /// Enregistre une récitation reconnue. Deux bons résultats (>=85 %) sur
  /// deux jours distincts sont nécessaires avant de déclarer une partie acquise.
  static Future<void> recordVocalRecitation({
    required String lessonId,
    required int partIndex,
    required int score,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    final all = await loadVocalPartProgress();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    final id = '$lessonId::$partIndex';
    final current = Map<String, dynamic>.from(all[id] ?? {});
    final attempts = (current['attempts'] is List)
        ? List<dynamic>.from(current['attempts'] as List)
        : <dynamic>[];
    final now = DateTime.now();
    final day = '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    attempts.add({'score': score.clamp(0, 100), 'day': day, 'at': now.toUtc().toIso8601String()});
    if (attempts.length > 20) attempts.removeRange(0, attempts.length - 20);
    // Les anciennes données peuvent contenir une valeur de score mal formée.
    // On les ignore plutôt que de faire échouer l'enregistrement vocal.
    final strongDays = attempts.where((item) =>
      item is Map && item['score'] is num && (item['score'] as num) >= 85
    ).map((item) => item['day']?.toString() ?? '').where((value) => value.isNotEmpty).toSet();
    final mastered = strongDays.length >= 2;
    final normalizedScore = score.clamp(0, 100);
    final intervalDays = mastered ? 14 : normalizedScore < 55 ? 1 : normalizedScore < 85 ? 3 : 7;
    final nextReviewAt = now.add(Duration(days: intervalDays));
    all[id] = {
      'attempts': attempts,
      'lastScore': normalizedScore,
      'bestScore': attempts.map((item) =>
        item is Map && item['score'] is num ? (item['score'] as num).toInt() : 0
      ).fold<int>(0, (a, b) => a > b ? a : b),
      'mastered': mastered,
      'reviewIntervalDays': intervalDays,
      'nextReviewAt': nextReviewAt.toUtc().toIso8601String(),
      'updatedAt': now.toUtc().toIso8601String(),
    };
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    await prefs.setString(localStorageKey('proftogo_vocal_part_progress', uid), jsonEncode(all));
    final merged = await _mergeLearningMap(kind: 'vocal', local: all, uid: uid);
    if (FirebaseAuth.instance.currentUser?.uid == uid) {
      await prefs.setString(
        localStorageKey('proftogo_vocal_part_progress', uid),
        jsonEncode(merged),
      );
    }
  }

  /// Difficultés des questions orales, conservées séparément pour chaque compte.
  static Future<Map<int, int>> loadOralQuestionErrors(String lessonId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return <int, int>{};
    final raw = prefs.getString(localStorageKey('proftogo_oral_question_errors', uid));
    try {
      Map<String, dynamic> decoded = {};
      if (raw != null) {
        final value = jsonDecode(raw);
        if (value is Map<String, dynamic>) decoded = value;
      }
      final merged = await _mergeLearningMap(
        kind: 'oralErrors', local: decoded, uid: uid,
      );
      if (FirebaseAuth.instance.currentUser?.uid != uid) return <int, int>{};
      await prefs.setString(
        localStorageKey('proftogo_oral_question_errors', uid),
        jsonEncode(merged),
      );
      final prefix = '$lessonId::';
      final result = <int, int>{};
      for (final entry in merged.entries) {
        if (!entry.key.startsWith(prefix)) continue;
        final index = int.tryParse(entry.key.substring(prefix.length));
        // Les anciennes données peuvent contenir une valeur inattendue.
        final count = entry.value is num ? (entry.value as num).toInt() : 0;
        if (index != null && count > 0) result[index] = count;
      }
      return result;
    } catch (_) {
      return <int, int>{};
    }
  }

  /// Charge le calendrier de révision des questions orales d'une leçon.
  /// Les résultats et rappels restent isolés par UID.
  static Future<Map<int, Map<String, dynamic>>> loadOralQuestionReviews(
    String lessonId, {
    DateTime? now,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return {};
    final raw = prefs.getString(
      localStorageKey('proftogo_oral_question_reviews', uid),
    );
    try {
      Map<String, dynamic> decoded = {};
      if (raw != null) {
        final value = jsonDecode(raw);
        if (value is Map<String, dynamic>) decoded = value;
      }
      final merged = await _mergeLearningMap(
        kind: 'oralReviews', local: decoded, uid: uid,
      );
      if (FirebaseAuth.instance.currentUser?.uid != uid) return {};
      await prefs.setString(
        localStorageKey('proftogo_oral_question_reviews', uid),
        jsonEncode(merged),
      );
      final prefix = '$lessonId::';
      final reference = now ?? DateTime.now();
      final result = <int, Map<String, dynamic>>{};
      for (final entry in merged.entries) {
        if (!entry.key.startsWith(prefix) ||
            entry.value is! Map<String, dynamic>) {
          continue;
        }
        final index = int.tryParse(entry.key.substring(prefix.length));
        if (index == null || index < 0) continue;
        final value = Map<String, dynamic>.from(
          entry.value as Map<String, dynamic>,
        );
        final next = DateTime.tryParse(
          value['nextReviewAt']?.toString() ?? '',
        );
        value['isDue'] = next == null || !next.isAfter(reference);
        result[index] = value;
      }
      return result;
    } catch (_) {
      return {};
    }
  }

  /// Enregistre une réponse orale et espace les rappels selon la régularité
  /// des réussites : 1, 3, 7, 14 puis 30 jours. Une même journée ne compte
  /// qu'une fois, même si le service vocal envoie deux événements finaux.
  static Future<void> recordOralQuestionResult({
    required String lessonId,
    required int questionIndex,
    required bool needsRetry,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;

    final errorsKey = localStorageKey('proftogo_oral_question_errors', uid);
    final errorsRaw = prefs.getString(errorsKey);
    Map<String, dynamic> errors = <String, dynamic>{};
    if (errorsRaw != null) {
      try {
        final decoded = jsonDecode(errorsRaw);
        if (decoded is Map<String, dynamic>) {
          errors = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }

    final reviewsKey = localStorageKey(
      'proftogo_oral_question_reviews',
      uid,
    );
    final reviewsRaw = prefs.getString(reviewsKey);
    Map<String, dynamic> reviews = <String, dynamic>{};
    if (reviewsRaw != null) {
      try {
        final decoded = jsonDecode(reviewsRaw);
        if (decoded is Map<String, dynamic>) {
          reviews = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }

    final id = '$lessonId::$questionIndex';
    final currentErrors = errors[id] is num
        ? (errors[id] as num).toInt()
        : 0;
    final previous = reviews[id] is Map
        ? Map<String, dynamic>.from(reviews[id] as Map)
        : <String, dynamic>{};
    final now = DateTime.now();
    final day = '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';

    var successStreak = previous['successStreak'] is num
        ? (previous['successStreak'] as num).toInt()
        : 0;
    var intervalDays = previous['intervalDays'] is num
        ? (previous['intervalDays'] as num).toInt()
        : 1;
    final lastResultDay = previous['lastResultDay']?.toString();
    final lastFailureDay = previous['lastFailureDay']?.toString();

    if (needsRetry) {
      successStreak = 0;
      intervalDays = 1;
      if (lastFailureDay != day) {
        final updatedErrors = currentErrors + 1;
        if (updatedErrors > 0) errors[id] = updatedErrors;
      }
      previous['lastFailureDay'] = day;
      previous['nextReviewAt'] = now.add(
        const Duration(days: 1),
      ).toUtc().toIso8601String();
    } else {
      if (currentErrors <= 1) {
        errors.remove(id);
      } else {
        errors[id] = currentErrors - 1;
      }
      if (lastResultDay != day) {
        successStreak = (successStreak + 1).clamp(0, 5);
        const intervals = <int>[1, 3, 7, 14, 30];
        intervalDays = intervals[successStreak - 1];
        previous['lastResultDay'] = day;
        previous['nextReviewAt'] = now.add(
          Duration(days: intervalDays),
        ).toUtc().toIso8601String();
      }
    }

    previous['successStreak'] = successStreak;
    previous['intervalDays'] = intervalDays;
    previous['lastOutcome'] = needsRetry ? 'retry' : 'success';
    previous['updatedAt'] = now.toUtc().toIso8601String();
    reviews[id] = previous;

    if (errors.length > 500) {
      final keys = errors.keys.toList()..sort();
      for (final oldKey in keys.take(errors.length - 500)) {
        errors.remove(oldKey);
      }
    }
    if (reviews.length > 500) {
      final keys = reviews.keys.toList()..sort();
      for (final oldKey in keys.take(reviews.length - 500)) {
        reviews.remove(oldKey);
      }
    }

    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    await prefs.setString(errorsKey, jsonEncode(errors));
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    await prefs.setString(reviewsKey, jsonEncode(reviews));
  }

  static Future<int> loadStudyDayCount() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return 0;
    final days = prefs.getStringList(localStorageKey('proftogo_study_days', uid)) ?? <String>[];
    return days.toSet().length;
  }

  static Future<void> recordAttempt({required String exerciseId, required String lessonId, required bool isCorrect}) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    await recordStudyDay();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    final key = localStorageKey('proftogo_attempt_history', uid);
    final raw = prefs.getStringList(key) ?? <String>[];
    raw.add(jsonEncode(ExerciseAttemptRecord(exerciseId: exerciseId, lessonId: lessonId, isCorrect: isCorrect, timestamp: DateTime.now().toUtc()).toJson()));
    final normalized = normalizeAttemptHistoryForStorage(raw);
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    await prefs.setStringList(key, normalized);
    if (uid != null) {
      try {
        final records = normalized.map((item) =>
          ExerciseAttemptRecord.fromJson(jsonDecode(item) as Map<String, dynamic>).toJson()
        ).toList();
        if (FirebaseAuth.instance.currentUser?.uid != uid) return;
        await CloudProgressService.mergeAttemptHistoryForCurrentUser(
          attempts: records,
          expectedUid: uid,
        );
      } catch (_) {
        // La tentative reste enregistrée localement si le cloud est indisponible.
      }
    }
  }

  // Les erreurs à revoir sont conservées séparément pour chaque compte.
  static Future<Set<String>> loadReviewExerciseIds() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return <String>{};
    return (prefs.getStringList(localStorageKey('proftogo_review_exercises', uid)) ?? []).toSet();
  }

  // Compte les erreurs successives pour repérer les notions qui résistent.
  // Ces données restent isolées par compte, comme le reste de la progression.
  static Future<Map<String, int>> loadWrongAttemptCounts() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return <String, int>{};
    final raw = prefs.getStringList(
          localStorageKey('proftogo_wrong_attempt_counts', uid),
        ) ??
        <String>[];
    final counts = <String, int>{};
    for (final entry in raw) {
      final separator = entry.lastIndexOf('|');
      if (separator <= 0) continue;
      final id = entry.substring(0, separator);
      final count = int.tryParse(entry.substring(separator + 1));
      if (count != null && count > 0) counts[id] = count;
    }
    return counts;
  }

  static Future<Map<String, int>> loadSkillDifficultyCounts() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return <String, int>{};
    final raw = prefs.getStringList(
          localStorageKey('proftogo_skill_difficulty_counts', uid),
        ) ??
        <String>[];
    final counts = <String, int>{};
    for (final entry in raw) {
      final separator = entry.lastIndexOf('|');
      if (separator <= 0) continue;
      final skillId = entry.substring(0, separator);
      final count = int.tryParse(entry.substring(separator + 1));
      if (count != null && count > 0) counts[skillId] = count;
    }
    return counts;
  }

  static Future<void> recordWrongAnswer(
    String exerciseId, {
    String? skillId,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    final reviewKey = localStorageKey('proftogo_review_exercises', uid);
    final ids = (prefs.getStringList(reviewKey) ?? []).toSet()..add(exerciseId);
    final countsKey = localStorageKey('proftogo_wrong_attempt_counts', uid);
    final counts = await loadWrongAttemptCounts();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    counts[exerciseId] = (counts[exerciseId] ?? 0) + 1;
    await prefs.setStringList(reviewKey, ids.toList()..sort());
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    final encoded = counts.entries
        .map((entry) => '${entry.key}|${entry.value}')
        .toList()
      ..sort();
    await prefs.setStringList(countsKey, encoded);

    // Tant que les questions ne sont pas toutes étiquetées par compétence,
    // la leçon sert de regroupement pédagogique provisoire.
    if (skillId != null && skillId.trim().isNotEmpty) {
      final skillCounts = await loadSkillDifficultyCounts();
      if (FirebaseAuth.instance.currentUser?.uid != uid) return;
      skillCounts[skillId] = (skillCounts[skillId] ?? 0) + 1;
      final skillKey = localStorageKey('proftogo_skill_difficulty_counts', uid);
      final skillEncoded = skillCounts.entries
          .map((entry) => '${entry.key}|${entry.value}')
          .toList()
        ..sort();
      await prefs.setStringList(skillKey, skillEncoded);
    }
  }

  static Future<void> clearReviewExercise(String exerciseId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    final key = localStorageKey('proftogo_review_exercises', uid);
    final ids = (prefs.getStringList(key) ?? []).toSet()..remove(exerciseId);
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    await prefs.setStringList(key, ids.toList()..sort());
  }


  // Difficultés déclarées volontairement par l'élève, distinctes des erreurs observées.
  static Future<void> recordLearningBarrier(String category) async {
    if (!{'lecture', 'comprehension', 'methode'}.contains(category)) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    final key = localStorageKey('proftogo_declared_learning_barriers', uid);
    final counts = await loadLearningBarrierCounts();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    counts[category] = (counts[category] ?? 0) + 1;
    final encoded = counts.entries.map((entry) => '${entry.key}|${entry.value}').toList()..sort();
    await prefs.setStringList(key, encoded);
  }

  static Future<Map<String, int>> loadLearningBarrierCounts() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return <String, int>{};
    final raw = prefs.getStringList(localStorageKey('proftogo_declared_learning_barriers', uid)) ?? <String>[];
    final counts = <String, int>{};
    for (final entry in raw) {
      final separator = entry.lastIndexOf('|');
      if (separator <= 0) continue;
      final count = int.tryParse(entry.substring(separator + 1));
      if (count != null && count > 0) counts[entry.substring(0, separator)] = count;
    }
    return counts;
  }

  static Future<ProgressSnapshot> load() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      return const ProgressSnapshot(
        answeredExerciseIds: <String>{},
        correctExerciseIds: <String>{},
        xp: 0,
      );
    }
    // Anciennes clés globales non liées à un compte : elles ne sont plus sûres.
    await prefs.remove('proftogo_answered_exercises');
    await prefs.remove('proftogo_correct_exercises');
    await prefs.remove('proftogo_total_xp');
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      return const ProgressSnapshot(
        answeredExerciseIds: <String>{},
        correctExerciseIds: <String>{},
        xp: 0,
      );
    }
    final answeredKey = localStorageKey('proftogo_answered_exercises', uid);
    final correctKey = localStorageKey('proftogo_correct_exercises', uid);
    final localCorrect = (prefs.getStringList(correctKey) ?? []).toSet();
    final local = ProgressSnapshot(
      answeredExerciseIds: (prefs.getStringList(answeredKey) ?? []).toSet(),
      correctExerciseIds: localCorrect,
      xp: localCorrect.length * 10,
    );

    if (uid == null) return local;

    try {
      // La transaction conserve les acquis déjà présents sur les autres appareils.
      final cloudMerge = await CloudProgressService.mergeForCurrentUser(
        answeredExerciseIds: local.answeredExerciseIds,
        correctExerciseIds: local.correctExerciseIds,
        expectedUid: uid,
      );
      if (FirebaseAuth.instance.currentUser?.uid != uid) {
        return const ProgressSnapshot(
          answeredExerciseIds: <String>{},
          correctExerciseIds: <String>{},
          xp: 0,
        );
      }
      if (cloudMerge == null) return local;
      final merged = ProgressSnapshot(
        answeredExerciseIds: cloudMerge.progress.answeredExerciseIds,
        correctExerciseIds: cloudMerge.progress.correctExerciseIds,
        xp: cloudMerge.progress.xp,
      );
      await _saveLocal(prefs, merged, uid);
      if (FirebaseAuth.instance.currentUser?.uid != uid) {
        return const ProgressSnapshot(
          answeredExerciseIds: <String>{},
          correctExerciseIds: <String>{},
          xp: 0,
        );
      }
      return merged;
    } catch (_) {
      if (FirebaseAuth.instance.currentUser?.uid != uid) {
        return const ProgressSnapshot(
          answeredExerciseIds: <String>{},
          correctExerciseIds: <String>{},
          xp: 0,
        );
      }
      return local;
    }
  }

  static Future<bool> recordAnswer({
    required String exerciseId,
    required bool isCorrect,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    await recordStudyDay();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return false;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return false;
    final answeredKey = localStorageKey('proftogo_answered_exercises', uid);
    final correctKey = localStorageKey('proftogo_correct_exercises', uid);
    final answered = (prefs.getStringList(answeredKey) ?? []).toSet();
    final correct = (prefs.getStringList(correctKey) ?? []).toSet();

    if (answered.contains(exerciseId) || !isCorrect) return false;

    answered.add(exerciseId);
    correct.add(exerciseId);
    final progress = ProgressSnapshot(
      answeredExerciseIds: answered,
      correctExerciseIds: correct,
      xp: correct.length * 10,
    );
    await _saveLocal(prefs, progress, uid);

    if (uid == null) return true;
    var earnedXp = true;
    try {
      if (FirebaseAuth.instance.currentUser?.uid != uid) return false;
      final cloudMerge = await CloudProgressService.mergeForCurrentUser(
        answeredExerciseIds: progress.answeredExerciseIds,
        correctExerciseIds: progress.correctExerciseIds,
        newlyCorrectExerciseId: exerciseId,
        expectedUid: uid,
      );
      if (FirebaseAuth.instance.currentUser?.uid != uid) return earnedXp;
      if (cloudMerge != null) {
        earnedXp = cloudMerge.newlyEarnedExercise;
        final merged = ProgressSnapshot(
          answeredExerciseIds: cloudMerge.progress.answeredExerciseIds,
          correctExerciseIds: cloudMerge.progress.correctExerciseIds,
          xp: cloudMerge.progress.xp,
        );
        await _saveLocal(prefs, merged, uid);
      }
    } catch (_) {
      // L'exercice reste utilisable si le cloud est momentanément indisponible.
    }
    return earnedXp;
  }

  /// Réinitialise la progression locale et cloud du compte courant uniquement.
  static Future<void> clearCurrentAccount() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    await prefs.remove(localStorageKey('proftogo_answered_exercises', uid));
    await prefs.remove(localStorageKey('proftogo_correct_exercises', uid));
    await prefs.remove(localStorageKey('proftogo_total_xp', uid));
    await prefs.remove(localStorageKey('proftogo_review_exercises', uid));
    await prefs.remove(localStorageKey('proftogo_wrong_attempt_counts', uid));
    await prefs.remove(localStorageKey('proftogo_skill_difficulty_counts', uid));
    await prefs.remove(localStorageKey('proftogo_attempt_history', uid));
    await prefs.remove(localStorageKey('proftogo_declared_learning_barriers', uid));
    await prefs.remove(localStorageKey('proftogo_last_lesson', uid));
    await prefs.remove(localStorageKey('proftogo_study_days', uid));
    await prefs.remove(localStorageKey('proftogo_vocal_part_progress', uid));
    // Les difficultés du professeur vocal doivent être effacées avec le reste
    // de la progression, sans toucher aux données des autres comptes.
    await prefs.remove(localStorageKey('proftogo_oral_question_errors', uid));
    await prefs.remove(localStorageKey('proftogo_oral_question_reviews', uid));
    await ReadingPracticeService.clearCurrentAccount(expectedUid: uid);
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    await prefs.remove('proftogo_answered_exercises');
    await prefs.remove('proftogo_correct_exercises');
    await prefs.remove('proftogo_total_xp');
    if (uid != null && FirebaseAuth.instance.currentUser?.uid == uid) {
      await CloudProgressService.clearForCurrentUser(expectedUid: uid);
    }
  }

  static ProgressSnapshot mergeSnapshots(
    ProgressSnapshot local,
    ProgressSnapshot cloud,
  ) {
    final correct = {...local.correctExerciseIds, ...cloud.correctExerciseIds};
    final answered = {
      ...local.answeredExerciseIds,
      ...cloud.answeredExerciseIds,
      ...correct,
    };
    return ProgressSnapshot(
      answeredExerciseIds: answered,
      correctExerciseIds: correct,
      xp: correct.length * 10,
    );
  }

  static Future<void> _saveLocal(
    SharedPreferences prefs,
    ProgressSnapshot progress,
    String? uid,
  ) async {
    await prefs.setStringList(
      localStorageKey('proftogo_answered_exercises', uid),
      progress.answeredExerciseIds.toList()..sort(),
    );
    await prefs.setStringList(
      localStorageKey('proftogo_correct_exercises', uid),
      progress.correctExerciseIds.toList()..sort(),
    );
    await prefs.setInt(localStorageKey('proftogo_total_xp', uid), progress.xp);
  }

}
