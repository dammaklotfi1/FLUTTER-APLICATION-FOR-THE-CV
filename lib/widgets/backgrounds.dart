import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Fond "cinéma" de l'accueil, dessiné entièrement en code (CustomPainter) :
/// lueurs, architecture courbe, rubans de lumière, ligne d'horizon de ville
/// et particules dorées qui montent lentement.
///
/// Deux couches : une couche FIXE (dessinée une fois, RepaintBoundary) et
/// une couche ANIMÉE très légère (les particules) -> bonnes performances.
class CinematicBackground extends StatefulWidget {
  const CinematicBackground({super.key});

  @override
  State<CinematicBackground> createState() => _CinematicBackgroundState();
}

class _CinematicBackgroundState extends State<CinematicBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 60),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(child: CustomPaint(painter: _ScenePainter())),
        RepaintBoundary(child: CustomPaint(painter: _ParticlesPainter(_controller))),
      ],
    );
  }
}

void _glow(Canvas canvas, Offset center, double radius, Color color) {
  final rect = Rect.fromCircle(center: center, radius: radius);
  canvas.drawCircle(
    center,
    radius,
    Paint()
      ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
          .createShader(rect),
  );
}

class _ScenePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    // 1. Fond : dégradé vertical très sombre.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0D0E18), Color(0xFF090A10), Color(0xFF07080C)],
        ).createShader(rect),
    );

    // 2. Lueurs (violet à gauche, cyan à droite, or derrière le titre).
    _glow(canvas, Offset(w * 0.14, h * 0.62), w * 0.42,
        AppColors.violet.withValues(alpha: 0.20));
    _glow(canvas, Offset(w * 0.88, h * 0.66), w * 0.36,
        AppColors.cyan.withValues(alpha: 0.08));
    _glow(canvas, Offset(w * 0.5, h * 0.22), w * 0.32,
        AppColors.gold.withValues(alpha: 0.05));

    // 3. Architecture courbe (en haut à droite) : arcs + montants + fenêtres.
    // Sur téléphone, elle est repoussée dans le coin et plus discrète pour
    // ne pas gêner la lecture du titre.
    final narrow = w < 720;
    final fade = narrow ? 0.55 : 1.0;
    final center = narrow ? Offset(w * 1.30, -h * 0.10) : Offset(w * 1.04, -h * 0.06);
    final inner = math.max(w * 0.30, 260.0);
    const floors = 15;
    final gap = math.max(w * 0.02, 16.0);
    for (int i = 0; i <= floors; i++) {
      final r = inner + i * gap;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        math.pi / 2,
        math.pi / 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = AppColors.gold
              .withValues(alpha: (0.13 - i * 0.007).clamp(0.025, 1) * fade),
      );
    }
    final rnd = math.Random(7);
    const mullions = 30;
    for (int k = 0; k <= mullions; k++) {
      final a = math.pi / 2 + k * (math.pi / 2) / mullions;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        center + dir * inner,
        center + dir * (inner + floors * gap),
        Paint()
          ..strokeWidth = 1
          ..color = AppColors.gold.withValues(alpha: 0.045 * fade),
      );
      // Fenêtres allumées au hasard (graine fixe : toujours le même dessin).
      for (int i = 0; i < floors; i++) {
        if (rnd.nextDouble() < 0.16) {
          final mid = a + (math.pi / 2) / mullions / 2;
          final p = center +
              Offset(math.cos(mid), math.sin(mid)) * (inner + (i + 0.5) * gap);
          canvas.drawCircle(
            p,
            1.6,
            Paint()
              ..color = const Color(0xFFFFD79A)
                  .withValues(alpha: 0.18 + rnd.nextDouble() * 0.3),
          );
        }
      }
    }

    // 4. Rubans de lumière violets (en bas à gauche) et dorés (à droite).
    for (int j = 0; j < 6; j++) {
      final path = Path()
        ..moveTo(-w * 0.05, h * (0.98 - j * 0.014))
        ..cubicTo(w * 0.16, h * (0.52 - j * 0.02), w * 0.30, h * 0.98,
            w * 0.58, h * (0.80 - j * 0.016));
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = AppColors.violet.withValues(alpha: 0.26 - j * 0.035),
      );
    }
    for (int j = 0; j < 4; j++) {
      final path = Path()
        ..moveTo(w * 0.55, h * (1.02 - j * 0.01))
        ..cubicTo(w * 0.72, h * (0.70 - j * 0.02), w * 0.86, h * 0.92,
            w * 1.05, h * (0.58 - j * 0.015));
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = AppColors.gold.withValues(alpha: 0.14 - j * 0.03),
      );
    }

    // 5. Ligne d'horizon de la ville avec fenêtres éclairées.
    final city = math.Random(21);
    double x = -10;
    while (x < w + 10) {
      final bw = 18 + city.nextDouble() * 46;
      final edge = ((x / w) - 0.5).abs() * 2; // plus haut sur les bords
      final bh = h * (0.05 + city.nextDouble() * 0.15) * (0.7 + edge * 0.9);
      final top = h - bh;
      canvas.drawRect(
        Rect.fromLTWH(x, top, bw, bh),
        Paint()..color = const Color(0xFF0C0D16),
      );
      canvas.drawLine(
        Offset(x, top),
        Offset(x + bw, top),
        Paint()..color = AppColors.gold.withValues(alpha: 0.08),
      );
      for (double wy = top + 6; wy < h - 4; wy += 7) {
        for (double wx = x + 4; wx < x + bw - 4; wx += 6) {
          if (city.nextDouble() < 0.10) {
            canvas.drawRect(
              Rect.fromLTWH(wx, wy, 2, 3),
              Paint()
                ..color = const Color(0xFFFFD79A)
                    .withValues(alpha: 0.18 + city.nextDouble() * 0.35),
            );
          }
        }
      }
      x += bw + city.nextDouble() * 5;
    }

    // Tour élancée avec flèche.
    final tx = w * 0.74;
    final towerTop = h * 0.58;
    canvas.drawRect(Rect.fromLTWH(tx, towerTop, 26, h - towerTop),
        Paint()..color = const Color(0xFF0E0F19));
    canvas.drawLine(Offset(tx + 13, towerTop), Offset(tx + 13, towerTop - h * 0.06),
        Paint()
          ..strokeWidth = 1.2
          ..color = AppColors.gold.withValues(alpha: 0.35));
    for (double wy = towerTop + 8; wy < h; wy += 9) {
      canvas.drawRect(Rect.fromLTWH(tx + 5, wy, 16, 1.5),
          Paint()..color = const Color(0xFFFFD79A).withValues(alpha: 0.16));
    }

    // 6. Brume : la ville se fond dans le noir en bas.
    final fog = Rect.fromLTWH(0, h * 0.80, w, h * 0.20);
    canvas.drawRect(
      fog,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.background.withValues(alpha: 0), AppColors.background.withValues(alpha: 0.85)],
        ).createShader(fog),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Particle {
  final double x, y, speed, radius, alpha, phase;
  final bool gold;

  const _Particle(this.x, this.y, this.speed, this.radius, this.alpha, this.phase, this.gold);
}

