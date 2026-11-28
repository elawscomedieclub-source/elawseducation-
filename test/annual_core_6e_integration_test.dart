import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/data/models/models.dart';
import 'package:proftogo/data/sample/annual_core_catalog.dart';
import 'package:proftogo/data/sample/annual_core_secondary_math.dart' as secondaryMath;
import 'package:proftogo/data/sample/sample_data.dart';

void main() {
  test('6e core lessons are connected to existing subject pages and chapter totals', () {
    final mergedSubjects = mergeSubjectsByPath(demoSubjects, annualCoreSubjects.whereType<Subject>());
    final prefixes = <String, String>{
      'math': 'core_math_6e_', 'fr': 'core_fr_6e_',
      'anglais': 'core_en_6e_', 'svt': 'core_svt_6e_', 'hist': 'core_hg_6e_',
    };
    final expected = <String, int>{'math': 14, 'fr': 12, 'anglais': 12, 'svt': 13, 'hist': 10};
    final allChapterIds = <String>{
      ...demoChapters.map((chapter) => chapter.id),
      ...annualCoreChapters.map((chapter) => chapter.id),
    };
    for (final entry in prefixes.entries) {
      final subjectId = entry.key;
      final count = expected[subjectId]!;
      final lessons = annualCoreLessons.where((lesson) => lesson.id.startsWith(entry.value)).toList();
      expect(lessons, hasLength(count), reason: subjectId);
      expect(lessons.map((lesson) => lesson.id).toSet(), hasLength(count));
      final chapters = annualCoreChapters.where((chapter) =>
          chapter.subjectId == subjectId && chapter.id.contains('_6e_unit_')).toList();
      expect(chapters, hasLength(count), reason: subjectId);
      expect(chapters.map((chapter) => chapter.id).toSet(), hasLength(count));
      final chapterIds = chapters.map((chapter) => chapter.id).toSet();
      for (final lesson in lessons) {
        expect(allChapterIds, contains(lesson.chapterId), reason: lesson.id);
        expect(chapterIds, contains(lesson.chapterId), reason: lesson.id);
      }
      final lessonIds = lessons.map((lesson) => lesson.id).toSet();
      expect(annualCoreExercises.where((exercise) => lessonIds.contains(exercise.lessonId)),
          hasLength(count * 3), reason: subjectId);
      final demoSubject = demoSubjects.firstWhere((subject) =>
          subject.id == subjectId && subject.level == SchoolLevel.sixieme);
      final annualSubject = annualCoreSubjects.whereType<Subject>().firstWhere((subject) =>
          subject.id == subjectId && subject.level == SchoolLevel.sixieme);
      final expectedTotal = demoSubject.totalChapters + count;
      expect(annualSubject.totalChapters, expectedTotal, reason: subjectId);
      final merged = mergedSubjects.where((subject) =>
          subject.id == subjectId && subject.level == SchoolLevel.sixieme).toList();
      expect(merged, hasLength(1), reason: subjectId);
      expect(merged.single.totalChapters, expectedTotal, reason: subjectId);
    }
  });

  test('every annual core lesson points to an available chapter', () {
    final chapterIds = <String>{
      ...demoChapters.map((chapter) => chapter.id),
      ...annualCoreChapters.map((chapter) => chapter.id),
    };
    for (final lesson in annualCoreLessons) {
      expect(chapterIds, contains(lesson.chapterId), reason: lesson.id);
    }
  });
  test('5e annual math extension keeps units 7-10 and correct trimester placement', () {
    final extensionIds = <String>{
      'ptg_year_cinq_math_6', 'ptg_year_cinq_math_7',
      'ptg_year_cinq_math_8', 'ptg_year_cinq_math_9',
      'ptg_year_cinq_math_10', 'ptg_year_cinq_math_11',
    };
    final chapters = annualCoreChapters
        .where((chapter) => extensionIds.contains(chapter.id))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    expect(chapters, hasLength(6));
    expect(chapters.map((chapter) => chapter.order), [5, 6, 7, 8, 9, 10]);
    for (final chapter in chapters) {
      expect(chapter.term, termForAnnualUnit(chapter.order, 10));
    }
  });

  test('5e annual math units 1-10 have unique lessons, available chapters and 30 exercises', () {
    final lessons = annualCoreLessons
        .where((lesson) => lesson.id.startsWith('core_math_5e_'))
        .toList();
    expect(lessons, hasLength(10));
    expect(lessons.map((lesson) => lesson.id).toSet(), hasLength(10));
    final chapterIds = <String>{
      ...demoChapters.map((chapter) => chapter.id),
      ...annualCoreChapters.map((chapter) => chapter.id),
    };
    final lessonIds = lessons.map((lesson) => lesson.id).toSet();
    for (final lesson in lessons) {
      expect(chapterIds, contains(lesson.chapterId), reason: lesson.id);
    }
    expect(annualCoreExercises.where((exercise) => lessonIds.contains(exercise.lessonId)),
        hasLength(30));
  });

  test('5e French, English and SVT annual lessons and exercises stay linked', () {
    final chapterIds = <String>{
      ...demoChapters.map((chapter) => chapter.id),
      ...annualCoreChapters.map((chapter) => chapter.id),
    };
    final expectedByPrefix = <String, int>{
      'core_fr_5e_': 6,
      'core_en_5e_': 6,
      'core_svt_5e_': 6,
    };
    for (final entry in expectedByPrefix.entries) {
      final lessons = annualCoreLessons
          .where((lesson) => lesson.id.startsWith(entry.key))
          .toList();
      expect(lessons, hasLength(entry.value), reason: entry.key);
      expect(lessons.map((lesson) => lesson.id).toSet(),
          hasLength(entry.value), reason: entry.key);
      final lessonIds = lessons.map((lesson) => lesson.id).toSet();
      for (final lesson in lessons) {
        expect(chapterIds, contains(lesson.chapterId), reason: lesson.id);
      }
      expect(
        annualCoreExercises.where((exercise) => lessonIds.contains(exercise.lessonId)),
        hasLength(entry.value *  3),
        reason: entry.key,
      );
    }
  });
  test('3e probabilities use a distinct chapter from functions', () {
    final functions = annualCoreLessons.singleWhere((lesson) => lesson.id == 'core_math_3e_functions');
    final probabilities = annualCoreLessons.singleWhere((lesson) => lesson.id == 'core_math_3e_probability');
    expect(functions.chapterId, 'ptg_year_trois_math_7');
    expect(probabilities.chapterId, 'ptg_year_trois_math_8');
    expect(functions.chapterId, isNot(probabilities.chapterId));
    final chapterIds = <String>{...demoChapters.map((chapter) => chapter.id), ...annualCoreChapters.map((chapter) => chapter.id)};
    expect(chapterIds, contains(probabilities.chapterId));
    expect(annualCoreChapters.where((chapter) => chapter.id == probabilities.chapterId), hasLength(1));
  });
  test('4e math annual units have six distinct chapter links', () {
    final units = secondaryMath.annualSecondaryMathUnits.where((unit) => unit.code == '4e').toList();
    expect(units, hasLength(6));
    expect(units.map((unit) => unit.lessonId).toSet(), hasLength(6));
    expect(units.map((unit) => unit.chapterId).toSet(), hasLength(6));
    expect(units.map((unit) => unit.exercises.length).reduce((a, b) => a + b), 18);
    final chapterIds = <String>{...demoChapters.map((chapter) => chapter.id), ...annualCoreChapters.map((chapter) => chapter.id)};
    for (final unit in units) { expect(chapterIds, contains(unit.chapterId)); }
  });
}

  test('4e and 3e French, English and SVT units remain complete and linked', () {
    final chapterIds = <String>{
      ...demoChapters.map((chapter) => chapter.id),
      ...annualCoreChapters.map((chapter) => chapter.id),
    };
    final expectedByPrefix = <String, int>{
      'core_fr_4e_': 6,
      'core_fr_3e_': 6,
      'core_en_4e_': 6,
      'core_en_3e_': 6,
      'core_svt_4e_': 6,
      'core_svt_3e_': 6,
    };
    for (final entry in expectedByPrefix.entries) {
      final lessons = annualCoreLessons
          .where((lesson) => lesson.id.startsWith(entry.key))
          .toList();
      expect(lessons, hasLength(entry.value), reason: entry.key);
      expect(lessons.map((lesson) => lesson.id).toSet(),
          hasLength(entry.value), reason: entry.key);
      expect(lessons.map((lesson) => lesson.chapterId).toSet(),
          hasLength(entry.value), reason: entry.key);
      final lessonIds = lessons.map((lesson) => lesson.id).toSet();
      for (final lesson in lessons) {
        expect(chapterIds, contains(lesson.chapterId), reason: lesson.id);
      }
      expect(
        annualCoreExercises.where((exercise) => lessonIds.contains(exercise.lessonId)),
        hasLength(entry.value * 3),
        reason: entry.key,
      );
    }
  });

  test('4e and 3e annual mathematics keep six lessons and eighteen exercises', () {
    final chapterIds = <String>{
      ...demoChapters.map((chapter) => chapter.id),
      ...annualCoreChapters.map((chapter) => chapter.id),
    };
    for (final prefix in ['core_math_4e_', 'core_math_3e_']) {
      final lessons = annualCoreLessons
          .where((lesson) => lesson.id.startsWith(prefix))
          .toList();
      expect(lessons, hasLength(6), reason: prefix);
      expect(lessons.map((lesson) => lesson.id).toSet(), hasLength(6));
      final lessonIds = lessons.map((lesson) => lesson.id).toSet();
      for (final lesson in lessons) {
        expect(chapterIds, contains(lesson.chapterId), reason: lesson.id);
      }
      expect(
        annualCoreExercises.where((exercise) => lessonIds.contains(exercise.lessonId)),
        hasLength(18),
        reason: prefix,
      );
    }
  });

  test('5e French, English and SVT each retain six distinct chapter links', () {
    final chapterIds = <String>{
      ...demoChapters.map((chapter) => chapter.id),
      ...annualCoreChapters.map((chapter) => chapter.id),
    };
    for (final prefix in ['core_fr_5e_', 'core_en_5e_', 'core_svt_5e_']) {
      final lessons = annualCoreLessons
          .where((lesson) => lesson.id.startsWith(prefix))
          .toList();
      expect(lessons, hasLength(6), reason: prefix);
      expect(lessons.map((lesson) => lesson.chapterId).toSet(),
          hasLength(6), reason: prefix);
      final lessonIds = lessons.map((lesson) => lesson.id).toSet();
      for (final lesson in lessons) {
        expect(chapterIds, contains(lesson.chapterId), reason: lesson.id);
      }
      expect(
        annualCoreExercises.where((exercise) => lessonIds.contains(exercise.lessonId)),
        hasLength(18),
        reason: prefix,
      );
    }
  });
