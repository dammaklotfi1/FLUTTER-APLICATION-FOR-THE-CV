import 'package:flutter/material.dart';

import '../../models/experience.dart';
import '../../services/link_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/luxe.dart';
import 'cv_text.dart';
import 'forms.dart';
import 'section_props.dart';

// ===========================================================================
// FORMATION
// ===========================================================================
class EducationSection extends StatelessWidget {
  final SectionProps p;

  const EducationSection({super.key, required this.p});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      icon: Icons.school_outlined,
      title: p.t.education,
      compact: p.compact,
      child: Column(
        children: [
          for (final e in p.student.education)
            _HeaderedItem(
              compact: p.compact,
              title: e.degree,
              period: e.period,
              lines: [
                Text(e.school, style: const TextStyle(color: Color(0xFFD9D6D0), fontSize: 14.5)),
                if (e.location.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(children: [
                      const Icon(Icons.location_on_outlined, size: 15, color: AppColors.gold),
                      const SizedBox(width: 6),
                      Text(e.location, style: AppText.small),
                    ]),
                  ),
                if (e.details.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(e.details, style: AppText.small),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

// ===========================================================================
// PROFIL PROFESSIONNEL
// ===========================================================================
class AboutSection extends StatelessWidget {
  final SectionProps p;

  const AboutSection({super.key, required this.p});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      icon: Icons.person_outline_rounded,
      title: p.t.about,
      compact: p.compact,
      child: Text(p.student.profile, style: AppText.body.copyWith(fontSize: 15.5)),
    );
  }
}

// ===========================================================================
// EXPÉRIENCE PROFESSIONNELLE (CRUD en mode édition)
// ===========================================================================
class ExperienceSection extends StatelessWidget {
  final SectionProps p;

  const ExperienceSection({super.key, required this.p});

  Future<void> _add(BuildContext context) async {
    final created = await showExperienceForm(context);
    if (created == null) return;
    p.student.experiences.add(created);
    await p.onSaved();
  }

  Future<void> _edit(BuildContext context, Experience e) async {
    final updated = await showExperienceForm(context, existing: e);
    if (updated == null) return;
    final list = p.student.experiences;
    list[list.indexOf(e)] = updated;
    await p.onSaved();
  }

  Future<void> _delete(BuildContext context, Experience e) async {
    final ok = await showConfirmDialog(context,
        title: 'Supprimer cette expérience ?', message: e.title);
    if (!ok) return;
    p.student.experiences.remove(e);
    await p.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final items = p.student.experiences;
    return SectionCard(
      icon: Icons.work_outline_rounded,
      title: p.t.experience,
      compact: p.compact,
      trailing: p.editing ? AddButton(label: p.t.add, onPressed: () => _add(context)) : null,
      child: items.isEmpty
          ? const Text('—', style: AppText.small)
          : Column(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  if (i > 0) const Divider(height: 36),
                  _HeaderedItem(
                    compact: p.compact,
                    title: items[i].title,
                    period: items[i].period,
                    actions: p.editing
                        ? EditActions(
                            editLabel: p.t.edit,
                            deleteLabel: p.t.delete,
                            onEdit: () => _edit(context, items[i]),
                            onDelete: () => _delete(context, items[i]),
                          )
                        : null,
                    lines: [
                      Text(
                        [items[i].organization, items[i].location]
                            .where((s) => s.isNotEmpty)
                            .join(' · '),
                        style: const TextStyle(color: AppColors.gold, fontSize: 14.5),
                      ),
                      const SizedBox(height: 10),
                      CvText(
                        text: items[i].description,
                        french: p.t.fr,
                        subjectLabel: p.t.subject,
                      ),
                      TechLine(technologies: items[i].technologies, color: p.accent.second),
                    ],
                  ),
                ],
              ],
            ),
    );
  }
}

// ===========================================================================
// LANGUES (& centres d'intérêt)
// ===========================================================================
class LanguagesSection extends StatelessWidget {
  final SectionProps p;

  const LanguagesSection({super.key, required this.p});

  @override
  Widget build(BuildContext context) {
    final s = p.student;
    return SectionCard(
      icon: Icons.language_rounded,
      title: p.t.languages,
      compact: p.compact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: s.languages.map((l) {
              return Container(
                padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  color: Colors.white.withValues(alpha: 0.03),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: p.accent.gradient,
                      ),
                      child: Text(
                        _languageCode(l.name),
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.background),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(l.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    if (l.level.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Text(l.level,
                          style: const TextStyle(
                              color: AppColors.gold, fontWeight: FontWeight.w700, fontSize: 13)),
                    ],
                  ],
                ),
              );
            }).toList(),
          ),
          if (s.interests.isNotEmpty) ...[
            const SizedBox(height: 22),
            Text(p.t.interests,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 6),
            Text(s.interests, style: AppText.body),
          ],
        ],
      ),
    );
  }
}

