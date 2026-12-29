import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'cloud_progress_service.dart';

/// Progression de l'atelier de lecture, isolée pour chaque compte.
String readingPracticeStorageKeyForUid(String base, String? uid) =>
    uid == null ? '${base}_guest' : '${base}_user_$uid';

class ReadingPracticeService {
  static Future<void> _syncCloud(SharedPreferences prefs, String? uid) async {
    if (uid == null || FirebaseAuth.instance.currentUser?.uid != uid) return;
    final suffix = '_user_' + uid;
    final data = <String, dynamic>{
      'stages': prefs.getStringList(_key('proftogo_reading_stages', uid)) ?? <String>[],
      'attempts': prefs.getInt(_key('proftogo_reading_attempts', uid)) ?? 0,
    };
    for (var stage = 0; stage < 4; stage++) {
      data['wrong_' + stage.toString()] =
          prefs.getInt(_key('proftogo_reading_stage_' + stage.toString() + '_wrong', uid)) ?? 0;
    }
    const prefix = 'proftogo_reading_comprehension_';
    for (final key in prefs.getKeys().where((key) =>
        key.startsWith(prefix) && key.endsWith(suffix))) {
      final shortKey = key.substring(prefix.length, key.length - suffix.length);
      final value = prefs.getInt(key);
      if (value != null) data['comprehension_' + shortKey] = value;
    }
    try {
      final merged = await CloudProgressService.mergeLearningData(
        kind: 'reading',
        localData: data,
        expectedUid: uid,
      );
      if (merged == null || FirebaseAuth.instance.currentUser?.uid != uid) return;
      final stages = merged['stages'];
      if (stages is List) {
        await prefs.setStringList(
          _key('proftogo_reading_stages', uid),
          stages.whereType<String>().toList(),
        );
      }
      for (final entry in merged.entries) {
        if (entry.value is! num) continue;
        if (entry.key == 'attempts') {
          await prefs.setInt(_key('proftogo_reading_attempts', uid), (entry.value as num).toInt());
        } else if (entry.key.startsWith('wrong_')) {
          final stage = int.tryParse(entry.key.substring(6));
          if (stage != null && stage >= 0 && stage < 4) {
            await prefs.setInt(_key('proftogo_reading_stage_' + stage.toString() + '_wrong', uid),
                (entry.value as num).toInt());
          }
        } else if (entry.key.startsWith('comprehension_')) {
          final shortKey = entry.key.substring('comprehension_'.length);
          await prefs.setInt(_key(prefix + shortKey, uid), (entry.value as num).toInt());
        }
        if (FirebaseAuth.instance.currentUser?.uid != uid) return;
      }
    } catch (_) {
      // Le mode hors connexion reste fonctionnel ; la prochaine lecture retentera.
    }
  }

  static String _key(String base, String? uid) =>
      readingPracticeStorageKeyForUid(base, uid);

  static Future<Set<int>> loadCompletedStages() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return <int>{};
    await _syncCloud(prefs, uid);
    if (FirebaseAuth.instance.currentUser?.uid != uid) return <int>{};
    final values = prefs.getStringList(_key('proftogo_reading_stages', uid)) ?? [];
    return values.map(int.tryParse).whereType<int>().toSet();
  }

  static Future<int> loadAttemptCount() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return 0;
    await _syncCloud(prefs, uid);
    if (FirebaseAuth.instance.currentUser?.uid != uid) return 0;
    return prefs.getInt(_key('proftogo_reading_attempts', uid)) ?? 0;
  }

  /// Nombre de réponses fausses par étape (clés "0" à "3").
  static Future<Map<int, int>> loadStageWrongCounts() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return <int, int>{};
    await _syncCloud(prefs, uid);
    if (FirebaseAuth.instance.currentUser?.uid != uid) return <int, int>{};
    final result = <int, int>{};
    for (var stage = 0; stage < 4; stage++) {
      final count = prefs.getInt(_key('proftogo_reading_stage_${stage}_wrong', uid)) ?? 0;
      if (count > 0) result[stage] = count;
    }
    return result;
  }

  /// Enregistre les réponses par compte et par niveau scolaire.
  static Future<void> recordComprehensionAttempt({
    required bool isCorrect,
    required String levelKey,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    final totalKey = _key('proftogo_reading_comprehension_${levelKey}_total', uid);
    final correctKey = _key('proftogo_reading_comprehension_${levelKey}_correct', uid);
    await prefs.setInt(totalKey, (prefs.getInt(totalKey) ?? 0) + 1);
    if (isCorrect && FirebaseAuth.instance.currentUser?.uid == uid) {
      await prefs.setInt(correctKey, (prefs.getInt(correctKey) ?? 0) + 1);
    }
    await _syncCloud(prefs, uid);
  }

  static Future<Map<String, int>> loadComprehensionStats({
    required String levelKey,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      return {'total': 0, 'correct': 0};
    }
    await _syncCloud(prefs, uid);
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      return {'total': 0, 'correct': 0};
    }
    return {
      'total': prefs.getInt(_key('proftogo_reading_comprehension_${levelKey}_total', uid)) ?? 0,
      'correct': prefs.getInt(_key('proftogo_reading_comprehension_${levelKey}_correct', uid)) ?? 0,
    };
  }

  static Future<void> recordAttempt({
    required int stageIndex,
    required bool isCorrect,
  }) async {
    if (stageIndex < 0 || stageIndex > 3) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    final attemptKey = _key('proftogo_reading_attempts', uid);
    await prefs.setInt(attemptKey, (prefs.getInt(attemptKey) ?? 0) + 1);
    // L'utilisateur peut changer de compte pendant l'écriture locale.
    // Ne pas poursuivre une opération pédagogique après la fin de cette session.
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    if (!isCorrect) {
      final wrongKey = _key('proftogo_reading_stage_${stageIndex}_wrong', uid);
      await prefs.setInt(wrongKey, (prefs.getInt(wrongKey) ?? 0) + 1);
      await _syncCloud(prefs, uid);
      return;
    }
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    final stageKey = _key('proftogo_reading_stages', uid);
    final completed = (prefs.getStringList(stageKey) ?? []).toSet()
      ..add(stageIndex.toString());
    await prefs.setStringList(stageKey, completed.toList()..sort());
    await _syncCloud(prefs, uid);
  }

  /// Efface aussi les données de l'atelier de lecture du compte courant.
  /// Les statistiques de compréhension peuvent avoir plusieurs clés de niveau :
  /// elles sont donc repérées par leur préfixe et le suffixe UID.
  static Future<void> clearCurrentAccount({String? expectedUid}) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (expectedUid != null && uid != expectedUid) return;
    final prefs = await SharedPreferences.getInstance();
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;

    final fixedKeys = <String>[
      _key('proftogo_reading_stages', uid),
      _key('proftogo_reading_attempts', uid),
      for (var stage = 0; stage < 4; stage++)
        _key('proftogo_reading_stage_${stage}_wrong', uid),
    ];
    for (final key in fixedKeys) {
      await prefs.remove(key);
      if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    }

    final suffix = uid == null ? '_guest' : '_user_$uid';
    final comprehensionKeys = prefs.getKeys().where((key) =>
        key.startsWith('proftogo_reading_comprehension_') &&
        key.endsWith(suffix)).toList();
    for (final key in comprehensionKeys) {
      await prefs.remove(key);
      if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    }
  }

}
