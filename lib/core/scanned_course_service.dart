import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ScannedCourse {
  final String id;
  final String title;
  final String level;
  final String subject;
  final String chapter;
  final String originalText;
  final String organizedText;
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

  factory ScannedCourse.fromMap(String id, Map<String, dynamic> map) => ScannedCourse(
    id: id,
    title: map['title'] is String ? map['title'] : 'Cours scanné',
    level: map['level'] is String ? map['level'] : '',
    subject: map['subject'] is String ? map['subject'] : '',
    chapter: map['chapter'] is String ? map['chapter'] : '',
    originalText: map['originalText'] is String ? map['originalText'] : '',
    organizedText: map['organizedText'] is String ? map['organizedText'] : '',
    updatedAt: map['updatedAt'] is Timestamp ? (map['updatedAt'] as Timestamp).toDate() : DateTime.now(),
  );
}

class ScannedCourseService {
  static String organize(String raw) {
    final cleaned = raw.replaceAll('\r', '').replaceAll(RegExp(r'[ \t]+'), ' ').trim();
    if (cleaned.isEmpty) return '';
    final lines = cleaned.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final output = <String>[];
    output.add('COURS RECONSTITUÉ À PARTIR DES NOTES DE L’ÉLÈVE');
    output.add('');
    output.add('Contenu relu et organisé — vérifier les mots incertains avec le cahier ou le professeur.');
    output.add('');
    for (final line in lines) {
      final normalized = line.replaceAll(RegExp(r'^[•*\-]+\s*'), '');
      final looksLikeHeading = normalized.length <= 90 &&
          (normalized.endsWith(':') ||
           RegExp(r'^(I{1,3}|IV|V|1|2|3|4|5)[.) -]').hasMatch(normalized) ||
           normalized == normalized.toUpperCase() && RegExp(r'[A-ZÀ-ÖØ-Þ]').hasMatch(normalized));
      if (looksLikeHeading) {
        output.add('');
        output.add('## ${normalized.replaceAll(RegExp(r':$'), '')}');
      } else {
        output.add(normalized);
      }
    }
    output.add('');
    output.add('## À retenir');
    output.add('Relis les idées principales et demande au professeur de confirmer toute partie illisible ou ambiguë.');
    return output.join('\n');
  }

  static List<String> buildPracticeQuestions(String text) {
    final sentences = text.split(RegExp(r'[.!?\n]+'))
        .map((s) => s.trim()).where((s) => s.length >= 25).take(5).toList();
    if (sentences.isEmpty) return const [];
    return sentences.asMap().entries.map((entry) =>
      'Explique avec tes propres mots cette idée du cours : "${entry.value}"').toList();
  }

  static Future<void> save(ScannedCourse course) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await FirebaseFirestore.instance.collection('users').doc(uid)
          .collection('scanned_courses').doc(course.id).set(course.toMap(), SetOptions(merge: true));
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final key = 'proftogo_scanned_courses_guest';
    final items = prefs.getStringList(key) ?? <String>[];
    items.removeWhere((item) {
      try { return jsonDecode(item)['id'] == course.id; } catch (_) { return false; }
    });
    items.add(jsonEncode({'id': course.id, 'title': course.title, 'level': course.level, 'subject': course.subject, 'chapter': course.chapter, 'originalText': course.originalText, 'organizedText': course.organizedText, 'updatedAt': course.updatedAt.toIso8601String()}));
    await prefs.setStringList(key, items);
  }

  static Future<List<ScannedCourse>> load() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final snap = await FirebaseFirestore.instance.collection('users').doc(uid)
          .collection('scanned_courses').orderBy('updatedAt', descending: true).limit(100).get();
      return snap.docs.map((doc) => ScannedCourse.fromMap(doc.id, doc.data())).toList();
    }
    final prefs = await SharedPreferences.getInstance();
    final items = prefs.getStringList('proftogo_scanned_courses_guest') ?? <String>[];
    return items.map((item) {
      final map = jsonDecode(item) as Map<String, dynamic>;
      final date = DateTime.tryParse(map['updatedAt']?.toString() ?? '') ?? DateTime.now();
      return ScannedCourse(
        id: map['id']?.toString() ?? '', title: map['title']?.toString() ?? 'Cours scanné',
        level: map['level']?.toString() ?? '', subject: map['subject']?.toString() ?? '',
        chapter: map['chapter']?.toString() ?? '', originalText: map['originalText']?.toString() ?? '',
        organizedText: map['organizedText']?.toString() ?? '', updatedAt: date,
      );
    }).toList();
  }
}
