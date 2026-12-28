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
}
