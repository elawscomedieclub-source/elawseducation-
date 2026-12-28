import 'package:flutter/material.dart';
import '../../core/pedagogical_intelligence_service.dart';
import '../../core/progress_service.dart';
import '../../shared/widgets/menu_button.dart';

class PedagogicalIntelligenceScreen extends StatefulWidget {
  const PedagogicalIntelligenceScreen({super.key});

  @override
  State<PedagogicalIntelligenceScreen> createState() => _PedagogicalIntelligenceScreenState();
}

class _PedagogicalIntelligenceScreenState extends State<PedagogicalIntelligenceScreen> {
  late Future<List<PedagogicalInsight>> _future;

  Future<List<PedagogicalInsight>> _load() async {
    final attempts = await ProgressService.loadAttemptHistory();
    return PedagogicalIntelligenceService.analyze(attempts);
  }

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: const ProfTogoMenuButton(),
      title: const Text('ProfTogo Évolutif'),
      actions: [IconButton(
        tooltip: 'Actualiser',
        onPressed: () => setState(() => _future = _load()),
        icon: const Icon(Icons.refresh),
      )],
    ),
    body: FutureBuilder<List<PedagogicalInsight>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(child: Text('Les conseils ne sont pas disponibles pour le moment.'));
        }
        final insights = snapshot.data ?? const <PedagogicalInsight>[];
        final weak = insights.where((i) => i.status == 'À renforcer').length;
        final mastered = insights.where((i) => i.status == 'Acquis à confirmer').length;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF087443), Color(0xFF03452F)],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.psychology_alt_rounded, color: Colors.white, size: 34),
                  SizedBox(height: 10),
                  Text('Ton parcours apprend de tes réponses',
                    style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Text('ProfTogo repère les notions à revoir, suit tes progrès et adapte ses conseils à tes résultats récents.',
                    style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: _stat('À renforcer', '$weak', Icons.lightbulb_outline)),
              const SizedBox(width: 10),
              Expanded(child: _stat('À confirmer', '$mastered', Icons.verified_outlined)),
            ]),
            const SizedBox(height: 18),
            const Text('Mes recommandations', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (insights.isEmpty)
              const Card(child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Tes premières recommandations apparaîtront après quelques exercices corrigés. Continue à apprendre : ProfTogo analysera tes résultats au fil du parcours.'),
              ))
            else
              ...insights.map((item) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(item.lessonId, style: const TextStyle(fontWeight: FontWeight.bold))),
                      Text('${item.successPercent} %', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF087443))),
                    ]),
                    const SizedBox(height: 5),
                    Text('${item.status} • ${item.attempts} réponses • ${item.errors} erreur(s)'),
                    const SizedBox(height: 7),
                    Text(item.recommendation),
                  ]),
                ),
              )),
            const SizedBox(height: 12),
            const Card(child: Padding(
              padding: EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Intelligence collective protégée', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 6),
                Text('La prochaine étape analysera uniquement des indicateurs pédagogiques agrégés par classe, matière et notion. Aucun nom, mot de passe, photo, enregistrement vocal ou réponse libre ne doit être partagé. Cette fonction collective ne sera activée qu’après déploiement et vérification du serveur sécurisé.'),
              ]),
            )),
          ],
        );
      },
    ),
  );

  Widget _stat(String label, String value, IconData icon) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(children: [
        Icon(icon, color: const Color(0xFF087443)),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, textAlign: TextAlign.center),
      ]),
    ),
  );
}
