import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/core/cloud_progress_service.dart';

void main() {
  group('Fusion des données pédagogiques locales et cloud', () {
    test('conserve le maximum des compteurs et réunit les listes', () {
      final merged = CloudProgressService.mergeLearningMaps(
        cloudData: {
          'completed': 4,
          'days': ['2026-12-26', '2026-12-27'],
        },
        localData: {
          'completed': 7,
          'days': ['2026-12-27', '2026-12-28'],
        },
      );

      expect(merged['completed'], 7);
      expect(merged['days'], ['2026-12-26', '2026-12-27', '2026-12-28']);
    });

    test('fusionne les tentatives, garde le meilleur score et le résultat récent', () {
      final firstAttempt = {
        'score': 70,
        'at': '2026-12-26T10:00:00.000Z',
      };
      final secondAttempt = {
        'score': 90,
        'at': '2026-12-28T10:00:00.000Z',
      };

      final merged = CloudProgressService.mergeLearningMaps(
        cloudData: {
          'lesson::0': {
            'attempts': [firstAttempt],
            'bestScore': 70,
            'mastered': false,
            'lastScore': 70,
            'updatedAt': '2026-12-26T10:00:00.000Z',
          },
        },
        localData: {
          'lesson::0': {
            'attempts': [firstAttempt, secondAttempt],
            'bestScore': 90,
            'mastered': true,
            'lastScore': 90,
            'updatedAt': '2026-12-28T10:00:00.000Z',
          },
        },
      );

      final lesson = merged['lesson::0'] as Map<String, dynamic>;
      expect(lesson['attempts'], [firstAttempt, secondAttempt]);
      expect(lesson['bestScore'], 90);
      expect(lesson['mastered'], isTrue);
      expect(lesson['lastScore'], 90);
      expect(lesson['updatedAt'], '2026-12-28T10:00:00.000Z');
    });

    test('ne remplace pas le dernier résultat par une fiche plus ancienne', () {
      final merged = CloudProgressService.mergeLearningMaps(
        cloudData: {
          'lesson::1': {
            'lastScore': 88,
            'nextReviewAt': '2027-01-04T08:00:00.000Z',
            'updatedAt': '2026-12-28T08:00:00.000Z',
          },
        },
        localData: {
          'lesson::1': {
            'lastScore': 42,
            'nextReviewAt': '2026-12-29T08:00:00.000Z',
            'updatedAt': '2026-12-27T08:00:00.000Z',
          },
        },
      );

      final lesson = merged['lesson::1'] as Map<String, dynamic>;
      expect(lesson['lastScore'], 88);
      expect(lesson['nextReviewAt'], '2027-01-04T08:00:00.000Z');
    });
  });
}
