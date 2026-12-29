import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

/// Envoi volontaire d'une copie pédagogique vers la file de validation.
class SharedCourseResource {
  final String id, level, subject, chapter, title, content;
  const SharedCourseResource({required this.id, required this.level, required this.subject, required this.chapter, required this.title, required this.content});
}

class SharedCourseContributionService {
  static Future<List<SharedCourseResource>> loadLibrary({required String level, required String subject}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Connecte-toi pour consulter les cours communs.');
    final uid = user.uid;
    final token = await user.getIdToken();
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      throw StateError('Session modifiée. Reconnecte-toi pour continuer.');
    }
    final uri = Uri.parse(_endpoint.replaceFirst('/api/courses/contribute', '/api/courses/library'))
        .replace(queryParameters: {'level': level.trim(), 'subject': subject.trim()});
    final response = await http.get(uri, headers: {'Authorization': 'Bearer $token'})
        .timeout(const Duration(seconds: 25));
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      throw StateError('Session modifiée. Les cours ne seront pas affichés.');
    }
    if (response.statusCode != 200) throw StateError('La bibliothèque commune est indisponible.');
    final decoded = jsonDecode(response.body);
    final rows = decoded is Map && decoded['courses'] is List ? decoded['courses'] as List : const [];
    return rows.whereType<Map>().map((row) => SharedCourseResource(
      id: row['id']?.toString() ?? '',
      level: row['level']?.toString() ?? '',
      subject: row['subject']?.toString() ?? '',
      chapter: row['chapter']?.toString() ?? '',
      title: row['title']?.toString() ?? 'Cours partagé',
      content: row['content']?.toString() ?? '',
    )).toList();
  }
  static const String _endpoint = 'https://proftogo-api.proftogo-metrics.workers.dev/api/courses/contribute';

  static String sanitize(String value) {
    return value
        .replaceAll(RegExp(r'[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}', caseSensitive: false), '[adresse masquée]')
        .replaceAll(RegExp(r'(?<!\d)(?:\+?\d[\d .()/-]{7,}\d)(?!\d)'), '[numéro masqué]')
        .trim();
  }

  static Future<void> submit({
    required String level,
    required String subject,
    required String chapter,
    required String title,
    required String content,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Connecte-toi pour proposer un cours à la bibliothèque commune.');
    final uid = user.uid;
    final clean = sanitize(content);
    if (clean.length < 40) throw ArgumentError('Le cours est trop court pour être proposé.');
    if (clean.length > 30000) throw ArgumentError('La copie partagée est limitée à 30 000 caractères.');
    final token = await user.getIdToken();
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      throw StateError('Session modifiée. Reconnecte-toi pour partager ce cours.');
    }
    final response = await http.post(
      Uri.parse(_endpoint),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({
        'consent': true,
        'level': level.trim(),
        'subject': subject.trim(),
        'chapter': chapter.trim(),
        'title': title.trim(),
        'content': clean,
      }),
    ).timeout(const Duration(seconds: 25));
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      throw StateError('Session modifiée. Le partage a été interrompu.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      String message = 'Le partage pédagogique est momentanément indisponible.';
      try {
        final body = jsonDecode(response.body);
        if (body is Map && body['error'] is String) message = body['error'] as String;
      } catch (_) {}
      throw StateError(message);
    }
  }
}
