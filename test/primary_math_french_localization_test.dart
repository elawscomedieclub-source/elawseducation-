import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/data/sample/annual_core_math.dart';
import 'package:proftogo/data/sample/annual_core_science.dart';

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

  test('primary science and technology lessons are presented in French', () {
    expect(annualScienceUnits, hasLength(12));
    const englishPhrases = [
      'Living and non-living', 'Which one', 'What can', 'Personal hygiene',
      'Needs of plants', 'What living things', 'Clean water', 'Parts of a plant',
      'The five senses', 'States of water', 'Materials and objects',
      'The water cycle', 'Food chains', 'Simple electric circuits',
      'Energy and renewable', 'A living thing needs', 'Plants need water',
      'We use water', 'A common flowering plant', 'Water can be liquid',
      'Objects are made', 'The Sun heats water', 'A food chain shows',
      'A simple circuit can', 'Energy helps us',
    ];
    for (final unit in annualScienceUnits) {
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
