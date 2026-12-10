import 'package:flutter/material.dart';

import '../../models/project.dart';
import '../../pages/project_form_page.dart';
import '../../services/link_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/luxe.dart';
import 'cv_text.dart';
import 'section_props.dart';

/// Projets techniques : une ligne par projet (icône, titre, description,
/// technologies, période). Survol = mise en avant ; clic = détail.
class ProjectsSection extends StatelessWidget {
  final SectionProps p;

  const ProjectsSection({super.key, required this.p});

  Future<void> _add(BuildContext context) async {
    // ProjectFormPage renvoie le projet avec Navigator.pop(context, project).
    final project = await Navigator.push<Project>(
      context,
      MaterialPageRoute(builder: (_) => const ProjectFormPage()),
    );
    if (project == null) return; // annulé
    p.student.projects.add(project);
    await p.onSaved();
  }

  Future<void> _edit(BuildContext context, Project project) async {
    final updated = await Navigator.push<Project>(
      context,
      MaterialPageRoute(builder: (_) => ProjectFormPage(initial: project)),
    );
    if (updated == null) return;
    final list = p.student.projects;
    list[list.indexOf(project)] = updated;
    await p.onSaved();
  }

  Future<void> _delete(BuildContext context, Project project) async {
    final ok = await showConfirmDialog(context,
        title: 'Supprimer ce projet ?', message: project.title);
    if (!ok) return;
    p.student.projects.remove(project);
    await p.onSaved();
  }

  /// Détail d'un projet dans une bottom sheet.
  void _showDetail(BuildContext context, Project project) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.92,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
          children: [
            Row(
              children: [
                IconTile(icon: project.iconData, accent: p.accent, size: 64),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(project.title, style: AppText.display(34)),
                      if (project.subtitle.isNotEmpty)
                        Text(project.subtitle, style: AppText.small.copyWith(fontSize: 14)),
                    ],
                  ),
                ),
              ],
            ),
            if (project.period.isNotEmpty) ...[
              const SizedBox(height: 16),
              Align(alignment: Alignment.centerLeft, child: PeriodPill(project.period)),
            ],
            const SizedBox(height: 20),
            CvText(text: project.description, french: p.t.fr, subjectLabel: p.t.subject),
            TechLine(technologies: project.technologies, color: p.accent.second),
            if (project.link != null && project.link!.isNotEmpty) ...[
              const SizedBox(height: 22),
              LuxeButton(
                label: p.t.fr ? 'Voir le code / la démo' : 'View code / demo',
                icon: Icons.north_east_rounded,
                onPressed: () => LinkService.openWeb(context, project.link!),
              ),
            ],
            if (p.editing) ...[
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: LuxeButton(
                      label: p.t.delete,
                      leadingIcon: Icons.delete_outline_rounded,
                      color: AppColors.danger,
                      expand: true,
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _delete(context, project);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LuxeButton(
                      label: p.t.edit,
                      leadingIcon: Icons.edit_outlined,
                      filled: true,
                      expand: true,
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _edit(context, project);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final projects = p.student.projects;
    return SectionCard(
      icon: Icons.code_rounded,
      title: p.t.projects,
      compact: p.compact,
      trailing: p.editing ? AddButton(label: p.t.add, onPressed: () => _add(context)) : null,
      child: projects.isEmpty
          ? const Text('—', style: AppText.small)
          : Column(
              children: [
                for (final project in projects)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ProjectRow(
                      project: project,
                      p: p,
                      onTap: () => _showDetail(context, project),
                      onEdit: () => _edit(context, project),
                      onDelete: () => _delete(context, project),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _ProjectRow extends StatelessWidget {
  final Project project;
  final SectionProps p;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ProjectRow({
    required this.project,
    required this.p,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    // Aperçu : la description sur une ligne (les puces sont jointes).
    final preview = project.description.replaceAll('\n', ' ');
    return Hoverable(
      onTap: onTap,
      semanticLabel: project.title,
      builder: (context, hovered) => AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(hovered ? 4 : 0, 0, 0),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: Colors.white.withValues(alpha: hovered ? 0.05 : 0.02),
          border: Border.all(
            color: hovered ? AppColors.gold.withValues(alpha: 0.55) : AppColors.lineSoft,
          ),
          boxShadow: hovered
              ? [BoxShadow(color: p.accent.main.withValues(alpha: 0.18), blurRadius: 26)]
              : const [],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedScale(
              scale: hovered ? 1.06 : 1,
              duration: const Duration(milliseconds: 260),
              child: IconTile(icon: project.iconData, accent: p.accent, size: p.compact ? 46 : 54),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(
                        text: project.title,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5),
                      ),
                      if (project.subtitle.isNotEmpty)
                        TextSpan(
                          text: ' – ${project.subtitle}',
                          style: const TextStyle(color: AppColors.muted, fontSize: 14.5),
                        ),
                    ]),
                  ),
                  if (preview.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(preview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.small.copyWith(fontSize: 13.5)),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      ...project.technologies.take(4).map((t) => TechChip(t, color: p.accent.second)),
                      if (project.technologies.length > 4)
                        TechChip('+${project.technologies.length - 4}', color: AppColors.gold),
                      if (p.compact && project.period.isNotEmpty) PeriodPill(project.period),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (!p.compact && project.period.isNotEmpty) PeriodPill(project.period),
            if (p.editing) ...[
              const SizedBox(width: 10),
              EditActions(
                editLabel: p.t.edit,
                deleteLabel: p.t.delete,
                onEdit: onEdit,
                onDelete: onDelete,
              ),
            ] else
              Padding(
                padding: const EdgeInsets.only(left: 6, top: 4),
                child: Icon(Icons.chevron_right_rounded,
                    color: hovered ? AppColors.gold : AppColors.muted),
              ),
          ],
        ),
      ),
    );
  }
}
