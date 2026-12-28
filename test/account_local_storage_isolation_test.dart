import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/core/progress_service.dart';

void main() {
  group('Isolation locale des comptes ProfTogo', () {
    test('chaque élève possède une clé de sauvegarde distincte', () {
      final first = ProgressService.localStorageKey('progress', 'eleve-A');
      final second = ProgressService.localStorageKey('progress', 'eleve-B');

      expect(first, 'progress_user_eleve-A');
      expect(second, 'progress_user_eleve-B');
      expect(first, isNot(second));
    });

    test('le mode invité ne partage pas les données des comptes connectés', () {
      final guest = ProgressService.localStorageKey('progress', null);
      final account = ProgressService.localStorageKey('progress', 'eleve-A');

      expect(guest, 'progress_guest');
      expect(guest, isNot(account));
    });

    test('les différentes catégories de données restent séparées', () {
      final history = ProgressService.localStorageKey('attempt_history', 'eleve-A');
      final profile = ProgressService.localStorageKey('profile', 'eleve-A');

      expect(history, isNot(profile));
      expect(history, 'attempt_history_user_eleve-A');
      expect(profile, 'profile_user_eleve-A');
    });
  });
}