/// Code ISO de la langue (Anglais -> EN), sinon ses deux premières lettres.
String _languageCode(String name) {
  const codes = {
    'arabe': 'AR', 'arabic': 'AR',
    'français': 'FR', 'francais': 'FR', 'french': 'FR',
    'anglais': 'EN', 'english': 'EN',
    'espagnol': 'ES', 'spanish': 'ES',
    'allemand': 'DE', 'german': 'DE',
    'italien': 'IT', 'italian': 'IT',
  };
  final key = name.trim().toLowerCase();
  if (codes.containsKey(key)) return codes[key]!;
  return key.length >= 2 ? key.substring(0, 2).toUpperCase() : key.toUpperCase();
}

// ===========================================================================
// CONTACT
// ===========================================================================
class ContactSection extends StatelessWidget {
  final SectionProps p;

  const ContactSection({super.key, required this.p});

  @override
  Widget build(BuildContext context) {
    final s = p.student;
    final fr = p.t.fr;
    final items = <(IconData, String, String, VoidCallback?)>[
      if (s.email.isNotEmpty)
        (Icons.mail_outline_rounded, 'Email', s.email,
            () => LinkService.email(context, s.email)),
      if (s.phone.isNotEmpty)
        (Icons.phone_outlined, fr ? 'Téléphone' : 'Phone', s.phone,
            () => LinkService.call(context, s.phone)),
      if (s.location.isNotEmpty)
        (Icons.location_on_outlined, fr ? 'Localisation' : 'Location', s.location, null),
      if (s.linkedinUrl.isNotEmpty)
        (Icons.work_outline_rounded, 'LinkedIn', s.linkedinUrl,
            () => LinkService.openWeb(context, s.linkedinUrl)),
      if (s.websiteUrl.isNotEmpty)
        (Icons.public_rounded, 'Portfolio', s.websiteUrl,
            () => LinkService.openWeb(context, s.websiteUrl)),
      if (s.githubUsername.isNotEmpty)
        (Icons.code_rounded, 'GitHub', 'github.com/${s.githubUsername}',
            () => LinkService.openWeb(context, 'github.com/${s.githubUsername}')),
    ];

    return SectionCard(
      icon: Icons.mail_outline_rounded,
      title: p.t.contact,
      compact: p.compact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(builder: (context, c) {
            final cols = c.maxWidth >= 640 ? 2 : 1;
            final w = (c.maxWidth - (cols - 1) * 14) / cols;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: items
                  .map((it) => SizedBox(
                        width: w,
                        child: _ContactTile(
                            icon: it.$1, label: it.$2, value: it.$3, onTap: it.$4),
                      ))
                  .toList(),
            );
          }),
          if (s.cvUrl.isNotEmpty) ...[
            const SizedBox(height: 22),
            LuxeButton(
              label: p.t.downloadCv,
              icon: Icons.download_rounded,
              filled: true,
              onPressed: () => LinkService.openWeb(context, s.cvUrl),
            ),
          ],
          if (p.editing && (s.linkedinUrl.isEmpty || s.githubUsername.isEmpty))
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                fr
                    ? 'Ajoutez LinkedIn, GitHub ou le lien du CV avec « ${p.t.editProfile} ».'
                    : 'Add LinkedIn, GitHub or a CV link with “${p.t.editProfile}”.',
                style: AppText.small,
              ),
            ),
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _ContactTile({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Hoverable(
      onTap: onTap,
      semanticLabel: '$label : $value',
      builder: (context, hovered) => AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: Colors.white.withValues(alpha: hovered && onTap != null ? 0.05 : 0.025),
          border: Border.all(
              color: hovered && onTap != null ? AppColors.gold.withValues(alpha: 0.6) : AppColors.lineSoft),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.line),
              ),
              child: Icon(icon, size: 19, color: AppColors.gold),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppText.small.copyWith(fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(value,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, color: AppColors.text)),
                ],
              ),
            ),
            if (onTap != null)
              Icon(Icons.north_east_rounded,
                  size: 16, color: hovered ? AppColors.gold : AppColors.muted),
          ],
        ),
      ),
    );
  }
}

// ===========================================================================
// Élément avec titre + période à droite (formation, expérience).
// ===========================================================================
class _HeaderedItem extends StatelessWidget {
  final String title;
  final String period;
  final List<Widget> lines;
  final Widget? actions;
  final bool compact;

  const _HeaderedItem({
    required this.title,
    required this.period,
    required this.lines,
    required this.compact,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final titleText = Text(title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.35));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (compact) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Expanded(child: titleText), ?actions],
          ),
          if (period.isNotEmpty) ...[
            const SizedBox(height: 8),
            PeriodPill(period),
          ],
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: titleText),
              const SizedBox(width: 16),
              if (period.isNotEmpty) PeriodPill(period),
              if (actions != null) ...[const SizedBox(width: 10), actions!],
            ],
          ),
        const SizedBox(height: 6),
        ...lines,
      ],
    );
  }
}
