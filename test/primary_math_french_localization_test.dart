import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/data/sample/annual_core_math.dart';

void main() {
  test('primary mathematics lessons and questions are presented in French', () {
    expect(annualMathUnits, hasLength(18));
    const englishPhrases = [
      'Numbers from', 'Count and compare', 'Which number', 'What is ',
      'How many', 'Addition and subtraction', 'Tens and units',
      'Share equally', 'Measure length', 'Understand fractions',
      'Perimeter and area', 'Decimal numbers', 'Proportional situations',
      'The number', 'Use more than', 'A fraction describes', 'of a rectangle',
      'One hundred is', 'Multiplication can count', 'Division shares',
    ];
    for (final unit in annualMathUnits) {
      final visibleText = [
        unit.title, unit.lessonTitle, unit.summary, unit.content,
        ...unit.keyPoints,
        ...unit.exercises.expand((exercise) => [
          exercise.question, ...exercise.options, exercise.explanation,
        ]),
      ].join(' ');
      for (final phrase in englishPhrases) {
        expect(visibleText, isNot(contains(phrase)),
            reason: 'Le contenu « ${unit.title} » contient encore « $phrase ».');
      }
      expect(unit.exercises, hasLength(3));
      for (final exercise in unit.exercises) {
        expect(exercise.options.length, greaterThanOrEqualTo(3));
        expect(exercise.correctIndex, inInclusiveRange(0, exercise.options.length - 1));
        expect(exercise.explanation.trim(), isNotEmpty);
      }
    }
  });
}
