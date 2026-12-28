import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/core/progress_service.dart';
import 'package:proftogo/core/reading_practice_service.dart';

void main() {
  group('Isolation locale des comptes ProfTogo', () {
    test('chaque élève possède une clé de sauvegarde distincte', () {
      final first = ProgressService.localStorageKey('proftogo_attempt_history', 'eleve-A');
      final second = ProgressService.localStorageKey('proftogo_attempt_history', 'eleve-B');

      expect(first, 'proftogo_attempt_history_user_eleve-A');
      expect(second, 'proftogo_attempt_history_user_eleve-B');
      expect(first, isNot(second));
    });

    test('le mode invité ne partage pas les données des comptes connectés', () {
      final guest = ProgressService.localStorageKey('proftogo_vocal_part_progress', null);
      final account = ProgressService.localStorageKey('proftogo_vocal_part_progress', 'eleve-A');

      expect(guest, 'proftogo_vocal_part_progress_guest');
      expect(guest, isNot(account));
    });

    test('les catégories réellement utilisées ont des clés séparées', () {
      const uid = 'eleve-A';
      final keys = <String>{
        ProgressService.localStorageKey('proftogo_attempt_history', uid),
        ProgressService.localStorageKey('proftogo_study_days', uid),
        ProgressService.localStorageKey('proftogo_vocal_part_progress', uid),
        ProgressService.localStorageKey('proftogo_oral_question_errors', uid),
        ProgressService.localStorageKey('proftogo_oral_question_reviews', uid),
      };

      expect(keys, hasLength(5));
    });

    test('l’atelier de lecture isole aussi les données par compte', () {
      final first = readingPracticeStorageKeyForUid('proftogo_reading_stages', 'eleve-A');
      final second = readingPracticeStorageKeyForUid('proftogo_reading_stages', 'eleve-B');
      final guest = readingPracticeStorageKeyForUid('proftogo_reading_stages', null);

      expect(first, 'proftogo_reading_stages_user_eleve-A');
      expect(second, 'proftogo_reading_stages_user_eleve-B');
      expect(guest, 'proftogo_reading_stages_guest');
      expect({first, second, guest}, hasLength(3));
    });
  });
}
