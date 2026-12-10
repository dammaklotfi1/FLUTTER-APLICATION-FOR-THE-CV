import 'package:flutter/material.dart';

import '../../data/labels.dart';
import '../../theme/app_theme.dart';
import '../../widgets/luxe.dart';
import '../home/home_header.dart';

/// Barre du haut du portfolio : logo, liens de section, mode édition et
/// « Back to Home ». Sur téléphone : menu, logo, édition, retour.
class PortfolioTopBar extends StatelessWidget {
  final Labels t;
  final bool compact;
  final bool editing;
  final VoidCallback onHome;
  final VoidCallback onToggleEdit;
  final VoidCallback? onOpenMenu;

  /// Liens rapides (About, Projects, Skills, Contact) -> index de section.
  final List<(String, int)> links;
  final ValueChanged<int> onLink;

  const PortfolioTopBar({
    super.key,
    required this.t,
    required this.compact,
    required this.editing,
    required this.onHome,
    required this.onToggleEdit,
    required this.links,
    required this.onLink,
    this.onOpenMenu,
  });

  @override
  Widget build(BuildContext context) {
    final editButton = RoundIconButton(
      icon: editing ? Icons.check_rounded : Icons.edit_outlined,
      tooltip: editing ? (t.fr ? 'Terminer l’édition' : 'Finish editing') : t.editMode,
      active: editing,
      onPressed: onToggleEdit,
    );

    return Container(
      height: 72,
      padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 28),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.85),
        border: const Border(bottom: BorderSide(color: AppColors.lineSoft)),
      ),
      child: Row(
        children: [
          if (compact && onOpenMenu != null) ...[
            RoundIconButton(
              icon: Icons.menu_rounded,
              tooltip: 'Menu',
              onPressed: onOpenMenu,
            ),
            const SizedBox(width: 12),
          ],
          BrandMark(onTap: onHome, compact: compact && MediaQuery.sizeOf(context).width < 380),
          const Spacer(),
          if (!compact) ...[
            NavLink(label: t.home, onTap: onHome),
            for (final (label, index) in links) ...[
              const SizedBox(width: 28),
              NavLink(label: label, onTap: () => onLink(index)),
            ],
            const SizedBox(width: 32),
          ],
          editButton,
          const SizedBox(width: 10),
          compact
              ? RoundIconButton(
                  icon: Icons.home_outlined,
                  tooltip: t.backHome,
                  onPressed: onHome,
                )
              : LuxeButton(
                  label: t.backHome,
                  leadingIcon: Icons.home_outlined,
                  onPressed: onHome,
                ),
        ],
      ),
    );
  }
}
