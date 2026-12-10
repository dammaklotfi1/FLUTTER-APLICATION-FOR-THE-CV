import 'package:flutter/material.dart';

import '../models/project.dart';
import '../theme/app_theme.dart';
import '../widgets/luxe.dart';

/// Formulaire pour AJOUTER ou MODIFIER un projet.
/// Il renvoie le projet à la page précédente avec Navigator.pop(context, project).
class ProjectFormPage extends StatefulWidget {
  final Project? initial; // null = ajout

  const ProjectFormPage({super.key, this.initial});

  @override
  State<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends State<ProjectFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _subtitle;
  late final TextEditingController _period;
  late final TextEditingController _description;
  late final TextEditingController _technologies;
  late final TextEditingController _link;
  late String _icon;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _title = TextEditingController(text: p?.title ?? '');
    _subtitle = TextEditingController(text: p?.subtitle ?? '');
    _period = TextEditingController(text: p?.period ?? '');
    _description = TextEditingController(text: p?.description ?? '');
    _technologies = TextEditingController(text: p?.technologies.join(', ') ?? '');
    _link = TextEditingController(text: p?.link ?? '');
    _icon = p?.icon ?? 'code';
  }

  @override
  void dispose() {
    for (final c in [_title, _subtitle, _period, _description, _technologies, _link]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final link = _link.text.trim();
    Navigator.pop(
      context,
      Project(
        id: widget.initial?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        title: _title.text.trim(),
        subtitle: _subtitle.text.trim(),
        period: _period.text.trim(),
        description: _description.text.trim(),
        // "Flutter, Dart , API" -> ['Flutter', 'Dart', 'API']
        technologies: _technologies.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        icon: _icon,
        link: link.isEmpty ? null : link,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget field(TextEditingController c, String label, IconData icon,
        {String? Function(String?)? validator, int maxLines = 1}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextFormField(
          controller: c,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: maxLines == 1 ? Icon(icon) : null,
            alignLabelWithHint: maxLines > 1,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Row(
                    children: [
                      RoundIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: 'Annuler',
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 16),
                      Text(widget.initial == null ? 'Nouveau projet' : 'Modifier le projet',
                          style: AppText.display(34)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  field(_title, 'Titre du projet', Icons.title_rounded,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Le titre est obligatoire' : null),
                  field(_subtitle, 'Type (ex : Jeu web, Application mobile)',
                      Icons.label_outline_rounded),
                  field(_period, 'Période (ex : 2025–2026)', Icons.date_range_outlined),
                  field(_description, 'Description (une ligne par point)', Icons.notes,
                      maxLines: 4,
                      validator: (v) => (v == null || v.trim().length < 10)
                          ? 'Au moins 10 caractères'
                          : null),
                  field(_technologies, 'Technologies (séparées par des virgules)',
                      Icons.build_outlined),
                  field(_link, 'Lien GitHub ou démo (facultatif)', Icons.link_rounded,
                      validator: (v) {
                    final value = v?.trim() ?? '';
                    if (value.isEmpty) return null;
                    final ok = RegExp(r'^(https?://)?[\w-]+(\.[\w-]+)+(/\S*)?$').hasMatch(value);
                    return ok ? null : 'Lien invalide';
                  }),
                  const Text('Icône', style: TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: Project.icons.entries.map((e) {
                      final selected = e.key == _icon;
                      return Tooltip(
                        message: e.key,
                        child: Hoverable(
                          onTap: () => setState(() => _icon = e.key),
                          builder: (context, hovered) => AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: selected
                                  ? AppColors.gold.withValues(alpha: 0.18)
                                  : AppColors.surface,
                              border: Border.all(
                                color: selected || hovered ? AppColors.gold : AppColors.lineSoft,
                              ),
                            ),
                            child: Icon(e.value,
                                color: selected ? AppColors.gold : AppColors.text),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 28),
                  LuxeButton(
                    label: widget.initial == null ? 'Ajouter le projet' : 'Enregistrer',
                    icon: Icons.check_rounded,
                    filled: true,
                    expand: true,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