final List<_Particle> _particles = () {
  final r = math.Random(11);
  return List.generate(46, (_) {
    return _Particle(
      r.nextDouble(),
      r.nextDouble(),
      0.4 + r.nextDouble() * 0.9, // tours d'écran par cycle
      0.6 + r.nextDouble() * 1.3,
      0.15 + r.nextDouble() * 0.4,
      r.nextDouble() * math.pi * 2,
      r.nextDouble() < 0.7,
    );
  });
}();

class _ParticlesPainter extends CustomPainter {
  final Animation<double> animation;

  _ParticlesPainter(this.animation) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    for (final p in _particles) {
      final y = (((p.y - t * p.speed) % 1) + 1) % 1 * size.height;
      final x = p.x * size.width + math.sin(t * math.pi * 2 * 3 + p.phase) * 14;
      final twinkle = 0.6 + 0.4 * math.sin(t * math.pi * 2 * 8 + p.phase);
      canvas.drawCircle(
        Offset(x, y),
        p.radius,
        Paint()
          ..color = (p.gold ? AppColors.gold : Colors.white)
              .withValues(alpha: p.alpha * twinkle),
      );
    }
  }

  @override
  bool shouldRepaint(_ParticlesPainter oldDelegate) => false;
}

/// Bannière du portfolio : bâtiment courbe illuminé, tours et horizon doré.
class ArchitectureBanner extends StatelessWidget {
  final Widget child;
  final double height;
  final Color accent;

