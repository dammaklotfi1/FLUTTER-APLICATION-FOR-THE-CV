import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/luxe.dart';

/// Titre principal de l'accueil : « Our Portfolios ».
class HomeHero extends StatelessWidget {
  const HomeHero({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final titleSize = w >= 1100 ? 100.0 : (w >= 720 ? 78.0 : 52.0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Petit libellé d'accueil.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: AppColors.line),
              color: AppColors.background.withValues(alpha: 0.4),
            ),
            child: const Text('WELCOME TO OUR SPACE', style: AppText.eyebrow),
          ),
          SizedBox(height: w >= 720 ? 22 : 16),
          // « Our » en ivoire, « Portfolios » en dégradé champagne.
          Text.rich(
            TextSpan(children: [
              TextSpan(text: 'Our ', style: AppText.display(titleSize, weight: FontWeight.w500)),
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFFF1DDB0), AppColors.gold, AppColors.goldSoft],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ).createShader(bounds),
                  child: Text('Portfolios',
                      style: AppText.display(titleSize, weight: FontWeight.w500)),
                ),
              ),
            ]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          Text(
            'Discover our skills, projects and achievements.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: w >= 720 ? 19 : 16,
              color: const Color(0xFFE4E0D8),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 26),
          const GoldDivider(width: 200),
        ],
      ),
    );
  }
}

/// Indicateur « Scroll down to explore » avec chevron qui flotte.
class ScrollHint extends StatefulWidget {
  final VoidCallback onTap;

  const ScrollHint({super.key, required this.onTap});

  @override
  State<ScrollHint> createState() => _ScrollHintState();
}

class _ScrollHintState extends State<ScrollHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.of(context).disableAnimations && !_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Hoverable(
      onTap: widget.onTap,
      semanticLabel: 'Scroll down to explore',
      builder: (context, hovered) => Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.mouse_outlined,
                  color: hovered ? AppColors.gold : AppColors.text, size: 22),
              const SizedBox(width: 10),
              Text('Scroll down to explore',
                  style: TextStyle(
                      color: hovered ? AppColors.gold : AppColors.text, fontSize: 14)),
            ],
          ),
          AnimatedBuilder(
            animation: _c,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, 6 * Curves.easeInOut.transform(_c.value)),
              child: child,
            ),
            child: const Icon(Icons.keyboard_arrow_down_rounded,
                color: AppColors.gold, size: 28),
          ),
        ],
      ),
    );
  }
}
