import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/data/models/models.dart';
import 'package:proftogo/data/sample/annual_core_catalog.dart';
import 'package:proftogo/data/sample/sample_data.dart';
import 'package:proftogo/core/school_level_provider.dart';

void main() {
  final allSubjects = <Subject>[
    ...demoSubjects,
    ...annualCoreSubjects,
  ];

  group('Couverture des parcours sélectionnables', () {
    test('chaque niveau du primaire et du collège expose au moins une matière', () {
      for (final level in SchoolLevel.values
          .where((value) => value.index < SchoolLevel.seconde.index)) {
        final subjects = allSubjects.where((subject) =>
            subjectMatchesPath(
              subject,
              level,
              SchoolTrack.generalLiterary,
              'A4',
            ));
        expect(
          subjects,
          isNotEmpty,
          reason: 'Aucune matière disponible pour ${level.label}.',
        );
      }
    });

    test('chaque série du lycée a au moins une matière accessible à chaque niveau', () {
      for (final level in [
        SchoolLevel.seconde,
        SchoolLevel.premiere,
        SchoolLevel.terminale,
      ]) {
        for (final track in SchoolTrack.values) {
          for (final series in seriesForTrack(track)) {
            final subjects = allSubjects.where((subject) =>
                subjectMatchesPath(subject, level, track, series));
            expect(
              subjects,
              isNotEmpty,
              reason: 'Aucune matière pour ${level.label}, ${track.label}, série $series.',
            );
          }
        }
      }
    });

    test('les séries techniques restent alignées sur les listes proposées', () {
      expect(technicalTertiarySeries, ['G1', 'G2', 'G3']);
      expect(technicalIndustrialSeries, ['E', 'F1', 'F2', 'F3', 'F4', 'Ti/1']);
    });

    test('aucune matière du catalogue annuel ne déclare un parcours incomplet', () {
      for (final subject in annualCoreSubjects) {
        if (subject.track == null || subject.series == null) continue;
        expect(
          seriesForTrack(subject.track!),
          contains(subject.series),
          reason: 'Série non proposée pour ${subject.id}.',
        );
      }
    });
  });
}
