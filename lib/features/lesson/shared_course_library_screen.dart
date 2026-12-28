import 'package:flutter/material.dart';
import '../../core/shared_course_contribution_service.dart';
import '../../shared/widgets/menu_button.dart';

class SharedCourseLibraryScreen extends StatefulWidget {
  const SharedCourseLibraryScreen({super.key});
  @override
  State<SharedCourseLibraryScreen> createState() => _SharedCourseLibraryScreenState();
}

class _SharedCourseLibraryScreenState extends State<SharedCourseLibraryScreen> {
  final _level = TextEditingController();
  final _subject = TextEditingController();
  bool _busy = false;
  String? _message;
  List<SharedCourseResource> _courses = [];

  @override
  void dispose() {
    _level.dispose();
    _subject.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (_level.text.trim().isEmpty || _subject.text.trim().isEmpty) {
      setState(() => _message = 'Précise la classe et la matière.');
      return;
    }
    setState(() { _busy = true; _message = null; });
    try {
      final results = await SharedCourseContributionService.loadLibrary(
        level: _level.text, subject: _subject.text,
      );
      if (!mounted) return;
      setState(() {
        _courses = results;
        _message = results.isEmpty
            ? 'Aucun cours validé pour cette classe et cette matière pour le moment.'
            : '${results.length} cours validé(s) trouvé(s).';
      });
    } catch (e) {
      if (mounted) setState(() => _message = e.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _open(SharedCourseResource course) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .85,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(18),
          children: [
            Text(course.title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
            Text('${course.level} • ${course.subject} • ${course.chapter}'),
            const SizedBox(height: 16),
            SelectableText(course.content),
            const SizedBox(height: 20),
            const Text('Cours communautaire vérifié avant publication. Compare-le toujours avec les consignes de ton professeur.'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(leading: const ProfTogoMenuButton(), title: const Text('Bibliothèque commune')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Les cours proposés par les élèves et validés avant leur diffusion.', style: TextStyle(fontSize: 16)),
        const SizedBox(height: 14),
        TextField(controller: _level, decoration: const InputDecoration(labelText: 'Classe (ex. 5e, CM2)', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: _subject, decoration: const InputDecoration(labelText: 'Matière', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _busy ? null : _search,
          icon: const Icon(Icons.search),
          label: const Text('Rechercher les cours validés'),
        ),
        if (_busy) const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator())),
        if (_message != null) Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(_message!)),
        ..._courses.map((course) => Card(
          child: ListTile(
            leading: const Icon(Icons.menu_book_rounded, color: Color(0xFF087443)),
            title: Text(course.title),
            subtitle: Text('${course.level} • ${course.subject} • ${course.chapter}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(course),
          ),
        )),
      ],
    ),
  );
}
