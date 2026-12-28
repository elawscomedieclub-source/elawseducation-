import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ScannedCourse {
  final String id, title, level, subject, chapter, originalText, organizedText;
  final DateTime updatedAt;

  const ScannedCourse({
    required this.id, required this.title, required this.level,
    required this.subject, required this.chapter, required this.originalText,
    required this.organizedText, required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
    'title': title, 'level': level, 'subject': subject, 'chapter': chapter,
    'originalText': originalText, 'organizedText': organizedText,
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory ScannedCourse.fromMap(String id, Map<String, dynamic> map) {
    final rawDate = map['updatedAt'];
    final date = rawDate is Timestamp
        ? rawDate.toDate()
        : rawDate is DateTime
            ? rawDate
            : DateTime.tryParse(rawDate?.toString() ?? '') ?? DateTime.now();
    return ScannedCourse(
      id: id,
      title: map['title'] is String ? map['title'] as String : 'Cours scanné',
      level: map['level'] is String ? map['level'] as String : '',
      subject: map['subject'] is String ? map['subject'] as String : '',
      chapter: map['chapter'] is String ? map['chapter'] as String : '',
      originalText: map['originalText'] is String ? map['originalText'] as String : '',
      organizedText: map['organizedText'] is String ? map['organizedText'] as String : '',
      updatedAt: date,
    );
  }
}

class ScannedCourseService {
  static const int maxCourseCharacters = 80000;

  static String _cleanLine(String line) => line
      .replaceAll('\u00a0', ' ')
      .replaceAll(RegExp(r'[ \t]+'), ' ')
      .trim();

  static bool _looksLikeHeading(String line) {
    if (line.isEmpty || line.length > 90) return false;
    final numbered = RegExp(
      r'^(?:(?:I{1,3}|IV|V|VI{0,3})[.) -]|[1-9][0-9]?[.) -]|[A-Z][.) -])',
    ).hasMatch(line);
    final endsWithColon = line.endsWith(':');
    final upper = line == line.toUpperCase() &&
        RegExp(r'[A-ZÀ-ÖØ-Þ]').hasMatch(line) && line.length <= 70;
    return numbered || endsWithColon || upper;
  }

  /// Met en page les notes sans réécrire ni compléter les informations du cours.
  static String organize(String raw) {
    final normalized = raw
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll('\u00a0', ' ')
        .trim();
    if (normalized.isEmpty) return '';
    final lines = normalized.split('\n').map(_cleanLine)
        .where((line) => line.isNotEmpty).toList();
    if (lines.isEmpty) return '';

    final output = <String>[
      'COURS RECONSTITUÉ À PARTIR DES NOTES DE L’ÉLÈVE',
      '',
      'Texte mis en forme sans ajout de nouvelles connaissances. Vérifie les mots incertains avec le cahier ou le professeur.',
      '',
    ];
    for (final sourceLine in lines) {
      final line = sourceLine.replaceFirst(RegExp(r'^[•*]+\s*'), '');
      if (line.isEmpty) continue;
      if (_looksLikeHeading(line)) {
        output.add('');
        output.add('## ' + line.replaceAll(RegExp(r':$'), ''));
      } else {
        output.add(line);
      }
    }
    output.add('');
    output.add('## À retenir');
    output.add('Relis les idées principales et fais confirmer toute partie illisible ou ambiguë par ton professeur.');
    return output.join('\n');
  }

  /// Les questions reprennent uniquement des phrases présentes dans les notes.
  static List<String> buildPracticeQuestions(String text) {
    final candidates = text.replaceAll('\r', '\n')
        .split(RegExp(r'[.!?\n]+')).map(_cleanLine)
        .where((line) => line.length >= 25 &&
            !line.startsWith('--- Page') &&
            !line.startsWith('COURS RECONSTITUÉ') &&
            !line.startsWith('##') &&
            line != line.toUpperCase())
        .toList();
    final unique = <String>[];
    for (final sentence in candidates) {
      if (!unique.contains(sentence)) unique.add(sentence);
      if (unique.length == 5) break;
    }
    return unique.map((sentence) =>
        'Explique avec tes propres mots cette idée du cours : "$sentence"').toList();
  }

  static Future<void> save(ScannedCourse course) async {
    if (course.originalText.trim().length < 20) {
      throw ArgumentError('Le cours est trop court pour être enregistré.');
    }
    if (course.originalText.length > maxCourseCharacters) {
      throw ArgumentError('Le cours dépasse la limite de 80 000 caractères.');
    }
    if (course.title.length > 180 || course.level.length > 80 ||
        course.subject.length > 80 || course.chapter.length > 120) {
      throw ArgumentError('Un des champs du cours est trop long.');
    }
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await FirebaseFirestore.instance.collection('users').doc(uid)
          .collection('scanned_courses').doc(course.id)
          .set(course.toMap(), SetOptions(merge: true));
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    const key = 'proftogo_scanned_courses_guest';
    final items = prefs.getStringList(key) ?? <String>[];
    items.removeWhere((item) {
      try { return jsonDecode(item)['id'] == course.id; } catch (_) { return false; }
    });
    items.add(jsonEncode({
      'id': course.id, 'title': course.title, 'level': course.level,
      'subject': course.subject, 'chapter': course.chapter,
      'originalText': course.originalText, 'organizedText': course.organizedText,
      'updatedAt': course.updatedAt.toIso8601String(),
    }));
    await prefs.setStringList(key, items);
  }

  static Future<List<ScannedCourse>> load() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final snap = await FirebaseFirestore.instance.collection('users').doc(uid)
          .collection('scanned_courses').orderBy('updatedAt', descending: true)
          .limit(100).get();
      return snap.docs.map((doc) => ScannedCourse.fromMap(doc.id, doc.data())).toList();
    }
    final prefs = await SharedPreferences.getInstance();
    final items = prefs.getStringList('proftogo_scanned_courses_guest') ?? <String>[];
    final courses = <ScannedCourse>[];
    for (final item in items) {
      try {
        final map = jsonDecode(item) as Map<String, dynamic>;
        courses.add(ScannedCourse.fromMap(map['id']?.toString() ?? '', map));
      } catch (_) {
        // Une entrée locale endommagée ne bloque pas le reste du cartable.
      }
    }
    courses.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return courses;
  }
}
), ''));
      } else {
        output.add(line);
      }
    }
    output.add('');
    output.add('## À retenir');
    output.add('Relis les idées principales et fais confirmer toute partie illisible ou ambiguë par ton professeur.');
    return output.join('\n');
  }

  /// Les questions reprennent uniquement des phrases présentes dans les notes.
  static List<String> buildPracticeQuestions(String text) {
    final candidates = text.replaceAll('\r', '\n')
        .split(RegExp(r'[.!?\n]+')).map(_cleanLine)
        .where((line) => line.length >= 25 &&
            !line.startsWith('--- Page') &&
            !line.startsWith('COURS RECONSTITUÉ') &&
            !line.startsWith('##') &&
            line != line.toUpperCase())
        .toList();
    final unique = <String>[];
    for (final sentence in candidates) {
      if (!unique.contains(sentence)) unique.add(sentence);
      if (unique.length == 5) break;
    }
    return unique.map((sentence) =>
        'Explique avec tes propres mots cette idée du cours : "$sentence"').toList();
  }

  static Future<void> save(ScannedCourse course) async {
    if (course.originalText.trim().length < 20) {
      throw ArgumentError('Le cours est trop court pour être enregistré.');
    }
    if (course.originalText.length > maxCourseCharacters) {
      throw ArgumentError('Le cours dépasse la limite de 80 000 caractères.');
    }
    if (course.title.length > 180 || course.level.length > 80 ||
        course.subject.length > 80 || course.chapter.length > 120) {
      throw ArgumentError('Un des champs du cours est trop long.');
    }
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await FirebaseFirestore.instance.collection('users').doc(uid)
          .collection('scanned_courses').doc(course.id)
          .set(course.toMap(), SetOptions(merge: true));
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    const key = 'proftogo_scanned_courses_guest';
    final items = prefs.getStringList(key) ?? <String>[];
    items.removeWhere((item) {
      try { return jsonDecode(item)['id'] == course.id; } catch (_) { return false; }
    });
    items.add(jsonEncode({
      'id': course.id, 'title': course.title, 'level': course.level,
      'subject': course.subject, 'chapter': course.chapter,
      'originalText': course.originalText, 'organizedText': course.organizedText,
      'updatedAt': course.updatedAt.toIso8601String(),
    }));
    await prefs.setStringList(key, items);
  }

  static Future<List<ScannedCourse>> load() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final snap = await FirebaseFirestore.instance.collection('users').doc(uid)
          .collection('scanned_courses').orderBy('updatedAt', descending: true)
          .limit(100).get();
      return snap.docs.map((doc) => ScannedCourse.fromMap(doc.id, doc.data())).toList();
    }
    final prefs = await SharedPreferences.getInstance();
    final items = prefs.getStringList('proftogo_scanned_courses_guest') ?? <String>[];
    final courses = <ScannedCourse>[];
    for (final item in items) {
      try {
        final map = jsonDecode(item) as Map<String, dynamic>;
        courses.add(ScannedCourse.fromMap(map['id']?.toString() ?? '', map));
      } catch (_) {
        // Une entrée locale endommagée ne bloque pas le reste du cartable.
      }
    }
    courses.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return courses;
  }
}
