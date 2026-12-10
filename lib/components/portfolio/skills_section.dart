import 'package:flutter/material.dart';

import '../../models/skill.dart';
import '../../theme/app_theme.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/luxe.dart';
import 'forms.dart';
import 'section_props.dart';

/// Compétences techniques : une tuile par catégorie du CV.
/// Les CV ne donnent pas de niveau : on affiche les compétences sans note.
class SkillsSection extends StatelessWidget {
  final SectionProps p;

  const SkillsSection({super.key, required this.p});

  static IconData iconFor(String category) {
    final c = category.toLowerCase();
    if (c.contains('prog') || c.contains('lang')) return Icons.data_object_rounded;
    if (c.contains('web') || c.contains('front')) return Icons.language_rounded;
    if (c.contains('back')) return Icons.dns_outlined;
    if (c.contains('donn') || c.contains('data')) return Icons.storage_rounded;
    return Icons.handyman_outlined;
  }

  Future<void> _add(BuildContext context, {String? category}) async {
    final skill = await showSkillForm(context,
        category: category, categories: p.student.skillCategories);
    if (skill == null) return;
    // Ajout juste après la dernière compétence de la même catégorie.
    final list = p.student.skills;
    final last = list.lastIndexWhere((s) => s.category == skill.category);
    list.insert(last < 0 ? list.length : last + 1, skill);
    await p.onSaved();
  }

  Future<void> _edit(BuildContext context, Skill skill) async {
    final updated = await showSkillForm(context,
        existing: skill, categories: p.student.skillCategories);
    if (updated == null) return;
    final list = p.student.skills;
    list[list.indexOf(skill)] = updated;
    await p.onSaved();
  }

  Future<void> _delete(BuildContext context, Skill skill) async {
    final ok = await showConfirmDialog(context,
        title: 'Supprimer cette compétence ?', message: skill.name);
    if (!ok) return;
    p.student.skills.remove(skill);
    await p.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final categories = p.student.skillCategories;

    return SectionCard(
      icon: Icons.settings_outlined,
      title: p.t.skills,
      compact: p.compact,
      trailing: p.editing ? AddButton(label: p.t.add, onPressed: () => _add(context)) : null,
      child: LayoutBuilder(builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cols = width >= 900 ? 4 : (width >= 560 ? 2 : 1);
        final tileWidth = (width - (cols - 1) * 14) / cols;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            for (final category in categories)
              SizedBox(
                width: tileWidth,
                child: _CategoryTile(
                  category: category,
                  icon: iconFor(category),
                  skills: p.student.skills.where((s) => s.category == category).toList(),
                  p: p,
                  onAdd: () => _add(context, category: category),
                  onEdit: (s) => _edit(context, s),
                  onDelete: (s) => _delete(context, s),
                ),
              ),
          ],
        );
      }),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final String category;
  final IconData icon;
  final List<Skill> skills;
  final SectionProps p;
  final VoidCallback onAdd;
  final ValueChanged<Skill> onEdit;
  final ValueChanged<Skill> onDelete;

  const _CategoryTile({
    required this.category,
    required this.icon,
    required this.skills,
    required this.p,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Hoverable(
      builder: (context, hovered) => AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: Colors.white.withValues(alpha: hovered ? 0.045 : 0.025),
          border: Border.all(
            color: hovered ? AppColors.gold.withValues(alpha: 0.45) : AppColors.lineSoft,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: AppColors.gold),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(category,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                ),
                if (p.editing)
                  RoundIconButton(
                    icon: Icons.add_rounded,
                    tooltip: p.t.add,
                    onPressed: onAdd,
                    size: 30,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: skills.map((s) {
                final chip = TechChip(
                  s.name,
                  color: p.accent.second,
                  onDelete: p.editing ? () => onDelete(s) : null,
                );
                return p.editing
                    ? Tooltip(
                        message: p.t.edit,
                        child: GestureDetector(onTap: () => onEdit(s), child: chip),
                      )
                    : chip;
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
