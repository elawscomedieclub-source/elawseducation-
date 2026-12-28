import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/course_ocr_stub.dart' if (dart.library.io) '../../core/course_ocr_mobile.dart' as ocr;
import '../../core/scanned_course_service.dart';
import '../../core/shared_course_contribution_service.dart';
import '../../shared/widgets/menu_button.dart';

class CourseScannerScreen extends StatefulWidget {
  const CourseScannerScreen({super.key});
  @override
  State<CourseScannerScreen> createState() => _CourseScannerScreenState();
}

class _CourseScannerScreenState extends State<CourseScannerScreen> {
  final _picker = ImagePicker();
  final _title = TextEditingController();
  final _level = TextEditingController();
  final _subject = TextEditingController();
  final _chapter = TextEditingController();
  final _text = TextEditingController();
  String? _imagePath;
  bool _busy = false;
  bool _shareWithCommunity = false;
  String? _message;
  List<ScannedCourse> _saved = [];

  @override
  void initState() { super.initState(); _refresh(); }

  @override
  void dispose() {
    _title.dispose(); _level.dispose(); _subject.dispose();
    _chapter.dispose(); _text.dispose(); super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final items = await ScannedCourseService.load();
      if (mounted) setState(() => _saved = items);
    } catch (_) {
      if (mounted) setState(() => _message = 'Impossible de charger les cours enregistrés. Vérifie la connexion.');
    }
  }

  Future<void> _pickMultiplePages() async {
    try {
      final files = await _picker.pickMultiImage(imageQuality: 85, maxWidth: 2200);
      if (!mounted || files.isEmpty) return;
      if (kIsWeb) {
        setState(() => _message = 'Sur le site, la reconnaissance automatique des images n’est pas encore disponible. Tu peux coller le texte transcrit dans la zone du cours.');
        return;
      }
      setState(() { _busy = true; _message = 'Lecture de ${files.length} pages dans l’ordre sélectionné…'; });
      final pages = <String>[];
      for (var i = 0; i < files.length; i++) {
        try {
          final page = await ocr.recognizeCourseText(files[i].path);
          if (page.trim().isNotEmpty) pages.add('--- Page ${i + 1} ---\n${page.trim()}');
        } catch (_) {
          pages.add('--- Page ${i + 1} : texte à saisir manuellement ---');
        }
      }
      if (pages.isEmpty) {
        setState(() => _message = 'Aucun texte reconnu. Essaie des photos plus nettes ou saisis le cours manuellement.');
      } else {
        final existing = _text.text.trim();
        _text.text = [if (existing.isNotEmpty) existing, pages.join('\n\n')].join('\n\n');
        setState(() => _message = '${pages.length} page(s) ajoutée(s) dans l’ordre. Vérifie les mots, dates et formules.');
      }
    } catch (_) {
      setState(() => _message = 'Impossible de sélectionner plusieurs pages.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(source: source, imageQuality: 85, maxWidth: 2200);
      if (!mounted || file == null) return;
      setState(() { _imagePath = file.path; _busy = true; _message = 'Lecture de la page…'; });
      try {
        if (kIsWeb) {
          throw UnsupportedError('Sur le site, sélectionne une image puis colle le texte reconnu par ton outil OCR dans la zone ci-dessous. La reconnaissance intégrée au navigateur sera activée dans une prochaine mise à jour.');
        }
        final extracted = await ocr.recognizeCourseText(file.path);
        if (extracted.trim().isEmpty) {
          setState(() => _message = 'Aucun texte reconnu. Essaie avec une photo plus nette, bien éclairée et prise de face.');
        } else {
          final existing = _text.text.trim();
          _text.text = existing.isEmpty ? extracted : '${existing}\n\n--- Page suivante ---\n${extracted}';
          setState(() => _message = 'Texte reconnu. Relis-le et corrige les mots incertains avant de l’enregistrer.');
        }
      } on UnsupportedError catch (e) {
        setState(() => _message = e.message?.toString() ?? 'Reconnaissance non disponible sur cet appareil.');
      } catch (_) {
        setState(() => _message = 'La lecture a échoué. Tu peux saisir ou coller le texte manuellement.');
      }
    } catch (_) {
      setState(() => _message = 'Impossible d’ouvrir la caméra ou la galerie.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (_text.text.trim().length < 20) {
      setState(() => _message = 'Ajoute au moins quelques lignes du cours avant de continuer.');
      return;
    }
    if (_text.text.length > ScannedCourseService.maxCourseCharacters) {
      setState(() => _message = 'Le cours dépasse 80 000 caractères. Enregistre-le en plusieurs chapitres.');
      return;
    }
    if (_shareWithCommunity &&
        (_level.text.trim().isEmpty || _subject.text.trim().isEmpty || _chapter.text.trim().isEmpty)) {
      setState(() => _message = 'Pour proposer ton cours à tous, précise la classe, la matière et le chapitre.');
      return;
    }
    setState(() { _busy = true; _message = 'Organisation et sauvegarde du cours…'; });
    try {
      final now = DateTime.now();
      final title = _title.text.trim().isEmpty ? 'Cours du ${now.day}/${now.month}/${now.year}' : _title.text.trim();
      final course = ScannedCourse(
        id: now.microsecondsSinceEpoch.toString(),
        title: title,
        level: _level.text.trim(),
        subject: _subject.text.trim(),
        chapter: _chapter.text.trim(),
        originalText: _text.text.trim(),
        organizedText: ScannedCourseService.organize(_text.text),
        updatedAt: now,
      );
      await ScannedCourseService.save(course);
      var shareMessage = '';
      if (_shareWithCommunity) {
        try {
          await SharedCourseContributionService.submit(
            level: course.level, subject: course.subject, chapter: course.chapter,
            title: course.title, content: course.originalText,
          );
          shareMessage = ' Proposition envoyée pour vérification avant diffusion.';
        } catch (error) {
          shareMessage = ' Le cours reste enregistré dans ton espace, mais le partage a échoué : ${error.toString().replaceFirst('Bad state: ', '')}';
        }
      }
      await _refresh();
      if (!mounted) return;
      setState(() {
        _title.clear(); _level.clear(); _subject.clear(); _chapter.clear(); _text.clear(); _imagePath = null;
        _message = 'Cours enregistré dans ton espace privé. Tu peux le retrouver et le réviser.' + shareMessage;
      });
    } catch (_) {
      setState(() => _message = 'La sauvegarde a échoué. Vérifie ta connexion ou réessaie.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _open(ScannedCourse course) {
    showModalBottomSheet<void>(
      context: context, isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false, initialChildSize: .85,
        builder: (context, controller) => ListView(
          controller: controller, padding: const EdgeInsets.all(18),
          children: [
            Text(course.title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
            Text('${course.level} • ${course.subject} • ${course.chapter}'),
            const SizedBox(height: 14),
            Text(course.organizedText),
            const SizedBox(height: 18),
            const Text('Questions pour t’entraîner', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ...ScannedCourseService.buildPracticeQuestions(course.originalText).asMap().entries.map((e) =>
              ListTile(leading: CircleAvatar(child: Text('${e.key + 1}')), title: Text(e.value))),
            const Text('Ces questions sont des pistes de compréhension. Les réponses doivent être vérifiées à partir du cours et du professeur.'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(leading: const ProfTogoMenuButton(), title: const Text('Scanner mon cours')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF087443), Color(0xFF034D35)]),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.document_scanner_rounded, color: Colors.white, size: 36),
          SizedBox(height: 10),
          Text('Le cours de ton professeur devient ton cours ProfTogo',
            style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
          SizedBox(height: 6),
          Text('Photographie ou sélectionne plusieurs pages dans l’ordre, vérifie le texte reconnu, puis enregistre tout le chapitre dans ton cartable personnel.',
            style: TextStyle(color: Colors.white)),
        ]),
      ),
      const SizedBox(height: 14),
      Wrap(spacing: 10, runSpacing: 10, children: [
        FilledButton.icon(onPressed: _busy ? null : () => _pick(ImageSource.camera),
          icon: const Icon(Icons.camera_alt), label: const Text('Photographier')),
        OutlinedButton.icon(onPressed: _busy ? null : () => _pick(ImageSource.gallery),
          icon: const Icon(Icons.photo_library_outlined), label: const Text('Choisir une image')),
        OutlinedButton.icon(onPressed: _busy ? null : _pickMultiplePages,
          icon: const Icon(Icons.collections_outlined), label: const Text('Ajouter plusieurs pages')),
      ]),
      const SizedBox(height: 14),
      TextField(controller: _title, decoration: const InputDecoration(labelText: 'Titre du cours', border: OutlineInputBorder())),
      const SizedBox(height: 10),
      TextField(controller: _level, decoration: const InputDecoration(labelText: 'Classe (ex. 5e, CM2)', border: OutlineInputBorder())),
      const SizedBox(height: 10),
      TextField(controller: _subject, decoration: const InputDecoration(labelText: 'Matière', border: OutlineInputBorder())),
      const SizedBox(height: 10),
      TextField(controller: _chapter, decoration: const InputDecoration(labelText: 'Chapitre / leçon', border: OutlineInputBorder())),
      const SizedBox(height: 10),
      TextField(controller: _text, minLines: 8, maxLines: 18,
        maxLength: ScannedCourseService.maxCourseCharacters,
        decoration: const InputDecoration(
          alignLabelWithHint: true, labelText: 'Texte reconnu ou texte du cours à coller ici',
          hintText: 'Vérifie les mots, dates, formules et définitions avant de sauvegarder.',
          border: OutlineInputBorder())),
      const SizedBox(height: 8),
      Card(
        child: CheckboxListTile(
          value: _shareWithCommunity,
          onChanged: _busy ? null : (value) => setState(() => _shareWithCommunity = value ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('Proposer une copie à la bibliothèque commune'),
          subtitle: const Text('Facultatif. Ton cours personnel reste privé. Seule une copie est envoyée après ton accord. Vérifie qu’elle ne contient aucun nom, photo, numéro ou renseignement personnel. La copie sera contrôlée avant d’être proposée aux autres élèves.'),
        ),
      ),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: _busy ? null : _save,
        icon: const Icon(Icons.auto_fix_high_rounded), label: const Text('Organiser et enregistrer mon cours')),
      if (_busy) const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator())),
      if (_message != null) Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Text(_message!)),
      const Divider(height: 30),
      const Text('Mon cartable de cours scannés', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
      if (_saved.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Text('Tes cours enregistrés apparaîtront ici.')),
      ..._saved.map((course) => Card(child: ListTile(
        leading: const Icon(Icons.menu_book_rounded, color: Color(0xFF087443)),
        title: Text(course.title), subtitle: Text('${course.level} • ${course.subject}'),
        trailing: const Icon(Icons.chevron_right), onTap: () => _open(course),
      ))),
    ]),
  );
}
