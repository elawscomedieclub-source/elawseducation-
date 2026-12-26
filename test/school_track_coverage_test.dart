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

    test('les neuf séries techniques ont des parcours préparatoires reliés en seconde, première et terminale', () {
      for (final level in [SchoolLevel.seconde, SchoolLevel.premiere, SchoolLevel.terminale]) {
        for (final series in [...technicalTertiarySeries, ...technicalIndustrialSeries]) {
          final subjects = annualCoreSubjects.where((subject) =>
            subject.level == level &&
            subject.series == series &&
            subject.id.startsWith('technical_prep_'));
          expect(subjects, hasLength(1), reason: 'Parcours préparatoire absent : ${level.label} $series');
          final subject = subjects.single;
          final chapters = annualCoreChapters.where((chapter) => chapter.subjectId == subject.id).toList();
          expect(chapters, hasLength(3), reason: subject.id);
          expect(chapters.map((chapter) => chapter.term).toSet(), {1, 2, 3}, reason: subject.id);
          final chapterIds = chapters.map((chapter) => chapter.id).toSet();
          final lessons = annualCoreLessons.where((lesson) => chapterIds.contains(lesson.chapterId)).toList();
          expect(lessons, hasLength(3), reason: subject.id);
          final lessonIds = lessons.map((lesson) => lesson.id).toSet();
          expect(annualCoreExercises.where((exercise) => lessonIds.contains(exercise.lessonId)), hasLength(9),
              reason: subject.id);
        }
      }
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
