import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/luxe.dart';

/// En-tête de l'accueil : logo, liens Home / About / Contact, bouton Explore.
class HomeHeader extends StatelessWidget {
  final VoidCallback onHome;
  final VoidCallback onAbout;
  final VoidCallback onContact;
  final VoidCallback onExplore;

  const HomeHeader({
    super.key,
    required this.onHome,
    required this.onAbout,
    required this.onContact,
    required this.onExplore,
  });

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: wide ? 48 : 20, vertical: 22),
      child: Row(
        children: [
          BrandMark(onTap: onHome),
          const Spacer(),
          if (wide) ...[
            NavLink(label: 'Home', active: true, onTap: onHome),
            const SizedBox(width: 36),
            NavLink(label: 'About', onTap: onAbout),
            const SizedBox(width: 36),
            NavLink(label: 'Contact', onTap: onContact),
            const SizedBox(width: 48),
          ],
          LuxeButton(
            label: 'Explore',
            icon: Icons.arrow_forward_rounded,
            onPressed: onExplore,
          ),
        ],
      ),
    );
  }
}

/// Lien de navigation : souligné doré animé quand il est actif ou survolé.
class NavLink extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const NavLink({
    super.key,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Hoverable(
      onTap: onTap,
      semanticLabel: label,
      builder: (context, hovered) {
        final on = active || hovered;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontFamily: Fonts.sans,
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
                color: on ? AppColors.gold : AppColors.text,
              ),
              child: Text(label),
            ),
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              height: 1.5,
              width: active ? 34 : (hovered ? 22 : 0),
              color: AppColors.gold,
            ),
          ],
        );
      },
    );
  }
}
