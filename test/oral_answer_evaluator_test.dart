import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/core/oral_answer_evaluator.dart';

void main() {
  group('OralAnswerEvaluator', () {
    test('ignore les mots de liaison et la ponctuation', () {
      expect(
        OralAnswerEvaluator.meaningfulWords('La plante pousse dans le sol !'),
        containsAll({'plante', 'pousse', 'sol'}),
      );
      expect(
        OralAnswerEvaluator.meaningfulWords('La plante pousse dans le sol !'),
        isNot(contains('dans')),
      );
    });

    test('normalise les pluriels simples', () {
      expect(
        OralAnswerEvaluator.meaningfulWords('Les animaux vivent'),
        containsAll({'animal', 'vivent'}),
      );
    });

    test('reconnaît des notions communes dans une phrase reformulée', () {
      expect(
        OralAnswerEvaluator.score(
          'Les plantes absorbent eau et lumière',
          'La plante absorbe la lumière et eau',
        ),
        greaterThanOrEqualTo(50),
      );
    });

    test('identifie quelques mots-clés absents sans pénaliser les mots de liaison', () {
      expect(
        OralAnswerEvaluator.missingWords(
          'Les plantes absorbent eau et lumière',
          'La plante absorbe la lumière',
        ),
        ['absorbent', 'eau'],
      );
    });

    test('limite les mots-clés absents affichés', () {
      expect(
        OralAnswerEvaluator.missingWords(
          'racine tige feuilles fleurs fruits',
          'plante',
          limit: 2,
        ),
        ['racine', 'tige'],
      );
    });

    test('retourne null si la réponse est vide ou sans mots utiles', () {
      expect(OralAnswerEvaluator.score('La et les', ''), isNull);
      expect(OralAnswerEvaluator.score('dans avec pour', 'et les'), isNull);
    });

    test('ne transforme pas une réponse vide en réussite', () {
      expect(OralAnswerEvaluator.score('photosynthèse lumière', ''), isNull);
    });
  });
}
