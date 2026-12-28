import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CloudProgressData {
  final Set<String> answeredExerciseIds;
  final Set<String> correctExerciseIds;
  final int xp;

  const CloudProgressData({
    required this.answeredExerciseIds,
    required this.correctExerciseIds,
    required this.xp,
  });
}

class CloudProgressMergeResult {
  final CloudProgressData progress;
  final bool newlyEarnedExercise;

  const CloudProgressMergeResult({
    required this.progress,
    required this.newlyEarnedExercise,
  });
}

/// Sauvegarde cloud privée de la progression de l'élève connecté.
class CloudProgressService {
  static DocumentReference<Map<String, dynamic>>? _progressDocument() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('progress')
        .doc('main');
  }

  /// Renvoie null si l'élève n'est pas connecté ou si aucune sauvegarde n'existe.
  static Future<CloudProgressData?> loadForCurrentUser({
    String? expectedUid,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || (expectedUid != null && user.uid != expectedUid)) {
      return null;
    }
    final document = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('progress')
        .doc('main');

    final snapshot = await document.get();
    if (FirebaseAuth.instance.currentUser?.uid != user.uid) return null;
    if (!snapshot.exists) return null;

    final data = snapshot.data();
    if (data == null || FirebaseAuth.instance.currentUser?.uid != user.uid) {
      return null;
    }

    final answered = data['answeredExerciseIds'];
    final correct = data['correctExerciseIds'];
    final xp = data['xp'];

    return CloudProgressData(
      answeredExerciseIds: answered is List
          ? answered.whereType<String>().toSet()
          : <String>{},
      correctExerciseIds: correct is List
          ? correct.whereType<String>().toSet()
          : <String>{},
      xp: xp is int && xp >= 0 ? xp : 0,
    );
  }

  /// Fusion pure des données locales et distantes, testable sans Firebase.
  /// Les compteurs gardent le maximum, les listes sont réunies et les fiches
  /// conservent le résultat le plus récent tout en fusionnant les tentatives.
  static Map<String, dynamic> mergeLearningMaps({
    required Map<String, dynamic> cloudData,
    required Map<String, dynamic> localData,
  }) {
    final merged = Map<String, dynamic>.from(cloudData);
    for (final entry in localData.entries) {
      final old = merged[entry.key];
      final incoming = entry.value;
      if (old is num && incoming is num) {
        merged[entry.key] = old > incoming ? old : incoming;
      } else if (old is List && incoming is List) {
        final values = <String, dynamic>{};
        for (final item in [...old, ...incoming]) {
          values[item.toString()] = item;
        }
        merged[entry.key] = values.values.toList();
      } else if (old is Map && incoming is Map) {
        final oldMap = Map<String, dynamic>.from(old);
        final newMap = Map<String, dynamic>.from(incoming);
        final oldDate = DateTime.tryParse(oldMap['updatedAt']?.toString() ?? '');
        final newDate = DateTime.tryParse(newMap['updatedAt']?.toString() ?? '');
        final latest = (oldDate != null && newDate != null && newDate.isAfter(oldDate))
            ? newMap : oldMap;
        final combined = <String, dynamic>{...oldMap, ...newMap};
        if (oldMap['attempts'] is List || newMap['attempts'] is List) {
          final attempts = <String, dynamic>{};
          for (final item in [
            ...(oldMap['attempts'] is List ? oldMap['attempts'] as List : const []),
            ...(newMap['attempts'] is List ? newMap['attempts'] as List : const []),
          ]) {
            attempts[item.toString()] = item;
          }
          final values = attempts.values.toList()
            ..sort((a, b) {
              final aAt = a is Map ? DateTime.tryParse(a['at']?.toString() ?? '') : null;
              final bAt = b is Map ? DateTime.tryParse(b['at']?.toString() ?? '') : null;
              return (aAt ?? DateTime.fromMillisecondsSinceEpoch(0))
                  .compareTo(bAt ?? DateTime.fromMillisecondsSinceEpoch(0));
            });
          if (values.length > 50) values.removeRange(0, values.length - 50);
          combined['attempts'] = values;
        }
        final oldBest = oldMap['bestScore'];
        final newBest = newMap['bestScore'];
        if (oldBest is num || newBest is num) {
          combined['bestScore'] = (oldBest is num && newBest is num)
              ? (oldBest > newBest ? oldBest : newBest)
              : (oldBest is num ? oldBest : newBest);
        }
        combined['mastered'] = oldMap['mastered'] == true || newMap['mastered'] == true;
        // Les champs représentant le dernier résultat viennent de la fiche
        // la plus récente, tandis que l'historique reste fusionné.
        for (final key in ['lastScore', 'reviewIntervalDays', 'nextReviewAt', 'updatedAt', 'successStreak', 'intervalDays', 'lastResultDay', 'lastFailureDay', 'lastOutcome']) {
          if (latest.containsKey(key)) combined[key] = latest[key];
        }
        merged[entry.key] = combined;
      } else if (old == null) {
        merged[entry.key] = incoming;
      } else if (incoming is String && old is String && incoming.length > old.length) {
        merged[entry.key] = incoming;
      }
    }
    return merged;
  }

  /// Charge un ensemble de données pédagogiques complémentaires isolé par type.
  static Future<Map<String, dynamic>> loadLearningData({
    required String kind,
    String? expectedUid,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || (expectedUid != null && user.uid != expectedUid)) return {};
    if (!const {'vocal', 'oralErrors', 'oralReviews', 'reading'}.contains(kind)) return {};
    final ref = FirebaseFirestore.instance.collection('users').doc(user.uid)
        .collection('learning').doc(kind);
    final snapshot = await ref.get();
    if (FirebaseAuth.instance.currentUser?.uid != user.uid || !snapshot.exists) return {};
    final raw = snapshot.data()?['data'];
    return raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
  }

  /// Fusionne les acquis locaux avec ceux du cloud sans remplacer les données
  /// plus récentes d'un autre appareil. Les compteurs prennent le maximum,
  /// les listes sont réunies et les fiches utilisent leur champ updatedAt.
  static Future<Map<String, dynamic>?> mergeLearningData({
    required String kind,
    required Map<String, dynamic> localData,
    String? expectedUid,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || (expectedUid != null && user.uid != expectedUid)) return null;
    if (!const {'vocal', 'oralErrors', 'oralReviews', 'reading'}.contains(kind)) return null;
    final ref = FirebaseFirestore.instance.collection('users').doc(user.uid)
        .collection('learning').doc(kind);
    return FirebaseFirestore.instance.runTransaction<Map<String, dynamic>>((tx) async {
      if (FirebaseAuth.instance.currentUser?.uid != user.uid) {
        throw StateError('Compte modifié pendant la synchronisation.');
      }
      final snap = await tx.get(ref);
      final raw = snap.data()?['data'];
      final raw = snap.data()?['data'];
      final cloudData = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
      final merged = mergeLearningMaps(
        cloudData: cloudData,
        localData: localData,
      );
      if (FirebaseAuth.instance.currentUser?.uid != user.uid) {
        throw StateError('Compte modifié avant la sauvegarde.');
      }
      tx.set(ref, {'data': merged, 'updatedAt': FieldValue.serverTimestamp()});
      return merged;
    });
  }

  /// Efface uniquement la progression cloud de l'élève actuellement connecté.
  static Future<void> clearForCurrentUser({String? expectedUid}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || (expectedUid != null && user.uid != expectedUid)) return;
    final document = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('progress')
        .doc('main');
    if (FirebaseAuth.instance.currentUser?.uid != user.uid) return;
    await document.delete();
  }

  /// Fusionne les acquis avec une transaction pour éviter qu'une sauvegarde
  /// provenant d'un autre appareil écrase les exercices déjà validés.
  static Future<CloudProgressMergeResult?> mergeForCurrentUser({
    required Set<String> answeredExerciseIds,
    required Set<String> correctExerciseIds,
    String? newlyCorrectExerciseId,
    String? expectedUid,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || (expectedUid != null && user.uid != expectedUid)) {
      return null;
    }
    final document = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('progress')
        .doc('main');

    return FirebaseFirestore.instance.runTransaction<CloudProgressMergeResult>(
      (transaction) async {
        if (FirebaseAuth.instance.currentUser?.uid != user.uid) {
          throw StateError('Compte modifié pendant la synchronisation.');
        }
        final snapshot = await transaction.get(document);
        final data = snapshot.data() ?? <String, dynamic>{};
        final oldAnswered = data['answeredExerciseIds'];
        final oldCorrect = data['correctExerciseIds'];
        final mergedCorrect = <String>{
          ...(oldCorrect is List ? oldCorrect.whereType<String>() : <String>[]),
          ...correctExerciseIds,
        };
        final mergedAnswered = <String>{
          ...(oldAnswered is List ? oldAnswered.whereType<String>() : <String>[]),
          ...answeredExerciseIds,
          ...mergedCorrect,
        };
        final newlyEarned = newlyCorrectExerciseId != null &&
            !((oldCorrect is List)
                ? oldCorrect.whereType<String>().contains(newlyCorrectExerciseId)
                : false);

        if (FirebaseAuth.instance.currentUser?.uid != user.uid) {
          throw StateError('Compte modifié avant la sauvegarde.');
        }
        // Préserve l'historique des tentatives déjà synchronisé sur ce document.
        transaction.set(document, {
          'answeredExerciseIds': mergedAnswered.toList()..sort(),
          'correctExerciseIds': mergedCorrect.toList()..sort(),
          'xp': mergedCorrect.length * 10,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        return CloudProgressMergeResult(
          progress: CloudProgressData(
            answeredExerciseIds: mergedAnswered,
            correctExerciseIds: mergedCorrect,
            xp: mergedCorrect.length * 10,
          ),
          newlyEarnedExercise: newlyEarned,
        );
      },
    );
  }

  /// Fusionne les tentatives de l'élève connecté entre ses appareils.
  /// Une tentative est identifiée par exercice, date et résultat ; seules les
  /// 200 plus récentes sont conservées pour limiter la taille du document.
  static Future<List<Map<String, dynamic>>?> mergeAttemptHistoryForCurrentUser({
    required List<Map<String, dynamic>> attempts,
    String? expectedUid,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || (expectedUid != null && user.uid != expectedUid)) {
      return null;
    }
    final document = _progressDocument();
    if (document == null) return null;

    return FirebaseFirestore.instance.runTransaction<List<Map<String, dynamic>>>(
      (transaction) async {
        // Un changement de compte pendant une transaction ne doit jamais
        // transférer l'historique de l'ancien élève vers le nouveau compte.
        if (FirebaseAuth.instance.currentUser?.uid != user.uid) {
          throw StateError('Compte modifié pendant la synchronisation.');
        }
        final snapshot = await transaction.get(document);
        final data = snapshot.data() ?? <String, dynamic>{};
        final stored = data['attemptHistory'];
        final combined = <String, Map<String, dynamic>>{};

        void addAttempt(dynamic value) {
          if (value is! Map) return;
          final attempt = Map<String, dynamic>.from(value);
          final exerciseId = attempt['exerciseId'];
          final lessonId = attempt['lessonId'];
          final timestamp = attempt['timestamp'];
          final isCorrect = attempt['isCorrect'];
          if (exerciseId is! String || exerciseId.isEmpty ||
              lessonId is! String || lessonId.isEmpty ||
              timestamp is! String || DateTime.tryParse(timestamp) == null ||
              isCorrect is! bool) return;
          final key = '$exerciseId|$timestamp|$isCorrect';
          combined[key] = {
            'exerciseId': exerciseId,
            'lessonId': lessonId,
            'timestamp': timestamp,
            'isCorrect': isCorrect,
          };
        }

        if (stored is List) {
          for (final attempt in stored) {
            addAttempt(attempt);
          }
        }
        for (final attempt in attempts) {
          addAttempt(attempt);
        }

        final merged = combined.values.toList()
          ..sort((a, b) => DateTime.parse(b['timestamp'] as String)
              .compareTo(DateTime.parse(a['timestamp'] as String)));
        if (merged.length > 200) merged.removeRange(200, merged.length);

        if (FirebaseAuth.instance.currentUser?.uid != user.uid) {
          throw StateError('Compte modifié avant la sauvegarde.');
        }
        final storedAnswered = data['answeredExerciseIds'];
        final storedCorrect = data['correctExerciseIds'];
        final answeredIds = <String>{
          ...(storedAnswered is List
              ? storedAnswered.whereType<String>()
              : <String>[]),
        };
        final correctIds = <String>{
          ...(storedCorrect is List
              ? storedCorrect.whereType<String>()
              : <String>[]),
        };
        answeredIds.addAll(correctIds);

        // Le premier historique peut être créé avant la première réponse.
        // Inclure les champs obligatoires des règles Firestore évite un refus
        // lors de la création initiale du document de progression.
        transaction.set(document, {
          'answeredExerciseIds': answeredIds.toList()..sort(),
          'correctExerciseIds': correctIds.toList()..sort(),
          'xp': data['xp'] is int && (data['xp'] as int) >= 0
              ? data['xp']
              : correctIds.length * 10,
          'updatedAt': FieldValue.serverTimestamp(),
          'attemptHistory': merged,
          'attemptHistoryUpdatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        return merged;
      },
    );
  }

  /// Enregistre uniquement les données pédagogiques de progression.
  static Future<void> saveForCurrentUser({
    required Set<String> answeredExerciseIds,
    required Set<String> correctExerciseIds,
    required int xp,
    String? expectedUid,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || (expectedUid != null && user.uid != expectedUid)) return;
    final document = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('progress')
        .doc('main');
    if (FirebaseAuth.instance.currentUser?.uid != user.uid) return;

    // Une mise à jour de progression ne doit pas effacer l'historique des tentatives.
    await document.set({
      'answeredExerciseIds': answeredExerciseIds.toList()..sort(),
      'correctExerciseIds': correctExerciseIds.toList()..sort(),
      'xp': xp < 0 ? 0 : xp,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
