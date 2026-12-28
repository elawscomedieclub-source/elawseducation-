import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../features/home/home_screen.dart';
import '../../features/subjects/subjects_screen.dart';
import '../../features/lesson/supplemental_curriculum_screen.dart';
import '../../features/progress/progress_screen.dart';
import '../../features/voice/voice_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/diagnostic/student_diagnostic_screen.dart';
import '../../features/progress/pedagogical_intelligence_screen.dart';
import '../../features/lesson/course_scanner_screen.dart';
import '../../features/lesson/shared_course_library_screen.dart';
import '../../features/reading/reading_coach_screen.dart';
import '../../features/reading/learn_lessons_screen.dart';
import '../../features/reading/reading_basics_screen.dart';
import 'menu_button.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});
  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;
  final _screens = const [HomeScreen(), SubjectsScreen(), VoiceScreen(), ProgressScreen(), ProfileScreen()];

  void _goTo(int index) {
    Navigator.of(context).pop();
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: profTogoScaffoldKey,
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            physics: const ClampingScrollPhysics(),
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF006A4E), Color(0xFF003F30)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 62,
                    height: 62,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFFFCE00), width: 2),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SvgPicture.asset('assets/icons/proftogo_icon.svg', fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('PROFTOGO', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
                  const Text('APPRENDRE • PROGRESSER • RÉUSSIR', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: .5)),
                ]),
              ),
              _menuSection('DÉCOUVRIR'),
              _menuItem(Icons.home_outlined, 'Accueil', 0),
              _menuItem(Icons.menu_book_outlined, 'Matières et cours', 1),
              ListTile(
                leading: const Icon(Icons.auto_stories_rounded),
                title: const Text('Cours et exercices bonus', style: TextStyle(fontWeight: FontWeight.w800)),
                subtitle: const Text('Leçons supplémentaires pour toutes les classes'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const SupplementalCurriculumScreen(),
                  ));
                },
              ),
              ListTile(
                leading: const Icon(Icons.document_scanner_rounded, color: Color(0xFF087443)),
                title: const Text('Scanner mon cours', style: TextStyle(fontWeight: FontWeight.w900)),
                subtitle: const Text('Photographier, organiser et réviser mes notes'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const CourseScannerScreen(),
                  ));
                },
              ),
              ListTile(
                leading: const Icon(Icons.public_rounded, color: Color(0xFF087443)),
                title: const Text('Bibliothèque commune', style: TextStyle(fontWeight: FontWeight.w900)),
                subtitle: const Text('Cours partagés et validés pour tous'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const SharedCourseLibraryScreen(),
                  ));
                },
              ),
              _menuSection('S’ENTRAÎNER ET APPRENDRE'),
              ListTile(
                leading: const Icon(Icons.auto_stories_rounded, color: Color(0xFF006A4E)),
                title: const Text('Apprendre mes cours', style: TextStyle(fontWeight: FontWeight.w900)),
                subtitle: const Text('Le professeur lit, t’écoute et t’aide à mémoriser'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const LearnLessonsScreen(),
                  ));
                },
              ),
              _menuItem(Icons.mic_none, 'Professeur vocal', 2),
              ListTile(
                leading: const Icon(Icons.spellcheck_rounded),
                title: const Text('Atelier sons et syllabes', style: TextStyle(fontWeight: FontWeight.w800)),
                subtitle: const Text('Des lettres aux petites phrases'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const ReadingBasicsScreen(),
                  ));
                },
              ),
              ListTile(
                leading: const Icon(Icons.menu_book_rounded),
                title: const Text('Mon coach de lecture', style: TextStyle(fontWeight: FontWeight.w800)),
                subtitle: const Text('Prononciation, mots et fluidité'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const ReadingCoachScreen(),
                  ));
                },
              ),
              _menuSection('SUIVRE MES PROGRÈS'),
              _menuItem(Icons.insights_outlined, 'Ma progression', 3),
              ListTile(
                leading: const Icon(Icons.psychology_alt_rounded),
                title: const Text('Mon diagnostic intelligent', style: TextStyle(fontWeight: FontWeight.w800)),
                subtitle: const Text('Mes difficultés et mes solutions'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const StudentDiagnosticScreen(),
                  ));
                },
              ),
              ListTile(
                leading: const Icon(Icons.psychology_alt_rounded, color: Color(0xFF087443)),
                title: const Text('ProfTogo Évolutif', style: TextStyle(fontWeight: FontWeight.w900)),
                subtitle: const Text('Conseils adaptés à mes résultats'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const PedagogicalIntelligenceScreen(),
                  ));
                },
              ),
              _menuSection('MON ESPACE'),
              _menuItem(Icons.person_outline, 'Mon profil', 4),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.download_rounded, color: Color(0xFF006A4E)),
                title: const Text('Télécharger l’application APK', style: TextStyle(fontWeight: FontWeight.w900)),
                subtitle: const Text('Téléchargement direct de la dernière version Android'),
                onTap: () async {
                  Navigator.of(context).pop();
                  // URL permanente : GitHub sert le fichier PROFTOGO.apk
                  // de la dernière publication, sans passer par la liste des versions.
                  final uri = Uri.parse(
                    'https://github.com/elawscomedieclub-source/elawseducation-/releases/latest/download/PROFTOGO.apk',
                  );
                  try {
                    final opened = await launchUrl(
                      uri,
                      mode: LaunchMode.externalApplication,
                    );
                    if (!opened && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Le téléchargement n’a pas pu être ouvert. Vérifie ta connexion Internet puis réessaie.')),
                      );
                    }
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Une erreur empêche l’ouverture du téléchargement. Réessaie dans quelques instants.')),
                      );
                    }
                  }
                },
              ),
              const Divider(),
              const ListTile(leading: Icon(Icons.info_outline), title: Text('À propos de PROFTOGO'), subtitle: Text('Application éducative pour le Togo')),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 18),
                child: Text(
                  'APPRENDRE • COMPRENDRE • RÉUSSIR',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: .4),
                ),
              ),
            ],
          ),
        ),
      ),
      body: IndexedStack(index: _currentIndex, children: _screens),

    );
  }

  Widget _menuSection(String label) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 18, 16, 6),
    child: Text(
      label,
      style: const TextStyle(
        color: Color(0xFF006A4E),
        fontSize: 10,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.1,
      ),
    ),
  );

  Widget _menuItem(IconData icon, String label, int index) => ListTile(
    leading: Icon(icon),
    title: Text(label),
    selected: _currentIndex == index,
    selectedColor: const Color(0xFF006A4E),
    onTap: () => _goTo(index),
  );
}
