import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/core/reading_practice_service.dart';

void main() {
  group('readingPracticeStorageKeyForUid', () {
    test('sépare les données des comptes connectés', () {
      final first = readingPracticeStorageKeyForUid('proftogo_reading_stages', 'eleve-1');
      final second = readingPracticeStorageKeyForUid('proftogo_reading_stages', 'eleve-2');

      expect(first, isNot(second));
      expect(first, contains('eleve-1'));
      expect(second, contains('eleve-2'));
    });

    test('sépare le mode invité des comptes connectés', () {
      final guest = readingPracticeStorageKeyForUid('proftogo_reading_stages', null);
      final signedIn = readingPracticeStorageKeyForUid('proftogo_reading_stages', 'eleve-1');

      expect(guest, 'proftogo_reading_stages_guest');
      expect(guest, isNot(signedIn));
    });
  });
}
