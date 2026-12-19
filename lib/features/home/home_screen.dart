import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/school_level_provider.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/menu_button.dart';
import '../subjects/subjects_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final level = ref.watch(schoolLevelProvider);
    final track = ref.watch(schoolTrackProvider);
    final series = ref.watch(schoolSeriesProvider);
    final isPrimary = level.index <= SchoolLevel.cm2.index;
    final levelLabel = level.index >= SchoolLevel.seconde.index
        ? '${level.label} • ${track.label} • Série $series'
        : level.label;

    return Scaffold(
      appBar: AppBar(
        leading: const ProfTogoMenuButton(),
        title: const Text(
          'PROFTOGO',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: .7),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 36),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _QuantumWelcome(
                      levelLabel: levelLabel,
                      isPrimary: isPrimary,
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const SubjectsScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.menu_book_rounded),
                        label: const Text('Explorer mes matières'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(17),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 13),
                    Text(
                      'Tes cours, exercices et outils sont rangés dans le menu ☰.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            height: 1.45,
                          ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _QuantumWelcome extends StatelessWidget {
  final String levelLabel;
  final bool isPrimary;

  const _QuantumWelcome({
    required this.levelLabel,
    required this.isPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 270),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF071B2C), Color(0xFF075447), Color(0xFF087B68)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2600BFA5),
            blurRadius: 26,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            const Positioned(right: -48, top: -42, child: _QuantumOrb()),
            Positioned(
              right: 20,
              bottom: 18,
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 25,
                color: Colors.white.withValues(alpha: .28),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 25, 22, 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7CF7D4).withValues(alpha: .14),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: const Color(0xFF7CF7D4).withValues(alpha: .4),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.blur_on_rounded,
                          color: Color(0xFF7CF7D4),
                          size: 15,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'TON CAMPUS QUANTIQUE',
                          style: TextStyle(
                            color: Color(0xFFB7FFEA),
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    isPrimary ? 'BONJOUR, EXPLORATEUR !' : 'BIENVENUE SUR TON CAMPUS !',
                    style: const TextStyle(
                      color: Color(0xFF9CEBD6),
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    isPrimary
                        ? 'Apprendre devient une aventure.'
                        : 'Ton avenir commence ici.',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      height: 1.13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    isPrimary
                        ? 'Découvre, comprends et progresse chaque jour.'
                        : 'Comprends tes cours, entraîne-toi et avance vers la réussite.',
                    style: const TextStyle(
                      color: Color(0xFFD5F4EB),
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .11),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: .2),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.school_rounded,
                          color: Color(0xFFFFD76A),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            levelLabel,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuantumOrb extends StatefulWidget {
  const _QuantumOrb();

  @override
  State<_QuantumOrb> createState() => _QuantumOrbState();
}

class _QuantumOrbState extends State<_QuantumOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Transform.rotate(
        angle: _controller.value * 2 * math.pi,
        child: child,
      ),
      child: SizedBox(
        width: 150,
        height: 150,
        child: CustomPaint(painter: _QuantumOrbPainter()),
      ),
    );
  }
}

class _QuantumOrbPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final glow = Paint()
      ..shader = const RadialGradient(
        colors: [
          Color(0x667CF7D4),
          Color(0x2272CFFF),
          Color(0x0072CFFF),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 88));
    canvas.drawCircle(center, 88, glow);

    final orbit = Paint()
      ..color = const Color(0x887CF7D4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    for (final angle in [0.0, math.pi / 3, -math.pi / 3]) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 158, height: 62),
        orbit,
      );
      canvas.restore();
    }

    final core = Paint()
      ..shader = const RadialGradient(
        colors: [
          Color(0xFFFFFFFF),
          Color(0xFF7CF7D4),
          Color(0xFF2587B8),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 22));
    canvas.drawCircle(center, 19, core);

    final nodePaint = Paint()..color = const Color(0xFFFFD76A);
    for (final point in [
      Offset(center.dx + 78, center.dy),
      Offset(center.dx - 39, center.dy - 35),
      Offset(center.dx + 20, center.dy + 45),
    ]) {
      canvas.drawCircle(point, 4, nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _QuantumOrbPainter oldDelegate) => false;
}
