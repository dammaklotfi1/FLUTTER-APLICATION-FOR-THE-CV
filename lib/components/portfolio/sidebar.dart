import 'package:flutter/material.dart';

import '../../services/link_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/luxe.dart';
import '../../widgets/person_avatar.dart';
import 'section_props.dart';

/// Une entrée du menu latéral (icône + libellé).
class SectionNavItem {
  final IconData icon;
  final String label;

  const SectionNavItem(this.icon, this.label);
}

/// Barre latérale : identité, menu des sections avec indicateur animé,
/// phrase d'accroche et réseaux. Fixe sur ordinateur, dans un tiroir
/// (Drawer) sur téléphone.
class PortfolioSidebar extends StatelessWidget {
  final SectionProps p;
  final List<SectionNavItem> items;
  final int activeIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onEditProfile;
  final VoidCallback onReset;

  const PortfolioSidebar({
    super.key,
    required this.p,
    required this.items,
    required this.activeIndex,
    required this.onSelect,
    required this.onEditProfile,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final s = p.student;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.6),
        border: const Border(right: BorderSide(color: AppColors.lineSoft)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 32, 22, 24),
        child: Column(
          children: [
            PersonAvatar(student: s, size: 124),
            const SizedBox(height: 18),
            Text(s.fullName, textAlign: TextAlign.center, style: AppText.display(30)),
            const SizedBox(height: 10),
            Text(s.title,
                textAlign: TextAlign.center,
                style: AppText.small.copyWith(fontSize: 13.5, color: const Color(0xFFCFCBC4))),
            if (s.location.isNotEmpty) ...[
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.location_on_outlined, size: 16, color: AppColors.gold),
                  const SizedBox(width: 6),
                  Text(s.location, style: const TextStyle(fontSize: 13.5)),
                ],
              ),
            ],
            const SizedBox(height: 20),
            const GoldDivider(width: 140),
            const SizedBox(height: 20),

            // Menu des sections : l'élément actif est mis en avant.
            for (int i = 0; i < items.length; i++)
              _MenuItem(
                item: items[i],
                active: i == activeIndex,
                onTap: () => onSelect(i),
              ),

            if (p.editing) ...[
              const SizedBox(height: 16),
              LuxeButton(
                label: p.t.editProfile,
                leadingIcon: Icons.edit_outlined,
                expand: true,
                onPressed: onEditProfile,
              ),
              const SizedBox(height: 10),
              LuxeButton(
                label: p.t.resetData,
                leadingIcon: Icons.restart_alt_rounded,
                color: AppColors.danger,
                expand: true,
                onPressed: onReset,
              ),
            ],

            const SizedBox(height: 30),
            Text(
              p.t.tagline,
              textAlign: TextAlign.center,
              style: AppText.display(19, color: AppColors.gold, weight: FontWeight.w500)
                  .copyWith(fontStyle: FontStyle.italic, height: 1.3),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (s.githubUsername.isNotEmpty)
                  _Social(Icons.code_rounded, 'GitHub',
                      () => LinkService.openWeb(context, 'github.com/${s.githubUsername}')),
                if (s.linkedinUrl.isNotEmpty)
                  _Social(Icons.work_outline_rounded, 'LinkedIn',
                      () => LinkService.openWeb(context, s.linkedinUrl)),
                if (s.email.isNotEmpty)
                  _Social(Icons.mail_outline_rounded, 'Email',
                      () => LinkService.email(context, s.email)),
                if (s.phone.isNotEmpty)
                  _Social(Icons.phone_outlined, p.t.fr ? 'Téléphone' : 'Phone',
                      () => LinkService.call(context, s.phone)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final SectionNavItem item;
  final bool active;
  final VoidCallback onTap;

  const _MenuItem({required this.item, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Hoverable(
        onTap: onTap,
        semanticLabel: item.label,
        builder: (context, hovered) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: active
                ? LinearGradient(colors: [
                    AppColors.gold.withValues(alpha: 0.30),
                    AppColors.gold.withValues(alpha: 0.08),
                  ])
                : null,
            color: active ? null : (hovered ? Colors.white.withValues(alpha: 0.04) : null),
            border: Border.all(
              color: active ? AppColors.gold.withValues(alpha: 0.55) : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              // Barre lumineuse à gauche de l'élément actif.
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: active ? 3 : 0,
                height: 18,
                margin: EdgeInsets.only(right: active ? 12 : 0),
                decoration: BoxDecoration(
                  color: AppColors.gold,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Icon(item.icon,
                  size: 19,
                  color: active || hovered ? AppColors.gold : AppColors.muted),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                    color: active || hovered ? AppColors.text : const Color(0xFFCFCBC4),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Social extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _Social(this.icon, this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: RoundIconButton(icon: icon, tooltip: label, onPressed: onTap, size: 38),
    );
  }
}
