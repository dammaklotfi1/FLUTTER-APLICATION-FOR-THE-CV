import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/backgrounds.dart';
import '../../widgets/luxe.dart';
import '../../widgets/person_avatar.dart';
import 'section_props.dart';

/// Grande bannière en haut du portfolio : « Mon Portfolio », le nom en
/// serif et le titre, sur un décor d'architecture illuminée.
class HeroSection extends StatelessWidget {
  final SectionProps p;
  final VoidCallback onEditProfile;

  const HeroSection({super.key, required this.p, required this.onEditProfile});

  @override
  Widget build(BuildContext context) {
    final s = p.student;
    final compact = p.compact;

    return ArchitectureBanner(
      height: compact ? 330 : 300,
      accent: p.accent.main,
      child: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (compact) ...[
                    PersonAvatar(student: s, size: 86),
                    const SizedBox(height: 14),
                  ],
                  // Pastille « Mon Portfolio ».
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
                      color: AppColors.background.withValues(alpha: 0.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: const BoxDecoration(
                              color: AppColors.gold, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 8),
                        Text(p.t.myPortfolio,
                            style: const TextStyle(color: AppColors.gold, fontSize: 13)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    s.displayName,
                    textAlign: TextAlign.center,
                    style: AppText.display(compact ? 44 : 66, weight: FontWeight.w500),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    s.headline,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: compact ? 15 : 18, color: const Color(0xFFE4E0D8)),
                  ),
                  const SizedBox(height: 18),
                  const GoldDivider(width: 170),
                ],
              ),
            ),
          ),
          if (p.editing)
            Positioned(
              top: 14,
              right: 14,
              child: LuxeButton(
                label: p.t.editProfile,
                leadingIcon: Icons.edit_outlined,
                onPressed: onEditProfile,
              ),
            ),
        ],
      ),
    );
  }
}
