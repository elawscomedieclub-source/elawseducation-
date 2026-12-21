import '../../shared/widgets/menu_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/school_level_provider.dart';
import '../../data/sample/sample_data.dart';
import '../../data/sample/annual_core_catalog.dart';
import '../../data/models/models.dart';
import 'subject_detail_screen.dart';
import 'primary_year_plan_screen.dart';
import 'composition_screen.dart';
import 'cp1_completion_screen.dart';
import 'cp2_completion_screen.dart';
import 'ce1_completion_screen.dart';
import 'ce2_completion_screen.dart';
import 'cm1_completion_screen.dart';
import 'cm2_completion_screen.dart';
import 'sixieme_completion_screen.dart';
import 'cinquieme_completion_screen.dart';
import 'quatrieme_completion_screen.dart';
import 'troisieme_completion_screen.dart';
import 'seconde_completion_screen.dart';
import 'premiere_completion_screen.dart';
import 'terminale_completion_screen.dart';

class SubjectsScreen extends ConsumerWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLevel = ref.watch(schoolLevelProvider);
    final selectedTrack = ref.watch(schoolTrackProvider);
    final selectedSeries = ref.watch(schoolSeriesProvider);
    final subjects = mergeSubjectsByPath(
      demoSubjects.where((subject) => subjectMatchesPath(subject, selectedLevel, selectedTrack, selectedSeries)),
      annualCoreSubjects.where((subject) => subjectMatchesPath(subject, selectedLevel, selectedTrack, selectedSeries)),
    );

    return Scaffold(
      appBar: AppBar(
        leading: const ProfTogoMenuButton(),
        title: const Text('Toutes les matières'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF087443), Color(0xFF034D35)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF034D35).withValues(alpha: 0.16),
                  blurRadius: 16,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.school_rounded, color: Colors.white70, size: 18),
                    SizedBox(width: 7),
                    Text('MON CARTABLE SCOLAIRE',
                        style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  selectedLevel.label +
                      (selectedLevel.index >= SchoolLevel.seconde.index
                          ? ' • ${selectedTrack.label} • Série ${selectedSeries}'
                          : ''),
                  style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text('${subjects.length} matière(s) dans ton cartable',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                const SizedBox(height: 5),
                const Text(
                  'Ouvre une matière pour retrouver tes chapitres, tes leçons et tes exercices corrigés. Avance à ton rythme !',
                  style: TextStyle(color: Colors.white70, height: 1.35),
                ),
              ],
            ),
          ),
          if (selectedLevel == SchoolLevel.cp2)
            Card(
              color: const Color(0xFFE8F5EF),
              child: ListTile(
                leading: const Icon(Icons.menu_book_rounded, color: Color(0xFF006A4E), size: 30),
                title: const Text('Complément CP2 • Trois trimestres',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${Cp2CompletionScreen.unitCount} unités • ${Cp2CompletionScreen.lessonCount} leçons • évaluations et corrections'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const Cp2CompletionScreen()),
                ),
              ),
            ),
          if (selectedLevel == SchoolLevel.ce1)
            Card(
              color: const Color(0xFFE8F5EF),
              child: ListTile(
                leading: const Icon(Icons.menu_book_rounded, color: Color(0xFF006A4E), size: 30),
                title: const Text('Complément CE1 • Année complète', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${Ce1CompletionScreen.unitCount} unités • ${Ce1CompletionScreen.lessonCount} leçons • exercices corrigés'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Ce1CompletionScreen())),
              ),
            ),
          if (selectedLevel == SchoolLevel.ce2)
            Card(
              color: const Color(0xFFE8F5EF),
              child: ListTile(
                leading: const Icon(Icons.menu_book_rounded, color: Color(0xFF006A4E), size: 30),
                title: const Text('Complément CE2 • Année complète', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${Ce2CompletionScreen.unitCount} unités • ${Ce2CompletionScreen.lessonCount} leçons • exercices corrigés'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Ce2CompletionScreen())),
              ),
            ),
          if (selectedLevel == SchoolLevel.cm1)
            Card(
              color: const Color(0xFFE8F5EF),
              child: ListTile(
                leading: const Icon(Icons.menu_book_rounded, color: Color(0xFF006A4E), size: 30),
                title: const Text('Complément CM1 • Année complète', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${Cm1CompletionScreen.unitCount} unités • ${Cm1CompletionScreen.lessonCount} leçons • exercices corrigés'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Cm1CompletionScreen())),
              ),
            ),
          if (selectedLevel == SchoolLevel.cm2)
            Card(
              color: const Color(0xFFE8F5EF),
              child: ListTile(
                leading: const Icon(Icons.menu_book_rounded, color: Color(0xFF006A4E), size: 30),
                title: const Text('Complément CM2 • Année complète', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${Cm2CompletionScreen.unitCount} unités • ${Cm2CompletionScreen.lessonCount} leçons • exercices corrigés'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Cm2CompletionScreen())),
              ),
            ),
          if (selectedLevel == SchoolLevel.terminale)
            Card(
              color: const Color(0xFFE8F5EF),
              child: ListTile(
                leading: const Icon(Icons.menu_book_rounded, color: Color(0xFF006A4E), size: 30),
                title: Text('Complément Terminale • Série $selectedSeries • BAC II', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${TerminaleCompletionScreen.unitCount} unités de consolidation • ${TerminaleCompletionScreen.lessonCount} leçons'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TerminaleCompletionScreen(track: selectedTrack, series: selectedSeries))),
              ),
            ),
          if (selectedLevel == SchoolLevel.premiere)
            Card(
              color: const Color(0xFFE8F5EF),
              child: ListTile(
                leading: const Icon(Icons.menu_book_rounded, color: Color(0xFF006A4E), size: 30),
                title: Text('Complément Première • Série $selectedSeries', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${PremiereCompletionScreen.unitCount} unités communes • ${PremiereCompletionScreen.lessonCount} leçons • exercices corrigés'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PremiereCompletionScreen(track: selectedTrack, series: selectedSeries))),
              ),
            ),
          if (selectedLevel == SchoolLevel.seconde)
            Card(
              color: const Color(0xFFE8F5EF),
              child: ListTile(
                leading: const Icon(Icons.menu_book_rounded, color: Color(0xFF006A4E), size: 30),
                title: Text('Complément Seconde • Série $selectedSeries', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${SecondeCompletionScreen.unitCount} unités communes • ${SecondeCompletionScreen.lessonCount} leçons • exercices corrigés'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SecondeCompletionScreen(track: selectedTrack, series: selectedSeries))),
              ),
            ),
          if (selectedLevel == SchoolLevel.troisieme)
            Card(
              color: const Color(0xFFE8F5EF),
              child: ListTile(
                leading: const Icon(Icons.menu_book_rounded, color: Color(0xFF006A4E), size: 30),
                title: const Text('Complément 3ème • Année complète • BEPC', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${TroisiemeCompletionScreen.unitCount} unités • ${TroisiemeCompletionScreen.lessonCount} leçons • exercices corrigés'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TroisiemeCompletionScreen())),
              ),
            ),
          if (selectedLevel == SchoolLevel.quatrieme)
            Card(
              color: const Color(0xFFE8F5EF),
              child: ListTile(
                leading: const Icon(Icons.menu_book_rounded, color: Color(0xFF006A4E), size: 30),
                title: const Text('Complément 4ème • Année complète', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${QuatriemeCompletionScreen.unitCount} unités • ${QuatriemeCompletionScreen.lessonCount} leçons • exercices corrigés'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuatriemeCompletionScreen())),
              ),
            ),
          if (selectedLevel == SchoolLevel.cinquieme)
            Card(
              color: const Color(0xFFE8F5EF),
              child: ListTile(
                leading: const Icon(Icons.menu_book_rounded, color: Color(0xFF006A4E), size: 30),
                title: const Text('Complément 5ème • Année complète', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${CinquiemeCompletionScreen.unitCount} unités • ${CinquiemeCompletionScreen.lessonCount} leçons • exercices corrigés'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CinquiemeCompletionScreen())),
              ),
            ),
          if (selectedLevel == SchoolLevel.sixieme)
            Card(
              color: const Color(0xFFE8F5EF),
              child: ListTile(
                leading: const Icon(Icons.menu_book_rounded, color: Color(0xFF006A4E), size: 30),
                title: const Text('Complément 6ème • Année complète', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${SixiemeCompletionScreen.unitCount} unités • ${SixiemeCompletionScreen.lessonCount} leçons • exercices corrigés'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SixiemeCompletionScreen())),
              ),
            ),
          if (selectedLevel == SchoolLevel.cp1)
            Card(
              color: const Color(0xFFE8F5EF),
              child: ListTile(
                leading: const Icon(Icons.menu_book_rounded, color: Color(0xFF006A4E), size: 30),
                title: const Text('Complément CP1 • Trimestres 2 et 3',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${Cp1CompletionScreen.chapterCount} chapitres • ${Cp1CompletionScreen.lessonCount} leçons • exercices corrigés'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const Cp1CompletionScreen()),
                ),
              ),
            ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.assignment_turned_in, color: Color(0xFF006A4E), size: 30),
              title: const Text('Compositions trimestrielles', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Sujets d’entraînement avec note sur 20 et corrigés'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CompositionScreen(
                  level: selectedLevel, track: selectedTrack, series: selectedSeries,
                )),
              ),
            ),
          ),
          Card(
            color: const Color(0xFFE8F5EF),
            child: ListTile(
              leading: const Icon(Icons.calendar_month, color: Color(0xFF006A4E), size: 30),
              title: const Text('Progression annuelle', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(selectedLevel.index >= SchoolLevel.seconde.index
                  ? 'Voir les trois trimestres et les objectifs de la série $selectedSeries'
                  : 'Voir les trois trimestres de cette classe'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PrimaryYearPlanScreen(
                  level: selectedLevel, track: selectedTrack, series: selectedSeries,
                )),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 4, bottom: 12),
            child: Text('Mes matières', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ),
          if (subjects.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    const Icon(Icons.menu_book_outlined, size: 42, color: Color(0xFF006A4E)),
                    const SizedBox(height: 10),
                    Text('Programme ${selectedLevel.label}',
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text(
                      'Les autres matières de cette classe seront ajoutées progressivement. '
                      'Le complément CP1 disponible ci-dessus reste accessible.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            ...subjects.map((subject) => Card(
              child: ListTile(
                leading: const Icon(Icons.menu_book, color: Color(0xFF006A4E)),
                title: Text(subject.name),
                subtitle: Text('Classe : ${subject.level.label}'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SubjectDetailScreen(subject: subject)),
                ),
              ),
            )),
        ],
      ),
    );
  }
}
