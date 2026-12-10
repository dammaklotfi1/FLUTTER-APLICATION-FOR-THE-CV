import 'package:flutter/material.dart';

import '../../models/student.dart';
import '../../services/link_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/luxe.dart';
import '../../widgets/person_avatar.dart';

/// Section « About » de l'accueil : qui sommes-nous, en faits vérifiables.
class HomeAbout extends StatelessWidget {
  final List<Student> students;

  const HomeAbout({super.key, required this.students});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 860;
    final projectCount = students.fold<int>(0, (n, s) => n + s.projects.length);
    final skillCount = students.fold<int>(0, (n, s) => n + s.skills.length);

    final facts = [
      ('IIT Sfax', 'Software Engineering & Information Systems (GLSI)'),
      ('$projectCount projects', 'documented across both portfolios'),
      ('$skillCount skills', 'grouped exactly as in our CVs'),
    ];

    return _Band(
      eyebrow: 'ABOUT',
      title: 'Two students, two independent portfolios',
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: const Text(
              'We are software engineering students at the Institut International '
              'de Technologie in Sfax. Each portfolio presents one of us on its '
              'own: education, experience, projects, skills, languages and '
              'contact details, taken from our CVs.',
              textAlign: TextAlign.center,
              style: AppText.body,
            ),
          ),
          const SizedBox(height: 36),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 20,
            runSpacing: 20,
            children: facts
                .map((f) => SizedBox(
                      width: wide ? 270 : 320,
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: AppColors.surface.withValues(alpha: 0.7),
                          border: Border.all(color: AppColors.lineSoft),
                        ),
                        child: Column(
                          children: [
                            Text(f.$1,
                                textAlign: TextAlign.center,
                                style: AppText.display(30, color: AppColors.gold)),
                            const SizedBox(height: 6),
                            Text(f.$2, textAlign: TextAlign.center, style: AppText.small),
                          ],
                        ),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

/// Section « Contact » de l'accueil : une carte par étudiant.
class HomeContact extends StatelessWidget {
  final List<Student> students;
  final ValueChanged<Student> onOpen;

  const HomeContact({super.key, required this.students, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final cardWidth = w >= 900 ? 390.0 : (w - 40).clamp(260.0, 440.0);

    return _Band(
      eyebrow: 'CONTACT',
      title: 'Get in touch',
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 32,
        runSpacing: 24,
        children: students.map((s) {
          final accent = Accent.of(s.accent);
          return SizedBox(
            width: cardWidth,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: AppColors.surface.withValues(alpha: 0.75),
                border: Border.all(color: accent.main.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      PersonAvatar(student: s, size: 52, glow: false),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.displayName, style: AppText.display(24)),
                            Text(s.location, style: AppText.small),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (s.email.isNotEmpty)
                    _ContactLine(
                      icon: Icons.mail_outline_rounded,
                      text: s.email,
                      onTap: () => LinkService.email(context, s.email),
                    ),
                  if (s.phone.isNotEmpty)
                    _ContactLine(
                      icon: Icons.phone_outlined,
                      text: s.phone,
                      onTap: () => LinkService.call(context, s.phone),
                    ),
                  if (s.linkedinUrl.isNotEmpty)
                    _ContactLine(
                      icon: Icons.work_outline_rounded,
                      text: s.linkedinUrl,
                      onTap: () => LinkService.openWeb(context, s.linkedinUrl),
                    ),
                  const SizedBox(height: 12),
                  LuxeButton(
                    label: 'View portfolio',
                    icon: Icons.arrow_forward_rounded,
                    color: accent.main,
                    onPressed: () => onOpen(s),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ContactLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const _ContactLine({required this.icon, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Hoverable(
      onTap: onTap,
      semanticLabel: text,
      builder: (context, hovered) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.gold),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  color: hovered ? AppColors.gold : AppColors.text,
                  decoration: hovered ? TextDecoration.underline : null,
                  decorationColor: AppColors.gold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bande de section centrée : libellé, titre serif, séparateur, contenu.
class _Band extends StatelessWidget {
  final String eyebrow;
  final String title;
  final Widget child;

  const _Band({required this.eyebrow, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 720;
    return Reveal(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: wide ? 72 : 48),
        child: Column(
          children: [
            Text(eyebrow, style: AppText.eyebrow),
            const SizedBox(height: 14),
            Text(title,
                textAlign: TextAlign.center,
                style: AppText.display(wide ? 52 : 36, weight: FontWeight.w500)),
            const SizedBox(height: 18),
            const GoldDivider(width: 160),
            const SizedBox(height: 36),
            child,
          ],
        ),
      ),
    );
  }
}

/// Pied de page.
class HomeFooter extends StatelessWidget {
  final List<Student> students;

  const HomeFooter({super.key, required this.students});

  @override
  Widget build(BuildContext context) {
    final names = students.map((s) => s.displayName).join(' & ');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.lineSoft)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        runSpacing: 10,
        spacing: 24,
        children: [
          Text('© 2026 $names. All rights reserved.', style: AppText.small),
          const Text('Projet DS – Développement Mobile · IIT Sfax', style: AppText.small),
        ],
      ),
    );
  }
}
