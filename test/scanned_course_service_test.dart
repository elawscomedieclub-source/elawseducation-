import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/core/scanned_course_service.dart';

void main() {
  group('ScannedCourseService', () {
    test('organizes notes while preserving their wording', () {
      const raw = 'LA RESPIRATION:\nLa respiration permet aux êtres vivants de prendre de l’oxygène.\nI. Les organes:\nLe nez et les poumons.';
      final organized = ScannedCourseService.organize(raw);
      expect(organized, contains('LA RESPIRATION'));
      expect(organized, contains('La respiration permet aux êtres vivants'));
      expect(organized, contains('Les organes'));
      expect(organized, contains('À retenir'));
    });

    test('normalizes line endings and repeated spaces', () {
      const raw = 'LE   SOL\r\n\r\nLe sol   contient de nombreux êtres vivants.';
      final organized = ScannedCourseService.organize(raw);
      expect(organized, contains('LE SOL'));
      expect(organized, contains('Le sol contient de nombreux êtres vivants.'));
      expect(organized, isNot(contains('\r')));
    });

    test('does not create questions for empty text or headings only', () {
      expect(ScannedCourseService.buildPracticeQuestions('   '), isEmpty);
      expect(ScannedCourseService.buildPracticeQuestions(
        'LES ANIMAUX\nI. LES MAMMIFÈRES\n--- Page 2 ---',
      ), isEmpty);
    });

    test('creates questions from real course sentences only', () {
      const raw = 'La photosynthèse permet aux plantes vertes de fabriquer leur matière organique.\nElle utilise la lumière du soleil.';
      final questions = ScannedCourseService.buildPracticeQuestions(raw);
      expect(questions, hasLength(2));
      expect(questions.first, contains('La photosynthèse permet aux plantes vertes'));
      expect(questions.first, contains('Explique avec tes propres mots'));
    });

    test('does not duplicate repeated sentences', () {
      const raw = 'La respiration permet aux êtres vivants de prendre de l’oxygène.\nLa respiration permet aux êtres vivants de prendre de l’oxygène.';
      expect(ScannedCourseService.buildPracticeQuestions(raw), hasLength(1));
    });

    test('rejects stale cloud results after an account switch', () {
      final source = File('lib/core/scanned_course_service.dart').readAsStringSync();
      expect(source, contains('if (FirebaseAuth.instance.currentUser?.uid != uid) {\n        return <ScannedCourse>[];'));
      expect(source, contains('if (FirebaseAuth.instance.currentUser != null) {\n      return <ScannedCourse>[];'));
    });

    test('keeps guest course writes separate if a user signs in mid-operation', () {
      final source = File('lib/core/scanned_course_service.dart').readAsStringSync();
      expect(source, contains('if (FirebaseAuth.instance.currentUser != null) return;'));
    });

    test('profile reads verify that the same account is still active', () {
      final source = File('lib/core/student_profile_cloud_service.dart').readAsStringSync();
      expect(source, contains('if (FirebaseAuth.instance.currentUser?.uid != uid) return null;'));
    });

    test('profile writes remain bound to the captured account UID', () {
      final source = File('lib/core/student_profile_cloud_service.dart').readAsStringSync();
      expect(RegExp(r'_documentForUid\(uid\)').allMatches(source).length, 4);
      expect(RegExp(r'if \(FirebaseAuth\.instance\.currentUser\?\.uid != uid\) return;').allMatches(source).length, greaterThanOrEqualTo(4));
    });

    test('shared course requests stop after an account change', () {
      final source = File('lib/core/shared_course_contribution_service.dart').readAsStringSync();
      expect(source, contains("final uid = user.uid;"));
      expect(RegExp(r'FirebaseAuth\.instance\.currentUser\?\.uid != uid').allMatches(source).length, greaterThanOrEqualTo(4));
      expect(source, contains('Session modifiée.'));
    });

    test('evaluation cloud operations stay bound to the captured account UID', () {
      final source = File('lib/core/evaluation_service.dart').readAsStringSync();
      expect(source, contains(".doc(uid)\n        .collection('evaluations')"));
      expect(source, contains('if (FirebaseAuth.instance.currentUser?.uid != uid) {\n          return <EvaluationRecord>[];'));
      expect(source, contains('if (FirebaseAuth.instance.currentUser?.uid != uid) return;'));
    });

    test('attempt history writes use the UID captured before the transaction', () {
      final source = File('lib/core/cloud_progress_service.dart').readAsStringSync();
      expect(source, contains('_progressDocumentForUid(user.uid)'));
      expect(source, contains('static DocumentReference<Map<String, dynamic>> _progressDocumentForUid(\n    String uid,'));
      expect(source, isNot(contains('static DocumentReference<Map<String, dynamic>>? _progressDocument()')));
    });

    test('progress loaders reject stale results after an account switch', () {
      final source = File('lib/core/progress_service.dart').readAsStringSync();
      expect(source, contains('if (FirebaseAuth.instance.currentUser?.uid != uid) {\n      return <ExerciseAttemptRecord>[];'));
      expect(source, contains('if (FirebaseAuth.instance.currentUser?.uid != uid) return {};'));
      expect(source, contains('if (FirebaseAuth.instance.currentUser?.uid != uid) {\n        return const ProgressSnapshot('));
    });

    test('reading practice loaders reject results from a previous account', () {
      final source = File('lib/core/reading_practice_service.dart').readAsStringSync();
      expect(source, contains('await _syncCloud(prefs, uid);\n    if (FirebaseAuth.instance.currentUser?.uid != uid) return <int>{};'));
      expect(source, contains('await _syncCloud(prefs, uid);\n    if (FirebaseAuth.instance.currentUser?.uid != uid) return 0;'));
      expect(source, contains("return {'total': 0, 'correct': 0};"));
    });

    test('reading attempts stop when the active account changes mid-write', () {
      final source = File('lib/core/reading_practice_service.dart').readAsStringSync();
      expect(source, contains("await prefs.setInt(attemptKey, (prefs.getInt(attemptKey) ?? 0) + 1);\n    // L'utilisateur peut changer de compte pendant l'écriture locale.\n    // Ne pas poursuivre une opération pédagogique après la fin de cette session.\n    if (FirebaseAuth.instance.currentUser?.uid != uid) return;"));
    });
  });
}
