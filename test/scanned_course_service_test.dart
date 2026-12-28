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
  });
}
