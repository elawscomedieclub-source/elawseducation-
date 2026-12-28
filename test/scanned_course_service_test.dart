import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/core/scanned_course_service.dart';

void main() {
  group('ScannedCourseService', () {
    test('organizes raw notes while preserving their wording', () {
      const raw = 'LA RESPIRATION:\nLa respiration permet aux êtres vivants de prendre de l’oxygène.\nI. Les organes:\nLe nez et les poumons.';
      final organized = ScannedCourseService.organize(raw);
      expect(organized, contains('LA RESPIRATION'));
      expect(organized, contains('La respiration permet aux êtres vivants'));
      expect(organized, contains('Les organes'));
      expect(organized, contains('À retenir'));
    });

    test('does not fabricate practice questions for empty input', () {
      expect(ScannedCourseService.buildPracticeQuestions('   '), isEmpty);
    });

    test('creates questions from actual course sentences only', () {
      const raw = 'La photosynthèse permet aux plantes vertes de fabriquer leur matière organique.\nElle utilise la lumière du soleil.';
      final questions = ScannedCourseService.buildPracticeQuestions(raw);
      expect(questions, isNotEmpty);
      expect(questions.first, contains('La photosynthèse permet aux plantes vertes'));
      expect(questions.first, contains('Explique avec tes propres mots'));
    });
  });
}