  const ArchitectureBanner({
    super.key,
    required this.child,
    required this.height,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(child: CustomPaint(painter: _BannerPainter(accent))),
            // Voile sombre au centre pour la lisibilité du texte.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 0.9,
                  colors: [Color(0xB3090A10), Color(0x33090A10)],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.lineSoft),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

class _BannerPainter extends CustomPainter {
  final Color accent;

  _BannerPainter(this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    // Ciel nocturne qui se réchauffe vers l'horizon.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0B0C15), Color(0xFF131420), Color(0xFF1D1912)],
          stops: [0, 0.65, 1],
        ).createShader(rect),
    );
    _glow(canvas, Offset(w * 0.5, h * 0.95), w * 0.5,
        AppColors.gold.withValues(alpha: 0.16));
    _glow(canvas, Offset(w * 0.12, h * 0.2), w * 0.3, accent.withValues(alpha: 0.12));

    // Étoiles.
    final stars = math.Random(3);
    for (int i = 0; i < 40; i++) {
      canvas.drawCircle(
        Offset(stars.nextDouble() * w, stars.nextDouble() * h * 0.5),
        stars.nextDouble() * 0.9 + 0.3,
        Paint()..color = Colors.white.withValues(alpha: 0.1 + stars.nextDouble() * 0.3),
      );
    }

    // Bâtiment courbe : étages en ellipses superposées avec fenêtres.
    final cx = w * 0.5;
    final base = h * 0.98;
    final win = math.Random(5);
    for (int f = 0; f < 9; f++) {
      final y = base - f * h * 0.065;
      final hw = w * (0.36 - f * 0.018);
      final oval = Rect.fromCenter(center: Offset(cx, y), width: hw * 2, height: h * 0.22);
      canvas.drawArc(
        oval,
        math.pi,
        math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = AppColors.gold.withValues(alpha: 0.10 + f * 0.012),
      );
      for (int k = 1; k < 40; k++) {
        if (win.nextDouble() < 0.45) {
          final a = math.pi + k * math.pi / 40;
          final p = Offset(cx + math.cos(a) * hw, y + math.sin(a) * h * 0.11);
          canvas.drawRect(
            Rect.fromCenter(center: p.translate(0, 4), width: 3, height: 4),
            Paint()
              ..color = const Color(0xFFFFD08A)
                  .withValues(alpha: 0.18 + win.nextDouble() * 0.35),
          );
        }
      }
    }

    // Tours de part et d'autre.
    void tower(double x, double width, double top) {
      canvas.drawRect(Rect.fromLTWH(x, top, width, h - top),
          Paint()..color = const Color(0xFF0D0E18));
      canvas.drawLine(Offset(x, top), Offset(x + width, top),
          Paint()..color = AppColors.gold.withValues(alpha: 0.25));
      for (double y = top + 8; y < h; y += 8) {
        if (win.nextDouble() < 0.6) {
          canvas.drawRect(Rect.fromLTWH(x + 4, y, width - 8, 1.6),
              Paint()..color = const Color(0xFFFFD08A).withValues(alpha: 0.15));
        }
      }
    }

    tower(w * 0.80, w * 0.05, h * 0.18);
    tower(w * 0.87, w * 0.035, h * 0.42);
    tower(w * 0.10, w * 0.04, h * 0.36);
    tower(w * 0.155, w * 0.03, h * 0.55);
  }

  @override
  bool shouldRepaint(_BannerPainter oldDelegate) => oldDelegate.accent != accent;
}
