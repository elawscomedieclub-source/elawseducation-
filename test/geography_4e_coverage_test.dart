import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/data/sample/annual_core_history_civics.dart';

void main() {
  group('Géographie de 4e — couverture thématique', () {
    final units = annualHistoryCivicsUnits
        .where((unit) => unit.code == '4e' && unit.domain == 'hg')
        .toList();

    test('les neuf unités couvrent les grands thèmes géographiques', () {
      expect(units, hasLength(9));
      final searchable = units
          .map((unit) => '${unit.title} ${unit.lessonTitle} ${unit.content}'.toLowerCase())
          .join(' ');
      for (final topic in [
        'afrique',
        'population',
        'environnement',
        'agriculture',
        'industrie',
        'commerce',
        'transport',
        'croquis',
      ]) {
        expect(searchable, contains(topic),
            reason: 'Le programme de géographie de 4e doit traiter : $topic');
      }
    });

    test('chaque unité géographique propose trois exercices corrigés', () {
      for (final unit in units) {
        expect(unit.exercises, hasLength(3),
            reason: 'Trois exercices attendus pour ${unit.lessonId}');
        for (final exercise in unit.exercises) {
          expect(exercise.lessonId, unit.lessonId);
          expect(exercise.question.trim(), isNotEmpty);
          expect(exercise.explanation.trim(), isNotEmpty);
          expect(exercise.correctIndex, inInclusiveRange(0, exercise.options.length - 1));
        }
      }
    });

    test('la matière déclare une capacité annuelle cohérente', () {
      final subject = annualHistoryCivicsSubjects
          .singleWhere((item) => item.id == 'core_hg_4e');
      expect(subject.totalChapters, 9);
      expect(units.map((unit) => unit.unitOrder).toSet(), hasLength(9));
    });
  });
}
