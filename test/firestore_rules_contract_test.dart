import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Firestore rules accept optional chapter metadata saved by evaluations', () {
    final rules = File('firestore.rules').readAsStringSync();

    expect(rules, contains("'chapterId'"));
    expect(rules, contains("'chapterTitle'"));
    expect(rules, contains("request.resource.data.chapterId is string"));
    expect(rules, contains("request.resource.data.chapterTitle is string"));
    expect(rules, contains("request.resource.data.chapterId.size() <= 160"));
    expect(rules, contains("request.resource.data.chapterTitle.size() <= 160"));
  });

  test('Firestore evaluation rules keep records owner-only and scores bounded', () {
    final rules = File('firestore.rules').readAsStringSync();

    expect(rules, contains("match /users/{userId}/evaluations/{evaluationId}"));
    expect(rules, contains("allow read: if isOwner(userId);"));
    expect(rules, contains("request.resource.data.score <= 20"));
    expect(rules, contains("request.resource.data.correct <= request.resource.data.total"));
  });

  test('les espaces privés des élèves restent séparés par UID', () {
    final rules = File('firestore.rules').readAsStringSync();

    for (final privatePath in [
      'profile/{profileId}',
      'progress/{progressId}',
      'learning/{learningId}',
      'scanned_courses/{courseId}',
      'evaluations/{evaluationId}',
    ]) {
      expect(rules, contains('match /users/{userId}/$privatePath'),
          reason: 'Règle absente pour $privatePath');
    }

    // Chaque espace privé doit contrôler le propriétaire du chemin.
    expect(RegExp(r'allow read: if isOwner\(userId\)').allMatches(rules).length,
        greaterThanOrEqualTo(5));
    expect(rules, isNot(contains('allow read, write: if true')));
    expect(rules, isNot(contains('allow write: if true')));
  });

  test('les cours scannés imposent des limites de taille et des champs connus', () {
    final rules = File('firestore.rules').readAsStringSync();

    expect(rules, contains("match /users/{userId}/scanned_courses/{courseId}"));
    expect(rules, contains("request.resource.data.originalText.size() >= 20"));
    expect(rules, contains("request.resource.data.originalText.size() <= 80000"));
    expect(rules, contains("request.resource.data.organizedText.size() <= 100000"));
    expect(rules, contains("'originalText', 'organizedText', 'updatedAt'"));
  });
}
