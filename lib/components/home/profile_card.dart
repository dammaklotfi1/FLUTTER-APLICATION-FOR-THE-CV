import 'package:flutter/material.dart';

import '../../models/student.dart';
import '../../theme/app_theme.dart';
import '../../widgets/luxe.dart';
import '../../widgets/person_avatar.dart';

/// Carte de présentation d'un étudiant sur l'accueil.
/// Au survol : elle monte légèrement, sa bordure et son halo s'intensifient.
class ProfileCard extends StatelessWidget {
  final Student student;
  final VoidCallback onOpen;

  const ProfileCard({super.key, required this.student, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final accent = Accent.of(student.accent);

    return Hoverable(
      onTap: onOpen,
      semanticLabel: 'Explore ${student.displayName} portfolio',
      builder: (context, hovered) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, hovered ? -10 : 0, 0),
          padding: const EdgeInsets.fromLTRB(28, 34, 28, 28),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                accent.main.withValues(alpha: hovered ? 0.26 : 0.18),
                AppColors.surface.withValues(alpha: 0.88),
                AppColors.background.withValues(alpha: 0.92),
              ],
              stops: const [0, 0.55, 1],
            ),
            border: Border.all(
              color: accent.main.withValues(alpha: hovered ? 0.85 : 0.42),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: accent.main.withValues(alpha: hovered ? 0.38 : 0.16),
                blurRadius: hovered ? 60 : 36,
                spreadRadius: hovered ? 2 : 0,
              ),
            ],
          ),
          child: Column(
            children: [
              AnimatedScale(
                scale: hovered ? 1.05 : 1,
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeOutCubic,
                child: PersonAvatar(student: student, size: 112),
              ),
              const SizedBox(height: 22),
              Text(student.displayName,
                  textAlign: TextAlign.center, style: AppText.display(36)),
              const SizedBox(height: 8),
              Text(student.headline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15.5, color: AppColors.text)),
              const SizedBox(height: 16),
              Text(
                student.intro,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.muted, fontSize: 14.5, height: 1.55),
              ),
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: student.cardTags
                    .map((t) => TechChip(t, color: accent.second))
                    .toList(),
              ),
              const SizedBox(height: 26),
              // Bouton principal de la carte.
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: accent.main.withValues(alpha: 0.9), width: 1.2),
                  gradient: LinearGradient(colors: [
                    accent.main.withValues(alpha: hovered ? 0.55 : 0.32),
                    accent.main.withValues(alpha: hovered ? 0.25 : 0.10),
                  ]),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Explore Portfolio',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.text)),
                    const SizedBox(width: 10),
                    AnimatedSlide(
                      offset: Offset(hovered ? 0.35 : 0, 0),
                      duration: const Duration(milliseconds: 300),
                      child: const Icon(Icons.arrow_forward_rounded,
                          size: 19, color: AppColors.text),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
